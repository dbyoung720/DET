unit dec01;
{
  功能(Func)：FFMPEG 视频软解码到位图 (FFMPEG Video Decode to Bitmap)
  时间(Time)：2026-10-01
  作者(Auth)：dbyoung@sina.com
  版本(Vers)：v4.4
  语言(Lang): Delphi 13.2
}

interface

uses Winapi.Windows, System.Classes, System.SysUtils, System.Math, System.SyncObjs, DLLSyncHelper, {$I ffhead.inc}, Vcl.Graphics, libyuv;

type
  TImageProcessCallback = procedure (bmp: TBitmap) of object;

const
  FRAME_BUFFER_COUNT = 4;   // 位图缓冲个数：解码写入槽 / 最新待显示槽 / 渲染读取槽 互不冲突

{ TVideoDecode01 }
type
  TVideoDecode01 = class;

  {
    渲染线程：把最新一帧画到界面，与解码线程解耦，不再用 Synchronize 阻塞解码。
    绘制全部用 GDI 完成（内存 DC 上写文字 + 一次 BitBlt），不碰 VCL 的 TBitmap.Canvas：
    主线程每处理一条消息都会调用 FreeMemoryContexts 回收内存 DC，跨线程用 TBitmap.Canvas
    会被回收掉，画面会突然停住。
  }
  TVideoRender01 = class(TThread)
  private
    FDec: TVideoDecode01;
  protected
    procedure Execute; override;
  public
    constructor Create(const ADec: TVideoDecode01);
  end;

  TVideoDecode01 = class(TThread)
  private
    Fpfct          : PAVFormatContext;
    Fpcct          : PAVCodecContext;
    FiVideoIndex   : Integer;
    FpCPUFrame     : PAVFrame;
    Fpkt           : TAVPacket;
    FDrawUIHandle  : THandle;
    FbShowFrameRate: Boolean;
    FUserCallback  : TImageProcessCallback;
    Fswsct         : PSwsContext;
    FintST         : Cardinal;
    FintFrameCount : Integer;       // 解码产出帧数
    FintShowCount  : Integer;       // 渲染显示帧数
    FbufW          : Integer;       // 当前缓冲（= 面板客户区）宽
    FbufH          : Integer;       // 当前缓冲（= 面板客户区）高
    FLineSize      : Integer;       // 缓冲每行字节数
    FBits          : array[0..FRAME_BUFFER_COUNT - 1] of Pointer;    // 各缓冲像素内存（顶朝下的 DIB）
    FSlotBmp       : array[0..FRAME_BUFFER_COUNT - 1] of HBITMAP;    // 各缓冲的 DIB 句柄
    FSlotDC        : array[0..FRAME_BUFFER_COUNT - 1] of HDC;        // 各缓冲的内存 DC（写文字、BitBlt 用）
    FSlotOldBmp    : array[0..FRAME_BUFFER_COUNT - 1] of HGDIOBJ;    // 内存 DC 原来的位图（换回来释放用）
    FUserBmp       : TBitmap;                                        // 仅回调用户用的位图，内容与当前帧一致（面板尺寸）
    FUserBits      : Pointer;
    FUserLineSize  : Integer;
    FUserTopDown   : Boolean;
    FSlotLock      : TCriticalSection;   // 保护槽位索引 FLatest / FWriteSlot / FRendering
    FWorkLock      : TCriticalSection;   // 保护缓冲与 sws：解码转换 <-> 面板尺寸重建 互斥
    FFrameEvent    : THandle;            //
    FWriteSlot     : Integer;            // 解码线程当前写入的槽位
    FLatest        : Integer;            // 最新一帧所在槽位；-1 表示还没有
    FRendering     : Integer;            // 渲染线程正在绘制的槽位；-1 表示空闲
    FRender        : TVideoRender01;     // 渲染线程
    FFont          : HFONT;              // 叠加文字字体（渲染线程创建与使用）
    FFontH         : Integer;            // 字体对应的缓冲高度；高度变化时重建
    FInitOK        : Boolean;            // 
    FNotified      : Boolean;            // 是否已向宿主发出结束通知
    FSmallY16      : PWord;              // libyuv：缩到面板尺寸后的 10bit Y/U/V 中间平面
    FSmallU16      : PWord;
    FSmallV16      : PWord;
    FSmallY8       : PByte;              // libyuv：缩到面板尺寸后的 8bit Y/U/V 中间平面
    FSmallU8       : PByte;
    FSmallV8       : PByte;
    function  AcquireSlot: Integer;
    function  GetMatrix(const frame: PAVFrame): PYuvConstants;
    function  FrameToARGBByYuv(const frame: PAVFrame; const slot: Integer): Boolean;
    procedure PublishSlot(const slot: Integer);
    procedure ReceiveFrames(DecCT: PAVCodecContext; pCPUVideoframe: PAVFrame);
    procedure FrameToBitmap(const frame: PAVFrame; const slot: Integer);
    procedure CopyToUserBmp(const slot: Integer);
    procedure VideoDecode(DecCT: PAVCodecContext; pkt: TAVPacket; pCPUVideoframe: PAVFrame);
    procedure CreateBuffers(const w, h: Integer);
    procedure FreeBuffers;
    procedure RebuildTarget(const w, h: Integer);
    function  EnsureTargetSize: Boolean;
    procedure DrawFrame(const slot: Integer);
    procedure DrawOverlay(dc: HDC);
  protected
    procedure DoTerminate; override;
    procedure Execute; override;
  public
    constructor Create(const strVideoFileName: string; const hDrawUI: THandle; const UserCallback : TImageProcessCallback = nil; const bShowFrameRate: Boolean = True); overload;
    destructor Destroy; override;
  end;

implementation

type
  TBMPAccess         = class(TBitmap);
  TBitmapImageAccess = class(TBitmapImage);

{ TVideoRender01 }

constructor TVideoRender01.Create(const ADec: TVideoDecode01);
begin
  FDec := ADec;
  inherited Create(False);
  FreeOnTerminate := False;
end;

procedure TVideoRender01.Execute;
var
  v       : Integer;
  last    : Integer;
  canDraw : Boolean;
begin
  last := -1;
  while not Terminated do
  begin
    { 等新帧（超时仅用于检查 Terminated） }
    WaitForSingleObject(FDec.FFrameEvent, 30);
    if Terminated then Break;

    { 面板尺寸变了（窗体拉伸 / 最大化）：重建缓冲与 sws，本轮跳过，等下一帧再画 }
    if FDec.EnsureTargetSize then
    begin
      last := -1;
      Continue;
    end;

    { 取最新帧；上一帧还没画完时，中间帧自然被丢弃 }
    FDec.FSlotLock.Enter;
    try
      v       := FDec.FLatest;
      canDraw := (v >= 0) and (v <> last);
      if canDraw then FDec.FRendering := v;
    finally
      FDec.FSlotLock.Leave;
    end;

    if not canDraw then Continue;

    try
      try
        FDec.DrawFrame(v);
      except
        { 单帧绘制异常（例如窗口正在销毁）不能让渲染线程退出 }
      end;
    finally
      FDec.FSlotLock.Enter;
      FDec.FRendering := -1;
      FDec.FSlotLock.Leave;
    end;
    last := v;
  end;
end;

{ TVideoDecode01 }

constructor TVideoDecode01.Create(const strVideoFileName: string; const hDrawUI: THandle; const UserCallback : TImageProcessCallback = nil; const bShowFrameRate: Boolean = True);
var
  decoder: PAVCodec;
  r      : TRect;
begin
  { 线程在构造完成后由 RTL 启动（AfterConstruction），此构造函数体内线程仍挂起 }
  inherited Create(False);
  FreeOnTerminate := True;
  FbShowFrameRate := bShowFrameRate;
  FUserCallback   := UserCallback;
  FDrawUIHandle   := hDrawUI;
  FSlotLock       := TCriticalSection.Create;
  FWorkLock       := TCriticalSection.Create;
  FFrameEvent     := CreateEvent(nil, False, False, nil);
  FWriteSlot      := -1;
  FLatest         := -1;
  FRendering      := -1;
  FInitOK         := False;

  { 文件是否存在 }
  if not FileExists(strVideoFileName) then Exit;

  { 1. 打开文件 }
  Fpfct := nil;
  if avformat_open_input(@Fpfct, PAnsiChar(AnsiString(strVideoFileName)), nil, nil) <> 0 then Exit;

  { 2. 文件中是否包含流 }
  if avformat_find_stream_info(Fpfct, nil) < 0 then Exit;

  { 3. 查找是否包含视频流 }
  FiVideoIndex := av_find_best_stream(Fpfct, AVMEDIA_TYPE_VIDEO, -1, -1, nil, 0);
  if FiVideoIndex < 0 then Exit;

  { 4. 寻找解码器 }
  decoder := avcodec_find_decoder(Fpfct^.streams[FiVideoIndex]^.codecpar^.codec_id);
  if decoder = nil then Exit;

  { 5.0 初始化解码器 }
  Fpcct := avcodec_alloc_context3(decoder);
  if Fpcct = nil then Exit;

  { 5.1 将视频流里面的参数复制到 AVCodecContext 的上下文当中 }
  if avcodec_parameters_to_context(Fpcct, Fpfct^.streams[FiVideoIndex]^.codecpar) < 0 then Exit;

  { 6.0 打开解码器 }
  Fpcct^.thread_count := 0; // GetActiveProcessorCount($FFFF);
  Fpcct^.thread_type  := FF_THREAD_FRAME OR FF_THREAD_SLICE;
  if avcodec_open2(Fpcct, decoder, nil) < 0 then Exit;

  { 7.1 解码准备 --- 缓冲直接按面板客户区尺寸创建（sws 一步缩到面板大小）；
    之后面板拉伸 / 最大化时，由渲染线程 EnsureTargetSize 检测并重建 }
  Winapi.Windows.GetClientRect(FDrawUIHandle, r);
  if (r.Right - r.Left > 0) and (r.Bottom - r.Top > 0) then CreateBuffers(r.Right - r.Left, r.Bottom - r.Top)
  else CreateBuffers(Fpcct^.Width, Fpcct^.Height);

  { 7.2 解码准备 --- 初始化临时帧临时变量 }
  FpCPUFrame := av_frame_alloc();

  { 7.3 解码准备 --- 用于计算帧率 }
  FintST         := GetTickCount;
  FintFrameCount := 0;
  FintShowCount  := 0;

  { 7.4 解码准备 --- 启动渲染线程 }
  FRender := TVideoRender01.Create(Self);

  FInitOK := True;
end;

destructor TVideoDecode01.Destroy;
begin
  { 8.0 停止渲染线程 }
  if Assigned(FRender) then
  begin
    FRender.Terminate;
    if FFrameEvent <> 0 then SetEvent(FFrameEvent);
    FRender.WaitFor;
    FreeAndNil(FRender);
  end;

  { 8.1 销毁 GDI 资源 }
  if FFont <> 0 then DeleteObject(FFont);
  if Assigned(Fswsct) then sws_freeContext(Fswsct);
  FreeBuffers;

  { 8.2 销毁解码资源 }
  if Assigned(Fpcct)      then avcodec_free_context(@Fpcct);
  if Assigned(FpCPUFrame) then av_frame_free(@FpCPUFrame);
  if Assigned(Fpfct)      then avformat_close_input(@Fpfct);

  { 8.3 销毁同步资源 }
  if FFrameEvent <> 0 then CloseHandle(FFrameEvent);
  FreeAndNil(FSlotLock);
  FreeAndNil(FWorkLock);

  inherited;
end;

{ 取一个可写的缓冲槽（跳过最新帧槽和渲染线程正在绘制的槽） }
function TVideoDecode01.AcquireSlot: Integer;
begin
  FSlotLock.Enter;
  try
    Result := (FWriteSlot + 1) mod FRAME_BUFFER_COUNT;
    while (Result = FLatest) or (Result = FRendering) do Result := (Result + 1) mod FRAME_BUFFER_COUNT;
    FWriteSlot := Result;
  finally
    FSlotLock.Leave;
  end;
end;

{ 发布最新帧，唤醒渲染线程 }
procedure TVideoDecode01.PublishSlot(const slot: Integer);
begin
  FSlotLock.Enter;
  try
    FLatest := slot;
  finally
    FSlotLock.Leave;
  end;
  SetEvent(FFrameEvent);
end;

{ 创建面板尺寸的缓冲：4 个顶朝下的 DIB + 各自的 32 位内存 DC }
procedure TVideoDecode01.CreateBuffers(const w, h: Integer);
var
  i    : Integer;
  bmi  : TBitmapInfo;
  pv   : Pointer;
  hbmp : HBITMAP;
  uvw, uvh: Integer;
begin
  FbufW     := w;
  FbufH     := h;
  FLineSize := w * 4;
  uvw       := (w + 1) div 2;
  uvh       := (h + 1) div 2;

  { libyuv：缩放中间平面（10bit 与 8bit 两种，按帧格式选用） }
  GetMem(FSmallY16, w * h * 2);
  GetMem(FSmallU16, uvw * uvh * 2);
  GetMem(FSmallV16, uvw * uvh * 2);
  GetMem(FSmallY8, w * h);
  GetMem(FSmallU8, uvw * uvh);
  GetMem(FSmallV8, uvw * uvh);

  FillChar(bmi, SizeOf(bmi), 0);
  bmi.bmiHeader.biSize        := SizeOf(TBitmapInfoHeader);
  bmi.bmiHeader.biWidth       := w;
  bmi.bmiHeader.biHeight      := -h;      // 负高度：顶朝下，与 sws 输出方向一致，省去倒置处理
  bmi.bmiHeader.biPlanes      := 1;
  bmi.bmiHeader.biBitCount    := 32;
  bmi.bmiHeader.biCompression := BI_RGB;

  for i := 0 to FRAME_BUFFER_COUNT - 1 do
  begin
    pv          := nil;
    hbmp        := CreateDIBSection(0, bmi, DIB_RGB_COLORS, pv, 0, 0);
    FSlotBmp[i] := hbmp;
    FBits[i]    := pv;
    if hbmp <> 0 then
    begin
      FSlotDC[i]     := CreateCompatibleDC(0);
      FSlotOldBmp[i] := SelectObject(FSlotDC[i], hbmp);
    end;
  end;

  { 用户回调用的位图（内容 = 当前帧，面板尺寸）；没有回调就不建 }
  if Assigned(FUserCallback) then
  begin
    FUserBmp := TBitmap.Create;
    FUserBmp.PixelFormat := pf32bit;
    FUserBmp.Width       := w;
    FUserBmp.Height      := h;
    FUserBits            := TBitmapImageAccess(TBMPAccess(FUserBmp).FImage).FDIB.dsBm.bmBits;
    FUserLineSize        := TBitmapImageAccess(TBMPAccess(FUserBmp).FImage).FDIB.dsBm.bmWidthBytes;
    FUserTopDown         := TBitmapImageAccess(TBMPAccess(FUserBmp).FImage).FDIB.dsBmih.biHeight < 0;
  end;
end;

procedure TVideoDecode01.FreeBuffers;
var
  i: Integer;
begin
  for i := 0 to FRAME_BUFFER_COUNT - 1 do
  begin
    if FSlotDC[i] <> 0 then
    begin
      if FSlotOldBmp[i] <> 0 then SelectObject(FSlotDC[i], FSlotOldBmp[i]);
      DeleteDC(FSlotDC[i]);
      FSlotDC[i]     := 0;
      FSlotOldBmp[i] := 0;
    end;
    if FSlotBmp[i] <> 0 then
    begin
      DeleteObject(FSlotBmp[i]);
      FSlotBmp[i] := 0;
    end;
    FBits[i] := nil;
  end;
  FreeAndNil(FUserBmp);
  FUserBits := nil;

  { libyuv 缩放中间平面 }
  if FSmallY16 <> nil then FreeMem(FSmallY16);
  if FSmallU16 <> nil then FreeMem(FSmallU16);
  if FSmallV16 <> nil then FreeMem(FSmallV16);
  if FSmallY8  <> nil then FreeMem(FSmallY8);
  if FSmallU8  <> nil then FreeMem(FSmallU8);
  if FSmallV8  <> nil then FreeMem(FSmallV8);
  FSmallY16 := nil; FSmallU16 := nil; FSmallV16 := nil;
  FSmallY8  := nil; FSmallU8  := nil; FSmallV8  := nil;
  FbufW     := 0;
  FbufH     := 0;
  FLineSize := 0;
end;

{ 按新的面板尺寸重建缓冲与 sws 上下文；调用者须持有 FWorkLock }
procedure TVideoDecode01.RebuildTarget(const w, h: Integer);
begin
  if Assigned(Fswsct) then
  begin
    sws_freeContext(Fswsct);
    Fswsct := nil;
  end;
  FreeBuffers;
  CreateBuffers(w, h);
end;

{ 渲染线程每帧调用：面板客户区尺寸有变化就重建缓冲与 sws；返回 True 表示刚重建、本轮不画 }
function TVideoDecode01.EnsureTargetSize: Boolean;
var
  r: TRect;
  w, h: Integer;
begin
  Result := False;
  Winapi.Windows.GetClientRect(FDrawUIHandle, r);
  w := r.Right - r.Left;
  h := r.Bottom - r.Top;
  if (w <= 0) or (h <= 0) then Exit;                       // 最小化等：保持现状，不重建
  if (w = FbufW) and (h = FbufH) then Exit;

  FWorkLock.Enter;
  try
    RebuildTarget(w, h);
  finally
    FWorkLock.Leave;
  end;

  FSlotLock.Enter;
  try
    FLatest := -1;
  finally
    FSlotLock.Leave;
  end;
  Result := True;
end;

{ 按视频标注的色彩空间选 libyuv 矩阵常量；未标注时与 sws 默认一致取 BT.601 }
function TVideoDecode01.GetMatrix(const frame: PAVFrame): PYuvConstants;
begin
  case frame^.colorspace of
    AVCOL_SPC_BT709:     Result := YuvH709Constants;
    AVCOL_SPC_BT2020_NCL,
    AVCOL_SPC_BT2020_CL: Result := Yuv2020Constants;
  else
    Result := YuvI601Constants;
  end;
  if Result = nil then Result := YuvI601Constants;
end;

{ libyuv 路径（静态链接）：YUV 平面先缩到面板尺寸（SIMD），再在小图上转 RGB32；成功返回 True }
function TVideoDecode01.FrameToARGBByYuv(const frame: PAVFrame; const slot: Integer): Boolean;
var
  uvw    : Integer;
  matrix : PYuvConstants;
begin
  Result := False;
  if (FSmallY8 = nil) or (FSmallY16 = nil) then Exit;
  
  uvw    := (FbufW + 1) div 2;
  matrix := GetMatrix(frame);

  if frame^.format = Ord(AV_PIX_FMT_YUV420P10LE) then
  begin
    if I420Scale_16(PWord(frame^.data[0]), frame^.linesize[0] div 2, PWord(frame^.data[1]), frame^.linesize[1] div 2, PWord(frame^.data[2]), frame^.linesize[2] div 2,
                    frame^.Width, frame^.Height, FSmallY16, FbufW, FSmallU16, uvw, FSmallV16, uvw, FbufW, FbufH, 2) <> 0 then Exit;
    I010ToARGBMatrix(FSmallY16, FbufW, FSmallU16, uvw, FSmallV16, uvw, FBits[slot], FLineSize, matrix, FbufW, FbufH);
    Result := True;
  end
  else if frame^.format = Ord(AV_PIX_FMT_YUV420P) then
  begin
    if I420Scale(frame^.data[0], frame^.linesize[0], frame^.data[1], frame^.linesize[1], frame^.data[2], frame^.linesize[2],
                 frame^.Width, frame^.Height, FSmallY8, FbufW, FSmallU8, uvw, FSmallV8, uvw, FbufW, FbufH, 2) <> 0 then Exit;
    I420ToARGBMatrix(FSmallY8, FbufW, FSmallU8, uvw, FSmallV8, uvw, FBits[slot], FLineSize, matrix, FbufW, FbufH);
    Result := True;
  end;
end;

{ 一帧视频解码到位图（sws 直接缩到面板尺寸）；调用者须持有 FWorkLock }
procedure TVideoDecode01.FrameToBitmap(const frame: PAVFrame; const slot: Integer);
var
  dst       : array[0..3] of Pointer;
  dstStride : array[0..3] of Integer;
begin
  if (FBits[slot] = nil) or (FbufW <= 0) or (FbufH <= 0) then Exit;

  { 先试 libyuv（静态链接，更快）；不支持的格式回退 sws_scale }
  if FrameToARGBByYuv(frame, slot) then Exit;

  { 初始化图像格式转换：目标尺寸 = 面板缓冲尺寸 }
  if not Assigned(Fswsct) then Fswsct := sws_getContext(Fpcct^.Width, Fpcct^.Height, TAVPixelFormat(frame^.format), FbufW, FbufH, AV_PIX_FMT_RGB32, Ord(SWS_FAST_BILINEAR), nil, nil, nil);
  if not Assigned(Fswsct) then Exit;

  dst[0] := FBits[slot];
  dst[1] := nil;
  dst[2] := nil;
  dst[3] := nil;
  dstStride[0] := FLineSize;
  dstStride[1] := 0;
  dstStride[2] := 0;
  dstStride[3] := 0;

  sws_scale(Fswsct, @frame^.data, @frame^.linesize, 0, frame^.Height, @dst[0], @dstStride[0]);
end;

{ 把当前槽位缓冲拷给用户回调用的 TBitmap（两者方向可能不同） }
procedure TVideoDecode01.CopyToUserBmp(const slot: Integer);
var
  src : PByte;
  dst : PByte;
begin
  if (FUserBmp = nil) or (FUserBits = nil) or (FBits[slot] = nil) then Exit;
  
  if FUserTopDown then
  begin
    Move(FBits[slot]^, FUserBits^, FLineSize * FbufH);
  end
  else
  begin
    for var i := 0 to FbufH - 1 do
    begin
      src := PByte(FBits[slot]) + i * FLineSize;
      dst := PByte(FUserBits) + (FbufH - 1 - i) * FUserLineSize;
      Move(src^, dst^, FLineSize);
    end;
  end;
end;

{ 从解码器取帧：连续取出当前所有可取的帧 }
procedure TVideoDecode01.ReceiveFrames(DecCT: PAVCodecContext; pCPUVideoframe: PAVFrame);
var
  ret  : Integer;
  slot : Integer;
begin
  while True do
  begin
    if Terminated then Break;

    ret := avcodec_receive_frame(DecCT, pCPUVideoframe);
    if (ret = AVERROR_EAGAIN) or (ret = AVERROR_EOF) then Break;
    if ret < 0 then Break;

    { 计算解码帧率 }
    Inc(FintFrameCount);

    { 7.5 得到一帧视频。一帧视频解码到位图 }
    slot := AcquireSlot;

    { 转换 + 用户回调放在同一把锁里：与渲染线程的“面板尺寸重建”互斥，保证不写已释放的缓冲 }
    FWorkLock.Enter;
    try
      FrameToBitmap(pCPUVideoframe, slot);
      if Assigned(FUserCallback) and Assigned(FUserBmp) then
      begin
        CopyToUserBmp(slot);
        FUserCallback(FUserBmp);
      end;
    finally
      FWorkLock.Leave;
    end;

    { 7.6 发布最新帧；这里不再 Synchronize 等待界面 }
    PublishSlot(slot);
  end;
end;

{ 解码视频帧 }
procedure TVideoDecode01.VideoDecode(DecCT: PAVCodecContext; pkt: TAVPacket; pCPUVideoframe: PAVFrame);
begin
  if avcodec_send_packet(DecCT, @pkt) = 0 then ReceiveFrames(DecCT, pCPUVideoframe);
end;

procedure TVideoDecode01.Execute;
begin
  if not FInitOK then Exit;

  { 7.7 开始解码 }
  while av_read_frame(Fpfct, @Fpkt) >= 0 do
  begin
    if Terminated then Break;

    { 解码视频帧 }
    if Fpkt.stream_index = FiVideoIndex then VideoDecode(Fpcct, Fpkt, FpCPUFrame);
    av_packet_unref(@Fpkt);
  end;

  if Terminated then Exit;

  { 7.8 播放结束：发送空包，把解码器（含帧级多线程）里缓存的剩余帧全部取出来 }
  if avcodec_send_packet(Fpcct, nil) = 0 then ReceiveFrames(Fpcct, FpCPUFrame);
end;

{ 结束通知：正常播放结束、异常结束、被 Terminate 都会走到这里；
  通过 Synchronize 在主线程回调宿主的 OnTerminate，保证只通知一次 }
procedure TVideoDecode01.DoTerminate;
begin
  if FNotified then Exit;
  FNotified := True;
  inherited DoTerminate;
end;

{ 叠加信息直接写进本槽位图的内存 DC；字体高度按缓冲高度换算，面板尺寸变化时自动重建 }
procedure TVideoDecode01.DrawOverlay(dc: HDC);
var
  oldFont   : HGDIOBJ;
  intElapsed: Cardinal;
  intDecRate: Integer;
  intShowRate: Integer;
  scaleX    : Double;
  scaleY    : Double;
  lines     : array[0..5] of string;

  procedure TextLine(const X, Y: Integer; const S: string);
  begin
    ExtTextOutW(dc, X, Y, 0, nil, PWideChar(S), Length(S), nil);
  end;

begin
  if (FFont = 0) or (FFontH <> FbufH) then
  begin
    if FFont <> 0 then DeleteObject(FFont);
    FFontH := FbufH;
    FFont  := CreateFontW(-Max(8, Round(67 * FbufH / Fpcct^.Height)), 0, 0, 0, FW_NORMAL, 0, 0, 0, DEFAULT_CHARSET, OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS, ANTIALIASED_QUALITY, DEFAULT_PITCH or FF_DONTCARE, '宋体');
  end;

  intElapsed  := GetTickCount - FintST;
  intDecRate  := Round(1000.0 * FintFrameCount / (0.000001 + intElapsed));
  intShowRate := Round(1000.0 * FintShowCount  / (0.000001 + intElapsed));
  scaleX      := FbufW / Fpcct^.Width;
  scaleY      := FbufH / Fpcct^.Height;
  lines[0] := '作者(Auth)：dbyoung@sina.com';
  lines[1] := Format('大小(Size)：%d X %d', [Fpcct^.Width, Fpcct^.Height]);
  lines[2] := Format('时长(Leng)：%0.2d 秒', [Fpfct^.duration div AV_TIME_BASE]);
  lines[3] := Format('用时(Time)：%0.2d 秒', [intElapsed div 1000]);
  lines[4] := Format('解码(Vdec)：%d 帧/秒', [intDecRate]);
  lines[5] := Format('速率(Rate)：%d 帧/秒', [intShowRate]);
  oldFont := SelectObject(dc, FFont);
  SetBkMode(dc, TRANSPARENT);
  SetTextColor(dc, RGB(255, 255, 0));
  for var i := 0 to High(lines) do TextLine(Round(20 * scaleX), Round((20 + i * 80) * scaleY), lines[i]);
  SelectObject(dc, oldFont);
end;

{ 把一帧位图画到界面（渲染线程调用）：文字写进缓冲后，一次 BitBlt 整帧上屏 }
procedure TVideoDecode01.DrawFrame(const slot: Integer);
var
  dc    : HDC;
  wndDC : HDC;
begin
  dc := FSlotDC[slot];
  if (dc = 0) or (FbufW <= 0) or (FbufH <= 0) then Exit;

  Inc(FintShowCount);
  if FbShowFrameRate then DrawOverlay(dc);
  wndDC := GetDC(FDrawUIHandle);
  if wndDC = 0 then Exit;
  try
    BitBlt(wndDC, 0, 0, FbufW, FbufH, dc, 0, 0, SRCCOPY);
  finally
    ReleaseDC(FDrawUIHandle, wndDC);
  end;
end;

end.

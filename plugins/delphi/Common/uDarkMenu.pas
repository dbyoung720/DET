unit uDarkMenu;

{ =============================================================================
  深色菜单绘制单元（可复用，纯 GDI，不使用 VCL 皮肤 / .vsf 样式）

  为什么需要它
  ------------
  Delphi 默认的 “Platform Default” ActionBar 样式下，菜单项是 TThemedMenuButton，
  文字和背景都交给 uxtheme(StyleServices) 画，ColorMap 完全不参与 ——
  结果就是“背景涂深了、字还是黑的、下拉子菜单还是浅色的”。
  另外系统菜单窗口(#32768)会自己给带子菜单的项补一个黑色小三角，自绘也盖不住。

  本单元的做法（与 PicView 一致）
  ------------------------------
  1. 把 ActionManager 切到 StandardStyle(Vcl.StdStyleActnCtrls，纯 GDI 控件集)。
  这不是皮肤：不加载任何外部样式，只换 ActionBar 的控件实现。
  切完后 顶栏 / 下拉子菜单 / 子菜单的每一项 全部由 Canvas + ColorMap 绘制，
  子菜单三角也由 VCL 用 ColorMap.FontColor 画（白色，只有一个）。
  2. 用 TStandardMenuItem 的派生类统一下拉项的行高与文字左边界。
  3. 用 TStandardMenuPopup 的派生类把上面这个类逐级传给所有子菜单。
  4. 顶栏高度 / 项间留白按当前字体与 DPI 重算（避免字被裁、右边被挡）。
  5. 右键 TPopupMenu 走 OwnerDraw（它不看 ColorMap），并把系统浅色边框换成深色。

  用法（四步）
  ----------
  // ① 建菜单项之前（例如 FormCreate / BuildUI 的第一步）
  DarkMenuInitBar(ActionManager1, barMain);

  // ② 菜单项建好之后、窗口尺寸或 DPI 变化后（幂等，可反复调用）
  DarkMenuLayoutBar(barMain);

  // ③ 右键菜单：每重建一次菜单项就调用一次
  DarkMenuSetupPopup(pmMain, barMain.Font);

  // ④ 换配色（可选）：先取默认值改其中几项，再设置回去，然后重跑 ①~③
  var S := DarkMenuDefaultStyle;
  S.BarColor := TColor($002B2B2B);
  DarkMenuSetStyle(S);

  注意事项
  --------
  * 必须在创建菜单项之前调用 DarkMenuInitBar：SetStyle 内部会重建所有控件，
  之后再建项才能拿到新样式对应的控件类。
  * DarkMenuSetupPopup 必须在新项加入后调用：自绘事件挂在 TMenuItem 上，
  新建的项不会继承旧项的 OnMeasureItem / OnAdvancedDrawItem。
  * 单元内部只用 TColor / 整数度量，没有窗体依赖，可直接给其它程序复用。
  ============================================================================= }

interface

uses Winapi.Windows, Winapi.Messages, System.Classes, System.SysUtils, System.Types, System.Math, System.ImageList, System.UITypes, System.Generics.Collections, 
     Vcl.Graphics, Vcl.Menus, Vcl.ActnMan, Vcl.ActnMenus, Vcl.Controls, Vcl.Forms, Vcl.ImgList, Vcl.ActnCtrls, Vcl.ActnColorMaps, Vcl.StdActnMenus, Vcl.StdStyleActnCtrls;

type
  { 深色菜单的配色与度量。
    颜色为 TColor（BGR 排列）；度量全部是 96 DPI 下的设计值，
    运行时按当前字体 / DPI 等比缩放，所以同一份配置在 100% 和 150% 屏上都成立。 }
  TDarkMenuStyle = record
    // ---- 颜色 ----
    BarColor: TColor;     // 菜单栏 / 下拉菜单 / 右键菜单底色
    ItemColor: TColor;    // 选中 / 悬停行底色
    BorderColor: TColor;  // 边框、分隔线
    TextColor: TColor;    // 正常文字
    DimTextColor: TColor; // 禁用文字、快捷键
    AccentColor: TColor;  // 勾选标记（✓ / ●）
    ShadowColor: TColor;  // 弹出菜单阴影
    // ---- 度量（96 DPI 设计值）----
    BarItemPad: Integer;   // 顶栏每项右侧的额外留白
    BarItemSpace: Integer; // 顶栏项间距（<=0 表示不改动控件原值）
    SubItemPadV: Integer;  // 下拉子菜单每项的额外高度
    SubTextX: Integer;     // 下拉子菜单文字统一左边界（有/无图标都对齐）
    CheckCol: Integer;     // 右键菜单左侧勾选列宽度
    SubArrowH: Integer;    // 子菜单三角的高度（96 DPI）
    SubArrowW: Integer;    // 子菜单三角的宽度（96 DPI）
    SubArrowGap: Integer;  // 三角距菜单项右边界的最小间距（96 DPI）
    RefFontH: Integer;     // 设计基准字号（= 窗体里菜单栏 Font.Height 的绝对值）
    PopupFontH: Integer;   // 右键菜单设计字号（按基准字号等比换算）
  end;

  { 默认配色：PicView 的深色方案（底色 #202020） }
function DarkMenuDefaultStyle: TDarkMenuStyle;
{ 当前生效的配色 / 度量 }
function DarkMenuStyle: TDarkMenuStyle;
{ 设置配色 / 度量（只影响之后新绘制的部分，建议随后重跑 InitBar/LayoutBar/SetupPopup） }
procedure DarkMenuSetStyle(const AStyle: TDarkMenuStyle);

{ 主菜单初始化：切换控件集 + 挂色图 + 挂自定义弹出类。
  必须在创建菜单项之前调用。 }
procedure DarkMenuInitBar(AManager: TActionManager; ABar: TActionMainMenuBar);

{ 按当前字体重算菜单栏高度、每项右侧留白与项间距，然后强制重排。
  幂等；菜单项重建后、窗口尺寸 / DPI 变化后都可调用。 }
procedure DarkMenuLayoutBar(ABar: TActionMainMenuBar);

{ 右键 TPopupMenu：打开 OwnerDraw，递归给所有项挂测量 / 绘制事件，
  并准备把弹出窗口的浅色边框换成深色。
  ABaseFont 用于换算菜单字号（一般传菜单栏的 Font，可省略）。
  AHostWnd 是菜单所属的宿主窗口（一般传菜单栏的 Handle）：用它取实际 DPI，
  这样菜单开在第二屏（3840×2160 / 150%）时字号会跟着放大，而不会停在 96 DPI。 }
procedure DarkMenuSetupPopup(APopup: TPopupMenu; ABaseFont: TFont = nil; AHostWnd: HWND = 0);

implementation

type
  { 只为访问 VCL 的 protected 成员 }
  TDarkMenuBarAccess  = class(TCustomActionBar);
  TDarkMenuCtrlAccess = class(TCustomActionControl);

  { 下拉子菜单里的一项：
    - 行高比系统默认更高（深色底上太挤很难看）
    - 文字统一左边界，有图标 / 无图标的项也能对齐
    - 分隔线只画一条（VCL 原生画“阴影 + 高光”两条，深色底上像三条） }
  TDarkMenuItem = class(TStandardMenuItem)
  protected
    function ScaledPx(AValue: Integer): Integer;
    procedure CalcBounds; override;
    procedure DrawSeparator(const Offset: Integer); override;
    procedure DrawSubMenuGlyph; override;
  end;

  { 菜单栏弹出的菜单：把 TDarkMenuItem 逐级传给所有子菜单 }
  TDarkMenuPopup = class(TStandardMenuPopup)
  private
    procedure HookGetControlClass(Sender: TCustomActionBar; AnItem: TActionClient; var ControlClass: TCustomActionControlClass);
    procedure HookGetPopupClass(Sender: TObject; var PopupClass: TCustomPopupClass);
  public
    constructor Create(AOwner: TComponent); override;
  end;

  { 事件必须是对象方法，所以用一个常驻小对象承载 }
  TDarkMenuHooks = class(TObject)
  public
    procedure GetPopupClass(Sender: TObject; var PopupClass: TCustomPopupClass);
    procedure PopupMeasureItem(Sender: TObject; ACanvas: TCanvas; var Width, Height: Integer);
    procedure PopupDrawItem(Sender: TObject; ACanvas: TCanvas; ARect: TRect; State: TOwnerDrawState);
  end;

var
  FStyle          : TDarkMenuStyle;                // 当前配色 / 度量
  FHooks          : TDarkMenuHooks;                // 事件宿主
  FInLayout       : Boolean;                       // DarkMenuLayoutBar 防重入
  GPopupFontName  : string;                        // 右键菜单字体（从菜单栏字体快照）
  GPopupFontHeight: Integer;                       // 菜单栏字号（负值，已含 DPI 缩放）
  GPopupDpi       : Integer;                       // 宿主窗口实际 DPI（0 = 未知）
  GOldProcs       : TDictionary<HWND, TFNWndProc>; // 已子类化的弹出窗口 -> 原窗口过程

  { ============================ 配色 / 度量 ============================ }

function DarkMenuDefaultStyle: TDarkMenuStyle;
begin
  // 颜色：TColor 是 BGR 排列，注释里给的是实际的 RGB
  Result.BarColor     := TColor($202020); // RGB(32,32,32)
  Result.ItemColor    := TColor($5F3A1E); // RGB(30,58,95)
  Result.BorderColor  := TColor($3A3A3A); // RGB(58,58,58)
  Result.TextColor    := clWhite;
  Result.DimTextColor := TColor($A0A0A0); // RGB(160,160,160)
  Result.AccentColor  := clWhite;
  Result.ShadowColor  := TColor($181818); // RGB(24,24,24)

  Result.BarItemPad   := 10;
  Result.BarItemSpace := 8;
  Result.SubItemPadV  := 12;
  Result.SubTextX     := 44;
  Result.CheckCol     := 26;
  Result.SubArrowH    := 16;
  Result.SubArrowW    := 9;
  Result.SubArrowGap  := 12;
  Result.RefFontH     := 22;
  Result.PopupFontH   := 14;
end;

function DarkMenuStyle: TDarkMenuStyle;
begin
  Result := FStyle;
end;

procedure DarkMenuSetStyle(const AStyle: TDarkMenuStyle);
begin
  FStyle := AStyle;
end;

{ ============================ 自定义菜单项 ============================ }

{ 画子菜单三角（统一的白色大三角）。
  VCL 原生只管 3×6 的小三角，深色底上几乎看不见，所以主菜单下拉和右键菜单
  都用这一个过程画，保证两处的形状、大小、颜色完全一致。 }
procedure DrawSubArrow(ACanvas: TCanvas; ARight, ACenterY, AH, AW: Integer; AColor: TColor);
var
  Pts  : array [0 .. 2] of TPoint;
  OldBr: TColor;
  OldSt: TBrushStyle;
begin
  if (ACanvas = nil) or (AH < 3) then Exit;
  
  if AW < 2 then AW := 2;

  Pts[0] := Point(ARight - AW, ACenterY - AH div 2);
  Pts[1] := Point(ARight, ACenterY);
  Pts[2] := Point(ARight - AW, ACenterY + AH div 2);

  with ACanvas do
  begin
    OldBr := Brush.Color;
    OldSt := Brush.Style;
    try
      Brush.Style := bsSolid;
      Brush.Color := AColor;
      Pen.Color   := AColor;
      Pen.Width   := 1;
      Polygon(Pts);
    finally
      Brush.Color := OldBr;
      Brush.Style := OldSt;
    end;
  end;
end;

{ 把 96 DPI 的设计值换算到当前字号。
  不能用 TControl.ScaleValue：菜单项控件的 DesignDPI 就是当前 DPI，换算结果恒等于原值，
  而字体本身是按 DPI 放大的，所以以“当前字号 / 设计字号”的比例换算才准。 }
function TDarkMenuItem.ScaledPx(AValue: Integer): Integer;
var
  H: Integer;
begin
  H := Abs(Font.Height);
  if (H > 0) and (FStyle.RefFontH > 0) then
    Result := MulDiv(AValue, H, FStyle.RefFontH)
  else
    Result := ScaleValue(AValue);
end;

procedure TDarkMenuItem.CalcBounds;
var
  R                 : TRect;
  Delta, TextX, PadV: Integer;
begin
  inherited CalcBounds;
  // 分隔线的行高由 VCL 自己算，不跟着加高
  if (Height <= 0) or Separator then Exit;

  CalcLayout; // 图标在“当前高度”下垂直居中

  // 文字统一左边界：VCL 对有图标的项把文字放在图标右侧、对无图标的项顶到最左，
  // 两者混排时文字会参差不齐，这里强制对齐到同一条竖线。
  TextX := ScaledPx(FStyle.SubTextX);
  if TextX > 0 then
  begin
    R     := TextBounds;
    Delta := TextX - R.Left;
    if Delta <> 0 then
    begin
      OffsetRect(R, Delta, 0);
      TextBounds := R;
      Width      := Width + Delta;
    end;
  end;

  // 有子菜单的项，右侧要给三角留出位置（VCL 原生不算这块，长文字会压到三角上）
  if (ActionClient <> nil) and ActionClient.HasItems then
    Width := Width + ScaledPx(FStyle.SubArrowGap) + ScaledPx(FStyle.SubArrowW);

  // 加高：上下各多出一点留白
  PadV := ScaledPx(FStyle.SubItemPadV);
  if PadV < 0 then
    PadV := 0;
  SetBounds(Left, Top, Width, Height + PadV);
end;

procedure TDarkMenuItem.DrawSeparator(const Offset: Integer);
var
  CY, Margin: Integer;
begin
  // 只画一条深色细线（不调用 inherited：它会把 Canvas 颜色改成背景色并画两条）
  CY               := ClientHeight div 2;
  Margin           := ScaledPx(13);
  Canvas.Pen.Width := 1;
  Canvas.Pen.Color := FStyle.BorderColor;
  Canvas.MoveTo(Margin, CY);
  Canvas.LineTo(ClientWidth - Margin, CY);
end;

procedure TDarkMenuItem.DrawSubMenuGlyph;
var
  AH, AW, Right: Integer;
begin
  if (ActionClient = nil) or (not ActionClient.HasItems) or (ActionClient.Items.VisibleCount = 0) then Exit;

  AH    := ScaledPx(FStyle.SubArrowH);
  AW    := ScaledPx(FStyle.SubArrowW);
  Right := Width - ScaledPx(FStyle.SubArrowGap);
  DrawSubArrow(Canvas, Right, Height div 2, AH, AW, FStyle.TextColor);
end;

{ ============================ 自定义弹出菜单 ============================ }

constructor TDarkMenuPopup.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  OnGetControlClass := HookGetControlClass;
  OnGetPopupClass   := HookGetPopupClass;
end;

procedure TDarkMenuPopup.HookGetControlClass(Sender: TCustomActionBar; AnItem: TActionClient; var ControlClass: TCustomActionControlClass);
begin
  if ControlClass = TStandardMenuItem then ControlClass := TDarkMenuItem;
end;

procedure TDarkMenuPopup.HookGetPopupClass(Sender: TObject; var PopupClass: TCustomPopupClass);
begin
  PopupClass := TDarkMenuPopup;
end;

procedure TDarkMenuHooks.GetPopupClass(Sender: TObject; var PopupClass: TCustomPopupClass);
begin
  PopupClass := TDarkMenuPopup;
end;

{ ============================ 主菜单 ============================ }

procedure ApplyColorMap(CM: TCustomActionBarColorMap);
begin
  if CM = nil then Exit;

  // 顶栏底色 / 下拉菜单底色
  CM.Color          := FStyle.BarColor;
  CM.MenuColor      := FStyle.BarColor;
  CM.UnusedColor    := FStyle.BarColor;
  CM.HighlightColor := FStyle.ItemColor;
  CM.ShadowColor    := FStyle.ShadowColor;

  // 文字
  CM.FontColor          := FStyle.TextColor;
  CM.HotFontColor       := FStyle.TextColor;
  CM.SelectedFontColor  := FStyle.TextColor;
  CM.BtnSelectedFont    := FStyle.TextColor;
  CM.DisabledFontColor  := FStyle.DimTextColor;
  CM.DisabledFontShadow := FStyle.BarColor;

  // 选中 / 悬停
  CM.SelectedColor    := FStyle.ItemColor;
  CM.HotColor         := FStyle.ItemColor;
  CM.BtnSelectedColor := FStyle.ItemColor;
  CM.BtnFrameColor    := FStyle.BorderColor;

  // 边框：下拉菜单的非客户区就是靠这四个颜色画的
  CM.FrameTopLeftInner     := FStyle.BorderColor;
  CM.FrameTopLeftOuter     := FStyle.BorderColor;
  CM.FrameBottomRightInner := FStyle.BorderColor;
  CM.FrameBottomRightOuter := FStyle.BorderColor;
end;

procedure DarkMenuInitBar(AManager: TActionManager; ABar: TActionMainMenuBar);
begin
  if (AManager = nil) or (ABar = nil) then Exit;

  // 切控件集：Platform Default 会用 uxtheme 画，颜色改不动；Standard 是纯 GDI。
  // SetStyle 内部会按新样式重建每个 ActionBar 的控件，所以必须赶在建菜单项之前。
  if AManager.Style <> StandardStyle then
    AManager.Style := StandardStyle;

  // 菜单栏弹出的每一级菜单都用我们自己的菜单项 / 弹出类
  ABar.OnGetPopupClass := FHooks.GetPopupClass;

  ApplyColorMap(ABar.ColorMap); // 取一次就会创建默认色图（标准样式下是 TStandardColorMap）

  if ABar.Font.Color <> FStyle.TextColor then ABar.Font.Color := FStyle.TextColor;
  if ABar.Color <> FStyle.BarColor then ABar.Color := FStyle.BarColor;

  if FStyle.BarItemSpace > 0 then ABar.Spacing := MulDiv(FStyle.BarItemSpace, Abs(ABar.Font.Height), Max(1, FStyle.RefFontH));

  ABar.Invalidate;
end;

procedure DarkMenuLayoutBar(ABar: TActionMainMenuBar);
var
  DC     : HDC;
  TM     : TTextMetric;
  OldFont: HGDIOBJ;
  TextH  : Integer;
  NeedH  : Integer;
  PadV   : Integer;
  Pad    : Integer;
  Space  : Integer;
  I      : Integer;
  AC     : TCustomActionControl;
  R      : TRect;
begin
  if (ABar = nil) or not ABar.HandleAllocated or FInLayout then Exit;

  FInLayout := True;
  try
    // 色图可能被 VCL 因样式 / 系统设置变化重建，这里顺手校正一遍（幂等）
    ApplyColorMap(ABar.ColorMap);

    // 1) 字体实际像素高度：DFM 里的 Height 未必够，宿主缩放到 150% 后尤其不够
    TextH := Abs(ABar.Font.Height);
    DC    := GetDC(ABar.Handle);
    if DC <> 0 then
      try
        OldFont := SelectObject(DC, ABar.Font.Handle);
        try
          if GetTextMetrics(DC, TM) then TextH := TM.tmHeight + TM.tmExternalLeading;
        finally
          SelectObject(DC, OldFont);
        end;
      finally
        ReleaseDC(ABar.Handle, DC);
      end;

    // 2) 栏高 = 字体高度 + 菜单项上下内边距 + 上下外边距
    PadV := 8;
    if TDarkMenuBarAccess(ABar).ItemCount > 0 then
    begin
      AC := TDarkMenuBarAccess(ABar).ActionControls[0];
      if AC <> nil then PadV := AC.Margins.Top + AC.Margins.Bottom;
    end;
    NeedH := TextH + PadV + ABar.VertMargin * 2;
    if ABar.Height <> NeedH then ABar.Height := NeedH;

    // 3) 每项右侧留白：跟着字号按比例缩放。
    // VCL 默认只留 4px，非 96 DPI 下 GDI 实际绘制的字宽比 DrawText 量出来的略宽，
    // 多出的几像素正好被右侧相邻项的不透明背景盖掉 —— 就是“菜单项右边被遮挡”。
    Pad   := Max(6, MulDiv(FStyle.BarItemPad, Abs(ABar.Font.Height), Max(1, FStyle.RefFontH)));
    for I := 0 to TDarkMenuBarAccess(ABar).ItemCount - 1 do
    begin
      AC := TDarkMenuBarAccess(ABar).ActionControls[I];
      if AC = nil then Continue;
      R := AC.Margins;
      if R.Right <> Pad then
      begin
        R.Right    := Pad;
        AC.Margins := R;
      end;
    end;

    // 4) 项间距
    Space := MulDiv(FStyle.BarItemSpace, Abs(ABar.Font.Height), Max(1, FStyle.RefFontH));
    if (FStyle.BarItemSpace > 0) and (ABar.Spacing <> Space) then ABar.Spacing := Space;

    // 5) 强制重排：项宽是自己量文字算出来的，改了留白 / 字体必须重算
    TDarkMenuBarAccess(ABar).AdjustItems;
    ABar.Invalidate;
  finally
    FInLayout := False;
  end;
end;

{ ============================ 右键 TPopupMenu ============================ }

{ 右键菜单是真正的系统菜单窗口(#32768)：
  * 客户区由我们的 OwnerDraw 负责；
  * 四周那圈 3px 的 3D 边框由系统画在非客户区，左上偏暗、右下接近纯白；
  * 带子菜单的项，系统会在 WM_DRAWITEM 返回之后再补一个很小的黑三角。

  麻烦有两点：
  1) DPI 不是 100% 时，非客户区宽度要取整，按 GetClientRect 算出来的框宽
  补画边框常常差 1~2px，右下角就留下一条白线（用户截图里的白边）。
  对策：边框每次重绘都补，并往客户区里多压 2px —— 多压的这 2px 和菜单项
  底色同色，看不出变化，但能把取整误差吃掉。
  2) 系统补画的黑三角在 WM_DRAWITEM 之后，任何自绘都盖不住。
  对策：自绘时只记录三角区域，等这次 WM_PAINT 全部结束，再整块涂回行底色
  并画上我们统一的白色大三角。

  另外：菜单窗口的客户区是在 WM_PAINT 返回之后才整体贴到窗口上的，
  在 WM_PAINT 里画的三角会被这片覆盖掉（实测），所以改用 PostMessage 延后一拍。 }

const
  WM_DARK_ARROWS = WM_APP + $4D31; // 本次绘制结束后补画三角

type
  TDarkArrowMark = record
    W: HWND;        // 所属菜单窗口（父菜单 / 子菜单各有一个 #32768）
    R: TRect;       // 需要整块覆盖的区域（客户区坐标）
    Bg: TColor;     // 该行的底色（选中时是 ItemColor）
    Right: Integer; // 三角右端 x
    AH: Integer;    // 三角高度
    AW: Integer;    // 三角宽度
  end;

var
  GMarks     : TList<TDarkArrowMark>; // 已收集到的三角位置（跨多次绘制累积）
  GPaintWnd  : HWND;                  // 正在 WM_PAINT 的菜单窗口（0 表示不在绘制中）
  GLastHooked: HWND;                  // 最近一次挂上钩子的菜单窗口（反查失败时的兜底）

const
  DARK_TIMER_ID = 1;
  DARK_TIMER_MS = 30;

  { 清掉某个菜单窗口的三角记录（整窗重绘前调用，避免菜单项变了还留着旧三角） }
procedure ClearMarks(H: HWND);
var
  I: Integer;
begin
  for I := GMarks.Count - 1 downto 0 do
    if GMarks[I].W = H then GMarks.Delete(I);
end;

{ 记录一行三角。同一行重绘（高亮进出、局部重绘）只更新，不重复添加。 }
procedure AddMark(const M: TDarkArrowMark);
var
  I: Integer;
begin
  for I := 0 to GMarks.Count - 1 do
    if (GMarks[I].W = M.W) and (GMarks[I].R.Left = M.R.Left) and (GMarks[I].R.Top = M.R.Top) and (GMarks[I].R.Right = M.R.Right) then
    begin
      GMarks[I] := M;
      Exit;
    end;
  GMarks.Add(M);
end;

{ 直接往 HDC 上画白色三角（收尾阶段用，没有 TCanvas） }
procedure DrawSubArrowDc(DC: HDC; ARight, ACenterY, AH, AW: Integer; AColor: TColor);
var
  Pts          : array [0 .. 2] of TPoint;
  Br           : HBRUSH;
  OldBr, OldPen: HGDIOBJ;
begin
  if (DC = 0) or (AH < 3) then Exit;
  
  if AW < 2 then AW := 2;

  Pts[0] := Point(ARight - AW, ACenterY - AH div 2);
  Pts[1] := Point(ARight, ACenterY);
  Pts[2] := Point(ARight - AW, ACenterY + AH div 2);

  Br := CreateSolidBrush(ColorToRGB(AColor));
  if Br = 0 then Exit;
  
  try
    OldBr  := SelectObject(DC, Br);
    OldPen := SelectObject(DC, GetStockObject(NULL_PEN));
    Polygon(DC, Pts, 3);
    SelectObject(DC, OldPen);
    SelectObject(DC, OldBr);
  finally
    DeleteObject(Br);
  end;
end;

{ 把菜单窗口的四条非客户区边涂成深灰。
  AInset > 0 时向客户区里多压这么多像素（吃掉 DPI 取整留下的浅色线）。 }
procedure PaintMenuFrames(HWND: HWND; AInset: Integer);
var
  DC    : HDC;
  RW, RC: TRect;
  Br    : HBRUSH;
begin
  DC := GetWindowDC(HWND);
  if DC = 0 then Exit;
  
  try
    GetWindowRect(HWND, RW);
    GetClientRect(HWND, RC);
    MapWindowPoints(HWND, 0, RC, 2);
    // 注意顺序：必须先拿“原始”的窗口左上角把客户区换算成窗口相对坐标，
    // 再去归零窗口矩形。写反了客户区会停在屏幕坐标上，
    // 填出来的“边框”就会把整个客户区涂掉（文字消失、右/下边框反而漏掉）。
    OffsetRect(RC, -RW.Left, -RW.Top);
    OffsetRect(RW, -RW.Left, -RW.Top);
    if AInset < 0 then AInset := 0;

    Br := CreateSolidBrush(ColorToRGB(FStyle.BorderColor));
    try
      FillRect(DC, Rect(RW.Left, RW.Top, RW.Right, RC.Top + AInset), Br);
      FillRect(DC, Rect(RW.Left, RC.Bottom - AInset, RW.Right, RW.Bottom), Br);
      FillRect(DC, Rect(RW.Left, RC.Top, RC.Left + AInset, RC.Bottom), Br);
      FillRect(DC, Rect(RC.Right - AInset, RC.Top, RW.Right, RC.Bottom), Br);
    finally
      DeleteObject(Br);
    end;
  finally
    ReleaseDC(HWND, DC);
  end;
end;

{ 客户区收尾：抹掉系统的小黑三角并画上白色大三角。
  这一步不能在 WM_PAINT 里做 —— 菜单窗口的客户区在 WM_PAINT 返回后才真正
  BitBlt 到窗口上，此时画的会被整片覆盖（实测）。所以改由 WM_PAINT 末尾
  PostMessage 一条自定义消息，等系统画完再补。 }
procedure PaintArrows(HWND: HWND);
var
  DC: HDC;
  RC: TRect;
  Br: HBRUSH;
  I : Integer;
  M : TDarkArrowMark;
  CY: Integer;
begin
  DC := GetDC(HWND);
  if DC = 0 then Exit;
  try
    GetClientRect(HWND, RC);

    // 客户区最外 1px 再补一层菜单底色：项矩形已经向右/向下多铺了 2px，
    // 这里只是兜底 —— 万一缝比 2px 还宽，剩下的浅色边也会被吃掉。
    Br := CreateSolidBrush(ColorToRGB(FStyle.BarColor));
    try
      FillRect(DC, Rect(RC.Left, RC.Top, RC.Right, RC.Top + 1), Br);
      FillRect(DC, Rect(RC.Left, RC.Bottom - 1, RC.Right, RC.Bottom), Br);
      FillRect(DC, Rect(RC.Left, RC.Top, RC.Left + 1, RC.Bottom), Br);
      FillRect(DC, Rect(RC.Right - 1, RC.Top, RC.Right, RC.Bottom), Br);
    finally
      DeleteObject(Br);
    end;

    for I := 0 to GMarks.Count - 1 do
    begin
      M := GMarks[I];
      if M.W <> HWND then Continue; // 别的菜单窗口（父/子菜单）的记录
	  
      CY := (M.R.Top + M.R.Bottom) div 2;
      Br := CreateSolidBrush(ColorToRGB(M.Bg));
      try
        FillRect(DC, M.R, Br);
      finally
        DeleteObject(Br);
      end;

      DrawSubArrowDc(DC, M.Right, CY, M.AH, M.AW, FStyle.TextColor);
    end;
  finally
    ReleaseDC(HWND, DC);
  end;
end;

function DarkPopupWndProc(HWND: HWND; Msg: UINT; wParam: wParam; lParam: lParam): LRESULT; stdcall;
var
  Old: TFNWndProc;
  DC : HDC;
  RC : TRect;
  Br : HBRUSH;
begin
  Old := nil;
  if (GOldProcs <> nil) and GOldProcs.ContainsKey(HWND) then GOldProcs.TryGetValue(HWND, Old);

  case Msg of
    WM_NCACTIVATE:
      begin
        Result := 1; // 不让系统重画激活边框
        Exit;
      end;
    WM_NCPAINT:
      begin
        Result := 0;
        PaintMenuFrames(HWND, 2);
        Exit;
      end;
    WM_ERASEBKGND:
      begin
        // 系统默认用 COLOR_MENU（浅色）擦背景，尺寸变化后会露出白条。
        // 换成菜单底色，任何没被项盖住的地方都是深色。
        DC := HDC(wParam);
        if DC <> 0 then
        begin
          GetClientRect(HWND, RC);
          Br := CreateSolidBrush(ColorToRGB(FStyle.BarColor));
          try
            FillRect(DC, RC, Br);
          finally
            DeleteObject(Br);
          end;
        end;
        // 关键：局部重绘时系统可能“只擦不画”，这一片会把已经画好的文字盖掉。
        // 擦完立刻作废客户区，逼菜单把各项重画一遍。
        InvalidateRect(HWND, nil, False);
        Result := 1;
        Exit;
      end;
    WM_PAINT:
      begin
        ClearMarks(HWND);
        GPaintWnd := HWND;
        try
          if Assigned(Old) then
            Result := CallWindowProc(Old, HWND, Msg, wParam, lParam)
          else
            Result := DefWindowProc(HWND, Msg, wParam, lParam);
        finally
          GPaintWnd := 0;
        end;
        PaintMenuFrames(HWND, 2);
        // 无条件发：即使没有子菜单三角，也要把客户区四边那一圈补成深色
        PostMessage(HWND, WM_DARK_ARROWS, 0, 0);
        Exit;
      end;
    WM_DARK_ARROWS:
      begin
        PaintMenuFrames(HWND, 0);
        PaintArrows(HWND);
        Result := 0;
        Exit;
      end;
    WM_TIMER:
      begin
        // 系统会在不经过 WM_PAINT / WM_NCPAINT 的情况下重画边框和子菜单三角
        // （打开子菜单、移出菜单、窗口位置变化时都出现过），所以挂个定时器兜底。
        if wParam = DARK_TIMER_ID then
        begin
          PaintMenuFrames(HWND, 0);
          PaintArrows(HWND);
          Result := 0;
          Exit;
        end;
      end;
    WM_NCDESTROY:
      begin
        KillTimer(HWND, DARK_TIMER_ID);
        if GLastHooked = HWND then
          GLastHooked := 0;
        if GOldProcs <> nil then GOldProcs.Remove(HWND); // 交给原过程收尾
      end;
  end;

  if Assigned(Old) then
    Result := CallWindowProc(Old, HWND, Msg, wParam, lParam)
  else
    Result := DefWindowProc(HWND, Msg, wParam, lParam);
end;

{ 由菜单的绘制 DC 反查它属于哪个菜单窗口(#32768)。
  注意：不能拿 TPopupMenu.WindowHandle ——
  TMenu.WindowHandle 存的是菜单的“宿主窗口”(Application.Handle)，不是菜单窗口本身。 }
function PopupWindowOfDc(DC: HDC): HWND;
var
  Buf: array [0 .. 63] of Char;
begin
  Result := 0;
  if DC = 0 then Exit;
  Result := WindowFromDC(DC);
  if Result = 0 then Exit;
  if GetClassName(Result, Buf, SizeOf(Buf)) = 0 then Exit;
  
  if StrComp(Buf, '#32768') <> 0 then Result := 0;
end;

procedure EnsurePopupBorder(DC: HDC);
var
  H  : HWND;
  Old: TFNWndProc;
begin
  H := PopupWindowOfDc(DC);
  if (H = 0) or GOldProcs.ContainsKey(H) then Exit;

  Old := TFNWndProc(SetWindowLongPtr(H, GWL_WNDPROC, NativeInt(@DarkPopupWndProc)));
  if Assigned(Old) then
  begin
    GOldProcs.Add(H, Old);
    GLastHooked := H;
    // 系统那圈浅色边框在我们的钩子挂上之前就画好了，这里强制重画一次
    RedrawWindow(H, nil, 0, RDW_FRAME or RDW_INVALIDATE or RDW_UPDATENOW);
    // 定时器兜底：系统经常绕过 WM_PAINT / WM_NCPAINT 直接重画边框和三角
    SetTimer(H, DARK_TIMER_ID, DARK_TIMER_MS, nil);
  end;
end;

{ 取某个窗口的实际 DPI。
  菜单栏字体是否被 VCL 按当前屏幕缩放并不保证（窗体被宿主 SetParent 后尤其如此），
  只靠“菜单栏字号 / 设计字号”推算，菜单开在第二屏(3840×2160 / 150%) 时字号就会停在
  96 DPI 的水平 —— 这正是“右键菜单字太小”的原因。所以这里直接问系统要窗口 DPI。 }
type
  TGetDpiForWindow = function(HWND: HWND): UINT; stdcall;

function DpiOfWindow(HWND: HWND): Integer;
var
  P : Pointer;
  DC: HDC;
begin
  Result := 0;
  if HWND = 0 then Exit;

  // Win10 1607+：GetDpiForWindow。动态取地址，老系统上不会因为缺导出而崩。
  P := GetProcAddress(GetModuleHandle('user32.dll'), 'GetDpiForWindow');
  if P <> nil then
  begin
    try
      Result := TGetDpiForWindow(P)(HWND);
    except
      Result := 0;
    end;
    if Result > 0 then
      Exit;
  end;

  // 兜底：窗口 DC 的 LOGPIXELSY
  DC := GetDC(HWND);
  if DC <> 0 then
    try
      Result := GetDeviceCaps(DC, LOGPIXELSY);
    finally
      ReleaseDC(HWND, DC);
    end;
end;

{ 右键菜单的缩放系数。
  取「菜单栏字号比例」与「宿主窗口 DPI 比例」两者中较大的那个：
  * 任何一个已经反映了 DPI，结果就正确；
  * 两者都取了最大值，所以不会出现“漏缩”或“缩两遍”（它们本来就相等）。
  注意：测量(OnMeasureItem) 与绘制(OnDrawItem) 必须走同一个函数，
  不能用各自 DC 的 DPI —— VCL 测量时用的往往不是菜单窗口自己的 DC，
  两边不一致排出来的宽度和画出来的就对不上。 }
function PopupScale: Double;
var
  BarH: Integer;
  S   : Double;
begin
  S    := 1;
  BarH := Abs(GPopupFontHeight);
  if (BarH > 0) and (FStyle.RefFontH > 0) then S := BarH / FStyle.RefFontH;
  if (GPopupDpi > 96) and (GPopupDpi / 96 > S) then S := GPopupDpi / 96;
  if S < 1 then S := 1;
  if S > 4 then S := 4;
  Result := S;
end;

{ 右键菜单字号：以 96 DPI 设计值乘以上面的缩放系数。 }
function PopupFontHeight: Integer;
begin
  Result := -Round(FStyle.PopupFontH * PopupScale);
  if Result = 0 then Result := -FStyle.PopupFontH;
end;

{ 测量与绘制必须用同一套字体，否则排出来的宽度和画出来的对不上 }
procedure SetupPopupCanvas(ACanvas: TCanvas);
begin
  if GPopupFontName <> '' then
    ACanvas.Font.Name := GPopupFontName
  else
    ACanvas.Font.Name := Screen.MenuFont.Name;
  ACanvas.Font.Height := PopupFontHeight;
  ACanvas.Font.Style  := []; // 右键菜单用常规字重，和顶栏区分
  ACanvas.Font.Color  := FStyle.TextColor;
end;

{ 三角尺寸的换算基准：与右键菜单字号用同一个缩放系数。
  刻意不用右键菜单自己的字号 —— 它比菜单栏小一号，按它换算出来的三角会明显
  比主菜单下拉的小一圈，两处对不上。
  菜单栏字号已含 DPI 时，这个值与菜单栏字号完全相同（不改变现有效果）；
  菜单栏没被缩放时，三角跟着窗口 DPI 一起放大，不会比文字小。 }
function PopupArrowBase: Integer;
begin
  Result := Round(FStyle.RefFontH * PopupScale);
  if Result <= 0 then Result := FStyle.RefFontH;
end;

function PopupArrowPx(AValue: Integer): Integer;
begin
  if FStyle.RefFontH > 0 then
    Result := MulDiv(AValue, PopupArrowBase, FStyle.RefFontH)
  else
    Result := AValue;
  if Result < 1 then Result := 1;
end;

function PopupArrowSpace: Integer;
begin
  Result := PopupArrowPx(FStyle.SubArrowGap) + PopupArrowPx(FStyle.SubArrowW);
end;

{ 标题里 #9 之后是快捷键，右对齐显示 }
procedure SplitCaption(const S: string; out LeftText, RightText: string);
var
  P: Integer;
begin
  P := Pos(#9, S);
  if P > 0 then
  begin
    LeftText  := Copy(S, 1, P - 1);
    RightText := Copy(S, P + 1, MaxInt);
  end
  else
  begin
    LeftText  := S;
    RightText := '';
  end;
end;

procedure TDarkMenuHooks.PopupMeasureItem(Sender: TObject; ACanvas: TCanvas; var Width, Height: Integer);
var
  It   : TMenuItem;
  L, R : string;
  Em   : Integer;
  Check: Integer;
begin
  if not(Sender is TMenuItem) then Exit;
  It := TMenuItem(Sender);

  SetupPopupCanvas(ACanvas);
  Em := ACanvas.TextHeight('Wg');
  if Em <= 0 then Em := 16;

  // 菜单窗口已经存在，顺便把浅色边框处理掉
  EnsurePopupBorder(ACanvas.Handle);

  if It.IsLine then
  begin
    Width  := Em * 8;
    Height := Max(6, Em div 2);
    Exit;
  end;

  SplitCaption(It.Caption, L, R);
  Check := MulDiv(FStyle.CheckCol, Em, 14);
  Width := Check + ACanvas.TextWidth(L) + Em * 2;
  if R <> '' then Width := Width + ACanvas.TextWidth(R) + Em;
  if It.Count > 0 then Width := Width + PopupArrowSpace(); // 给子菜单三角留位置
  Height  := Em + Em div 2;
end;

procedure TDarkMenuHooks.PopupDrawItem(Sender: TObject; ACanvas: TCanvas; ARect: TRect; State: TOwnerDrawState);
var
  It        : TMenuItem;
  L, R, Mark: string;
  LImages   : TCustomImageList;
  Em, Check : Integer;
  CY, OldBk : Integer;
  TextR, KR : TRect;
  H         : HWND;
  M         : TDarkArrowMark;
begin
  if not(Sender is TMenuItem) then Exit;
  
  It := TMenuItem(Sender);
  SetupPopupCanvas(ACanvas);
  EnsurePopupBorder(ACanvas.Handle);
  Em := ACanvas.TextHeight('Wg');
  if Em <= 0 then Em  := 16;
  Check := MulDiv(FStyle.CheckCol, Em, 14);
  CY    := (ARect.Top + ARect.Bottom) div 2;

  // 整行底色。向右、向下各多铺 2px：DPI 不是 100% 时，菜单项矩形会比客户区
  // 窄 1~2px，那条缝露出来的是系统浅色底 —— 也就是偶发的“右侧 / 底部白线”。
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := FStyle.BarColor;
  ACanvas.FillRect(Rect(ARect.Left, ARect.Top, ARect.Right + 2, ARect.Bottom + 2));

  if It.IsLine then
  begin
    ACanvas.Pen.Width := 1;
    ACanvas.Pen.Color := FStyle.BorderColor;
    ACanvas.MoveTo(ARect.Left + Em div 2, CY);
    ACanvas.LineTo(ARect.Right - Em div 2, CY);
    Exit;
  end;

  // 选中行（同样多铺 2px，高亮才能顶到边）
  if (odSelected in State) and It.Enabled then
  begin
    ACanvas.Brush.Color := FStyle.ItemColor;
    ACanvas.FillRect(Rect(ARect.Left, ARect.Top, ARect.Right + 2, ARect.Bottom + 2));
  end;

  SplitCaption(It.Caption, L, R);

  OldBk := SetBkMode(ACanvas.Handle, TRANSPARENT);
  try
    ACanvas.Brush.Style := bsClear;

    // 图标：有 ImageList 就画图标，没有就看勾选状态
    LImages := It.GetImageList;
    if (LImages <> nil) and (It.ImageIndex >= 0) and (It.ImageIndex < LImages.Count) then
      LImages.Draw(ACanvas, ARect.Left + MulDiv(6, Em, 14), CY - LImages.Height div 2, It.ImageIndex, It.Enabled)
    else if It.Checked then
    begin
      if It.RadioItem then
        Mark := '●'
      else
        Mark             := '✓';
      ACanvas.Font.Color := FStyle.AccentColor;
      TextR              := Rect(ARect.Left, ARect.Top, ARect.Left + Check, ARect.Bottom);
      Winapi.Windows.DrawTextW(ACanvas.Handle, PWideChar(Mark), Length(Mark), TextR, DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;

    // 主文字
    if It.Enabled then
      ACanvas.Font.Color := FStyle.TextColor
    else
      ACanvas.Font.Color := FStyle.DimTextColor;

    TextR := Rect(ARect.Left + Check, ARect.Top, ARect.Right - Em, ARect.Bottom);
    if It.Count > 0 then TextR.Right := TextR.Right - PopupArrowSpace();
    if R <> '' then TextR.Right := TextR.Right - ACanvas.TextWidth(R) - Em div 2;

    Winapi.Windows.DrawTextW(ACanvas.Handle, PWideChar(L), Length(L), TextR, DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX or DT_END_ELLIPSIS);

    // 快捷键：右对齐、暗一档
    if R <> '' then
    begin
      if It.Enabled then
        ACanvas.Font.Color := FStyle.DimTextColor
      else
        ACanvas.Font.Color := FStyle.DimTextColor;

      KR := Rect(ARect.Left, ARect.Top, ARect.Right - Em, ARect.Bottom);
      if It.Count > 0 then KR.Right := KR.Right - PopupArrowSpace();
      Winapi.Windows.DrawTextW(ACanvas.Handle, PWideChar(R), Length(R), KR, DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
    end;

    // 子菜单三角：系统会在 WM_DRAWITEM 返回后自己补一个很小的黑三角。
    // 这里只记录区域，由 WM_DARK_ARROWS（或定时器）盖掉并重画白色大三角。
    if It.Count > 0 then
    begin
      H := PopupWindowOfDc(ACanvas.Handle);
      if H = 0 then H := GPaintWnd;
      if H = 0 then H := GLastHooked;
      if H <> 0 then
      begin
        M.W := H;
        M.R := Rect(ARect.Right - PopupArrowSpace(), ARect.Top, ARect.Right, ARect.Bottom);
        if (odSelected in State) and It.Enabled then
          M.Bg := FStyle.ItemColor
        else
          M.Bg  := FStyle.BarColor;
        M.Right := ARect.Right - PopupArrowPx(FStyle.SubArrowGap);
        M.AH    := PopupArrowPx(FStyle.SubArrowH);
        M.AW    := PopupArrowPx(FStyle.SubArrowW);
        AddMark(M);

        // 不在 WM_PAINT 里的重绘（高亮进出、子菜单展开等局部重绘）
        // 不会触发窗口过程里的收尾，这里自己发一条。
        if H <> GPaintWnd then PostMessage(H, WM_DARK_ARROWS, 0, 0);
      end;
    end;
  finally
    SetBkMode(ACanvas.Handle, OldBk);
  end;
end;

procedure StyleMenuItem(AItem: TMenuItem);
begin
  AItem.OnMeasureItem      := FHooks.PopupMeasureItem;
  AItem.OnAdvancedDrawItem := FHooks.PopupDrawItem;
  for var I := 0 to AItem.Count - 1 do StyleMenuItem(AItem.Items[I]);
end;

procedure StyleMenuItems(AMenu: TMenu);
begin
  if AMenu = nil then Exit;
  for var I := 0 to AMenu.Items.Count - 1 do StyleMenuItem(AMenu.Items[I]);
end;

procedure DarkMenuSetupPopup(APopup: TPopupMenu; ABaseFont: TFont; AHostWnd: HWND);
begin
  if APopup = nil then Exit;
  if ABaseFont <> nil then
  begin
    GPopupFontName   := ABaseFont.Name;
    GPopupFontHeight := ABaseFont.Height;
  end;

  // 每次重建菜单都重新取一次：菜单可能开在另一块屏幕上，DPI 已经变了
  GPopupDpi := DpiOfWindow(AHostWnd);

  APopup.OwnerDraw := True;
  StyleMenuItems(APopup);
end;

initialization
  FStyle    := DarkMenuDefaultStyle;
  GMarks    := TList<TDarkArrowMark>.Create;
  FHooks    := TDarkMenuHooks.Create;
  GOldProcs := TDictionary<HWND, TFNWndProc>.Create;

finalization
  FreeAndNil(GMarks);
  FreeAndNil(GOldProcs);
  FreeAndNil(FHooks);

end.

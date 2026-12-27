unit uDllExe;
{
  Func : EXE Form Excute / EXE Form Close;
  Auth : dbyoung@sina.com
  Time : 2023-02-15
}

interface

uses Winapi.Windows, Winapi.Messages, System.Classes, System.SysUtils, System.Math, System.StrUtils, System.Types, Vcl.Controls, Vcl.Forms, uCommon, uTabView;

{ 创建 EXE Form }
procedure CreateEXEForm(const strFileName: string);

{ 销毁 EXE Form；APage 为模块所在的页签内容容器 }
procedure FreeEXEForm(APage: TTabPage);

implementation

const
  { 等目标程序创建主窗口的最长时间：超过这个时间还找不到，就当作“标题匹配不上”处理 }
  c_intExeWaitMs   = 6000;
  c_intExeWaitMax  = 8;
  c_intExeGuardMax = 8;

type
  TExeWait = record
    Tab : THandle;
    Tick: UInt64;
  end;

  { 窗口守卫：记录“哪个页签正在等哪个进程”，用来按页签装卸 WinEvent 钩子 }
  TExeGuard = record
    Tab : THandle;
    PID : DWORD;
    Hook: THandle;
  end;

var
  { 各页签的等待起始时刻（定长数组，运行期不分配内存） }
  g_ExeWaits: array[0..c_intExeWaitMax - 1] of TExeWait;

  { 各页签的窗口守卫（同样定长，不分配内存） }
  g_ExeGuards: array[0..c_intExeGuardMax - 1] of TExeGuard;

{ 在后台线程里把窗口挪出屏幕。
  SetWindowPos 对别的进程的窗口是同步消息：目标线程正忙着创建自己的窗口时，调用方会一直等到
  它能够处理消息为止（实测 200ms 左右）。这活儿放在 det 的界面线程里会把整个程序卡住，
  所以丢给一个一次性线程 —— 它等多久都无所谓，det 的界面照常响应。
  这里必须用同步调用（而不是 SWP_ASYNCWINDOWPOS），因为只有同步调用才保证“窗口真正显示
  到屏幕上之前”就已经被挪走了；异步投递会排在目标线程自己的消息队列后面，等于白做 }
function MoveOffscreenThread(p: Pointer): DWORD; stdcall;
begin
  Result := 0;
  if not IsWindow(THandle(p)) then Exit;

  { 这个线程可能要等上百毫秒才真正动手。如果这期间窗口已经被挂进页签了，就不要再挪，
    否则会把刚嵌好的窗口推出页签（顶层窗口的父是桌面，被 SetParent 之后父就是页签） }
  if GetAncestor(THandle(p), GA_PARENT) <> GetDesktopWindow() then Exit;

  SetWindowPos(THandle(p), 0, -32000, -32000, 0, 0, SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE or SWP_NOREDRAW);
end;

{ 窗口守卫回调：盯住目标进程的“窗口创建 / 窗口显示”事件。
  有的程序（注册表编辑器就是）不理 STARTUPINFO 里的 SW_HIDE，窗口一创建就把自己显示出来；
  等我们 20ms 的定时器发现它时，它已经在屏幕上画过一两帧了 —— 这就是“闪一下”。
  这里在事件到达的 1~2ms 内把窗口挪到屏幕外并藏起来，通常赶在画面合成为屏幕之前。
  注意：EVENT_OBJECT_CREATE 到达时窗口还没有显示，此时只挪位置不调用 ShowWindow，
  等于让它在屏幕外完成“出生”，程序稍后自己 ShowWindow 时用户也看不见。 }
procedure ExeGuardHookProc(hWinEventHook: THandle; event: DWORD; hWnd: THandle; idObject, idChild: LongInt; idEventThread, dwmsEventTime: DWORD); stdcall;
var
  I    : Integer;
  PID  : DWORD;
  dwTid: DWORD;
begin
  if (event <> EVENT_OBJECT_CREATE) and (event <> EVENT_OBJECT_SHOW) then Exit;
  if (hWnd = 0) or (idObject <> OBJID_WINDOW) or (idChild <> CHILDID_SELF) then Exit;

  PID := 0;
  GetWindowThreadProcessId(hWnd, @PID);
  if PID = 0 then Exit;

  for I := Low(g_ExeGuards) to High(g_ExeGuards) do
  begin
    if g_ExeGuards[I].PID <> PID then Continue;

    { 只处理这个进程的独立顶层“主窗口”：
      - 子窗口不动；
      - 有 Owner 的不动（对话框、菜单、提示框都带 Owner），否则会把程序自己弹出的
        菜单和提示一起藏掉；
      - 必须带标题栏或可调边框。菜单、tooltip、IME 候选窗都没有这两样；
        反过来不能靠“没有 WS_POPUP”来筛 —— VCL 写的主窗口（MiniPlayer 就是）本身就是
        WS_POPUP 样式，那样会把真正要藏的主窗口漏掉 }
    if GetAncestor(hWnd, GA_ROOT) <> hWnd then Exit;
    if (GetWindowLongPtr(hWnd, GWL_STYLE) and WS_CHILD) <> 0 then Exit;
    if GetWindow(hWnd, GW_OWNER) <> 0 then Exit;
    if (GetWindowLongPtr(hWnd, GWL_STYLE) and (WS_CAPTION or WS_THICKFRAME)) = 0 then Exit;

    { 交给后台线程去挪（见 MoveOffscreenThread 的说明），det 的界面不会被它拖住。
      这里刻意不调 ShowWindow 系列：投递出去的隐藏消息可能比后面 SetParentForm 里的
      SW_SHOW 还晚到，反而把嵌好的窗口又藏起来。把窗口放到屏幕外就足够了 }
    CloseHandle(CreateThread(nil, 0, @MoveOffscreenThread, Pointer(hWnd), 0, dwTid));
    Exit;
  end;
end;

{ 卸掉某个页签的窗口守卫 }
procedure ClearExeGuard(const Tab: THandle);
begin
  if Tab = 0 then Exit;

  for var I := Low(g_ExeGuards) to High(g_ExeGuards) do
    if g_ExeGuards[I].Tab = Tab then
    begin
      if g_ExeGuards[I].Hook <> 0 then UnhookWinEvent(g_ExeGuards[I].Hook);
      g_ExeGuards[I].Tab  := 0;
      g_ExeGuards[I].PID  := 0;
      g_ExeGuards[I].Hook := 0;
    end;
end;

{ 给某个页签装上窗口守卫，盯住指定进程。按进程过滤，系统的其它事件不会送过来 }
procedure InstallExeGuard(const Tab: THandle; const PID: DWORD);
begin
  if (Tab = 0) or (PID = 0) then Exit;

  ClearExeGuard(Tab);   { 同一页签只保留一个 }

  var iSlot := -1;
  for var I := Low(g_ExeGuards) to High(g_ExeGuards) do
    if g_ExeGuards[I].Tab = 0 then
    begin
      iSlot := I;
      Break;
    end;
  if iSlot < 0 then Exit;   { 槽位满（8 个程序同时启动才可能），退化为原来的定时器方案 }

  g_ExeGuards[iSlot].Tab := Tab;
  g_ExeGuards[iSlot].PID := PID;
  g_ExeGuards[iSlot].Hook := SetWinEventHook(EVENT_OBJECT_CREATE, EVENT_OBJECT_SHOW, 0, @ExeGuardHookProc, PID, 0, WINEVENT_OUTOFCONTEXT);
end;

{ 登记一个页签开始等待 EXE 主窗口 }
procedure MarkExeWait(const Tab: THandle);
begin
  if Tab = 0 then Exit;

  var iSlot := -1;
  for var I := Low(g_ExeWaits) to High(g_ExeWaits) do
    if g_ExeWaits[I].Tab = Tab then
    begin
      iSlot := I;
      Break;
    end;

  if iSlot < 0 then
    for var I := Low(g_ExeWaits) to High(g_ExeWaits) do
      if (g_ExeWaits[I].Tab = 0) or (not IsWindow(g_ExeWaits[I].Tab)) then
      begin
        iSlot := I;
        Break;
      end;

  if iSlot < 0 then Exit;

  g_ExeWaits[iSlot].Tab  := Tab;
  g_ExeWaits[iSlot].Tick := GetTickCount64;
end;

{ 等待是否已经超时；没有登记过的页签按“已超时”处理 }
function ExeWaitExpired(const Tab: THandle): Boolean;
begin
  Result := True;
  for var I := Low(g_ExeWaits) to High(g_ExeWaits) do
    if g_ExeWaits[I].Tab = Tab then
      Exit(GetTickCount64 - g_ExeWaits[I].Tick >= UInt64(c_intExeWaitMs));
end;

{ 结束等待 }
procedure ClearExeWait(const Tab: THandle);
begin
  for var I := Low(g_ExeWaits) to High(g_ExeWaits) do
    if g_ExeWaits[I].Tab = Tab then g_ExeWaits[I].Tab := 0;
end;

var
  g_FindClass : string  = '';
  g_FindHidden: THandle = 0;

{ 按类名找“隐藏着的”顶层窗口：我们是用 SW_HIDE 启动它的，找不到就说明标题对不上 }
function EnumHiddenByClassProc(hWnd: THandle; lParam: LPARAM): BOOL; stdcall;
var
  cls: array[0..255] of Char;
begin
  Result := True;

  { 只要隐藏的：桌面上已经打开的同类窗口是可见的，绝不能把别人的窗口抢进页签 }
  if IsWindowVisible(hWnd) then Exit;
  if GetWindowLongPtr(hWnd, GWL_STYLE) and WS_CHILD <> 0 then Exit;

  cls[0] := #0;
  GetClassName(hWnd, cls, 256);
  if not SameText(string(cls), g_FindClass) then Exit;

  g_FindHidden := hWnd;
  Result       := False;
end;

function FindHiddenWindowByClass(const strClass: string): THandle;
begin
  g_FindClass  := strClass;
  g_FindHidden := 0;
  EnumWindows(@EnumHiddenByClassProc, 0);
  Result := g_FindHidden;
end;

{ 查找 EXE 的主窗体是否成功创建 }
procedure FindExeFormCreate(hWnd: THandle; uMsg, idEvent: UINT; dwTime: DWORD); stdcall;
var 
  strFileName         : string;
  hEXEFormHandle      : THandle;
  strTitle1, strTitle2: string;
  PID                 : DWORD;
begin
  var RzTab := FindTabSheetByHandle(THandle(idEvent));
  if RzTab = nil then Exit;

  var strInfo := RzTab.Hint;
  if Trim(strInfo) = '' then Exit;
  
  var strExeFormClassName := strInfo.Split([';'])[3];
  var strExeFormTitleName := strInfo.Split([';'])[4];
  if strExeFormTitleName.Contains('(') then
  begin
    var iPos  := strExeFormTitleName.IndexOf('(');
    strTitle1 := strExeFormTitleName.Substring(0, iPos);
    strTitle2 := strExeFormTitleName.Substring(iPos + 1, strExeFormTitleName.IndexOf(')') - iPos - 1);
  end
  else
  begin
    strTitle1 := strExeFormTitleName;
    strTitle2 := '';
  end;

  var hEXEFormHandle1 := FindWindow(PChar(strExeFormClassName), PChar(strTitle1));
  var hEXEFormHandle2 := FindWindow(PChar(strExeFormClassName), PChar(strTitle2));
  if (hEXEFormHandle1 = 0) and (hEXEFormHandle2 = 0) then
  begin
    { 窗口还没创建出来是正常的（程序刚启动），等够时间再说 }
    if not ExeWaitExpired(idEvent) then Exit;

    { 超时。标题多半对不上，退一步按“类名 + 隐藏”找一次：只有我们刚启动的那个窗口是隐藏的，桌面上已经打开的同类窗口是可见的，不会被误认 }
    hEXEFormHandle1 := FindHiddenWindowByClass(strExeFormClassName);
    if hEXEFormHandle1 = 0 then
    begin
      KillTimer(Application.MainForm.Handle, idEvent);
      ClearExeWait(idEvent);
      ClearExeGuard(idEvent);   { 放弃等待，守卫也必须撤掉，否则进程以后的窗口全被藏起来 }
      MyMSG(Application.MainForm.Handle, Format('程序已经启动，但没有找到它的主窗口（类名：%s）。' + sLineBreak + '请检查配置中该程序的窗口类名与标题是否正确。', [strExeFormClassName]));
      Exit;
    end;
  end;

  { 窗体找到了 }
  hEXEFormHandle := Ifthen(hEXEFormHandle1 <> 0, hEXEFormHandle1, hEXEFormHandle2);

  { 关闭定时器，结束等待计时 }
  KillTimer(Application.MainForm.Handle, idEvent);
  ClearExeWait(idEvent);

  { 窗口已经落到我们手里，守卫到此为止：不卸掉的话，下面 SetParentForm 里那次 SW_SHOW 会被它当成“程序自己弹窗”，立刻又藏起来，页签里就永远看不到内容 }
  ClearExeGuard(idEvent);

  { 页签图标 }
  GetWindowThreadProcessId(hEXEFormHandle, @PID);
  strFileName      := GetProcessName(PID, true);
  rzTab.ImageIndex := SetTabSheetExeIcon(strFileName, rzTab);

  { 将 EXE 主窗体放置到 Tab 窗口中；嵌入成功才把句柄记入页签（关闭页签时据此结束进程） }
  if SetParentForm(hEXEFormHandle, RzTab) then
  begin
    RzTab.DisabledIndex := hEXEFormHandle;
    Application.MainForm.OnResize(nil);
  end;

  { 恢复光标位置 }
  if Application.MainForm.Hint.Contains(';') then
  begin
    var X := StrToIntDef(Application.MainForm.Hint.Split([';'])[0], 0);
    var Y := StrToIntDef(Application.MainForm.Hint.Split([';'])[1], 0);
    Mouse.CursorPos := Point(X, Y);
  end;
end;

{ 创建 EXE Form }
procedure CreateEXEForm(const strFileName: string);
var
  si: TStartupInfo;
  pi: TProcessInformation;
begin
  ClearRegeditView;

  { 保存当前光标位置；有的程序会修改光标位置 }
  var pt := Mouse.CursorPos;
  Application.MainForm.Hint := Format('%d;%d', [pt.X, pt.Y]);

  { 记下开始等待的时刻，FindExeFormCreate 用它判断什么时候该放弃 }
  MarkExeWait(GetActiveTabSheet.Handle);

  { 查找 EXE 的主窗体是否成功创建。间隔取 20ms：一是缩短“点下去”到“嵌进页签”的空白，二是有些程序（注册表编辑器）创建窗口时就自己显示，找得越快，露在屏幕上的时间越短 }
  SetTimer(Application.MainForm.Handle, GetActiveTabSheet.Handle, 20, @FindExeFormCreate);

  { 创建 EXE 进程，并隐藏窗体 }
  ZeroMemory(@si, SizeOf(si));
  si.cb          := SizeOf(TStartupInfo);
  si.dwFlags     := STARTF_USESHOWWINDOW + STARTF_USEPOSITION + STARTF_USESIZE;
  si.wShowWindow := SW_HIDE;
  si.dwX         := 0;
  si.dwY         := 0;
  si.dwXSize     := 800;
  si.dwYSize     := 600;
  { 用挂起方式创建：进程先不跑，我们趁这段时间把窗口守卫装好，再让它跑起来。这样它的窗口从“创建”的那一刻起就在我们的视野内，不会出现先显示后被抓的画面 }
  if CreateProcess(nil, PChar(strFileName), nil, nil, False, CREATE_SUSPENDED, nil, nil, si, pi) then
  begin
    InstallExeGuard(GetActiveTabSheet.Handle, pi.dwProcessId);
    ResumeThread(pi.hThread);
    CloseHandle(pi.hProcess);
    CloseHandle(pi.hThread);
  end
  else
  begin
    KillTimer(Application.MainForm.Handle, GetActiveTabSheet.Handle);
    ClearExeWait(GetActiveTabSheet.Handle);
    ClearExeGuard(GetActiveTabSheet.Handle);
  end;
 end;

{ 销毁 EXE Form }
procedure FreeEXEForm(APage: TTabPage);
begin
  if APage = nil then Exit;
  if APage.DisabledIndex = -1 then Exit;

  { 销毁可能存在的计时器，并清掉等待记录与窗口守卫 }
  KillTimer(Application.MainForm.Handle, APage.Handle);
  ClearExeWait(APage.Handle);
  ClearExeGuard(APage.Handle);

  { 关闭窗体 }
  PostMessage(APage.DisabledIndex, WM_SYSCOMMAND, SC_CLOSE, 0);
end;

end.

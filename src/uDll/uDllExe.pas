unit uDllExe;
{
  Func : EXE Form Excute / EXE Form Close;
  Auth : dbyoung@sina.com
  Time : 2023-02-15
}

interface

uses Winapi.Windows, Winapi.Messages, System.Classes, System.SysUtils, System.Math, System.StrUtils, System.Types, Vcl.Controls, Vcl.Forms, uCommon;

{ 创建 EXE Form }
procedure CreateEXEForm(const strFileName: string);

{ 销毁 EXE Form }
procedure FreeEXEForm();

implementation

const
  { 等目标程序创建主窗口的最长时间：超过这个时间还找不到，就当作“标题匹配不上”处理 }
  c_intExeWaitMs  = 6000;
  c_intExeWaitMax = 8;

type
  TExeWait = record
    Tab : THandle;
    Tick: UInt64;
  end;

var
  { 各页签的等待起始时刻（定长数组，运行期不分配内存） }
  g_ExeWaits: array[0..c_intExeWaitMax - 1] of TExeWait;

{ 登记一个页签开始等待 EXE 主窗口 }
procedure MarkExeWait(const Tab: THandle);
var
  I, iSlot: Integer;
begin
  if Tab = 0 then Exit;

  iSlot := -1;
  for I := Low(g_ExeWaits) to High(g_ExeWaits) do
    if g_ExeWaits[I].Tab = Tab then
    begin
      iSlot := I;
      Break;
    end;

  if iSlot < 0 then
    for I := Low(g_ExeWaits) to High(g_ExeWaits) do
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
var
  I: Integer;
begin
  Result := True;
  for I := Low(g_ExeWaits) to High(g_ExeWaits) do
    if g_ExeWaits[I].Tab = Tab then
      Exit(GetTickCount64 - g_ExeWaits[I].Tick >= UInt64(c_intExeWaitMs));
end;

{ 结束等待 }
procedure ClearExeWait(const Tab: THandle);
var
  I: Integer;
begin
  for I := Low(g_ExeWaits) to High(g_ExeWaits) do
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
      MyMSG(Application.MainForm.Handle, Format('程序已经启动，但没有找到它的主窗口（类名：%s）。' + sLineBreak + '请检查配置中该程序的窗口类名与标题是否正确。', [strExeFormClassName]));
      Exit;
    end;
  end;

  { 窗体找到了 }
  hEXEFormHandle := Ifthen(hEXEFormHandle1 <> 0, hEXEFormHandle1, hEXEFormHandle2);

  { 关闭定时器，结束等待计时 }
  KillTimer(Application.MainForm.Handle, idEvent);
  ClearExeWait(idEvent);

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

  { 查找 EXE 的主窗体是否成功创建；间隔取小一点，缩短“点下去”到“嵌进页签”之间的空白 }
  SetTimer(Application.MainForm.Handle, GetActiveTabSheet.Handle, 50, @FindExeFormCreate);

  { 创建 EXE 进程，并隐藏窗体 }
  ZeroMemory(@si, SizeOf(si));
  si.cb          := SizeOf(TStartupInfo);
  si.dwFlags     := STARTF_USESHOWWINDOW + STARTF_USEPOSITION + STARTF_USESIZE;
  si.wShowWindow := SW_HIDE;
  si.dwX         := 0;
  si.dwY         := 0;
  si.dwXSize     := 800;
  si.dwYSize     := 600;
  if CreateProcess(nil, PChar(strFileName), nil, nil, False, 0, nil, nil, si, pi) then 
  begin
    CloseHandle(pi.hProcess);
    CloseHandle(pi.hThread);
  end
  else
  begin
    KillTimer(Application.MainForm.Handle, GetActiveTabSheet.Handle);
    ClearExeWait(GetActiveTabSheet.Handle);
  end;
 end;

{ 销毁 EXE Form }
procedure FreeEXEForm();
begin
  var RzTab := GetActiveTabSheet;
  if RzTab = nil then Exit;
  if RzTab.DisabledIndex = -1 then Exit;

  { 销毁可能存在的计时器，并清掉等待记录 }
  KillTimer(Application.MainForm.Handle, RzTab.Handle);
  ClearExeWait(RzTab.Handle);

  { 关闭窗体 }
  PostMessage(RzTab.DisabledIndex, WM_SYSCOMMAND, SC_CLOSE, 0);
end;

end.

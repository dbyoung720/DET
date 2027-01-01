unit heidisql_dll_init;
{ HeidiSQL DLL 版启动初始化：对应 heidisql.dpr 中 main begin-end 的启动代码。
  只在真正加载 DLL 创建主窗体时执行；导出函数 db_ShowDllForm_Plugins 本身不做初始化，
  避免宿主只探测导出函数时产生副作用。 }

interface

procedure InitHeidiSQLDllApp;

implementation

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.IOUtils, Vcl.Forms, Vcl.Graphics, Vcl.ComCtrls,
  Vcl.Themes, gnugettext, dbconnection, apphelpers, extra_controls, main;

var
  { 隐藏窗口，仅用于给 DLL 内的 Application.Handle 赋值。
    DLL 模式下 Vcl.Forms 中 TApplication.Create 不会执行 CreateHandle（if not IsLibrary），
    Application.Handle 一直为 0。而 TCustomFrame.CreateParams 在 Parent = nil 时把 Application.Handle
    当作 WndParent，导致读取 Frame 的 DFM（如 frmTableEditor 中的 memoComment.Lines）时子控件
    创建句柄失败：Control 'frmTableEditor' has no parent window。 }
  GDllAppWindow: HWND = 0;

procedure EnsureDllApplicationHandle;
begin
  if Application.Handle <> 0 then Exit;
  GDllAppWindow := CreateWindowEx(0, 'STATIC', '', WS_POPUP, 0, 0, 0, 0, 0, 0, HInstance, nil);
  if GDllAppWindow <> 0 then Application.Handle := GDllAppWindow;
end;

procedure InitHeidiSQLDllApp;
var
  AppLanguage, WantedStyle: String;
begin
  if AppSettings <> nil then Exit;

  EnsureDllApplicationHandle;

  PostponedLogItems := TDBLogItems.Create(True);

  // Use MySQL standard format for date/time variables: YYYY-MM-DD HH:MM:SS
  FormatSettings.DateSeparator := '-';
  FormatSettings.TimeSeparator := ':';
  FormatSettings.ShortDateFormat := 'yyyy/mm/dd';
  FormatSettings.LongTimeFormat := 'hh:nn:ss';

  AppSettings := TAppSettings.Create;

  AppLanguage := AppSettings.ReadString(asAppLanguage);
  SysLanguage := gnugettext.DefaultInstance.GetCurrentLocaleName;
  gnugettext.UseLanguage(AppLanguage);
  gnugettext.TP_GlobalIgnoreClass(TFont);
  gnugettext.TP_GlobalIgnoreClass(TComboBoxEx);

  HintWindowClass := TExtHintWindow;
  Application.UpdateFormatSettings := False;

  WantedStyle := AppSettings.ReadString(asTheme);
  // DLL 中必须关闭 VCL 样式的系统钩子：它会给整个应用的窗口挂钩子，DLL 内会冲突崩溃
  TStyleManager.SystemHooks := [];
  TStyleManager.TrySetStyle(WantedStyle);
  if TStyleManager.ActiveStyle.Name <> WantedStyle then
    AppSettings.WriteString(asTheme, TStyleManager.ActiveStyle.Name);
  // 嵌入宿主时不再由 VCL 样式自绘边框/标题栏与主菜单条
  TStyleManager.FormBorderStyle := fbsSystemStyle;
end;

initialization

finalization
  if GDllAppWindow <> 0 then begin
    Application.Handle := 0;
    DestroyWindow(GDllAppWindow);
    GDllAppWindow := 0;
  end;

end.

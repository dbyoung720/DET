unit heidisql_dll_gdi;
{ DLL 模式下的 GDI+ 启动。
  Winapi.GDIPOBJ 的 initialization 里有 if not IsLibrary then GdiplusStartup(...)，
  DLL 中 IsLibrary=True 导致 GDI+ 从未启动；而 Vcl.Styles 的单元初始化
  （Vcl.Styles.FontAwesome）会直接调用 GDI+ 绘制字形，于是加载即访问违例。
  本单元排在工程 uses 列表首位，保证其 initialization 早于 Vcl.Styles 执行。 }

interface

implementation

uses System.SysUtils, Winapi.GDIPAPI, Winapi.GDIPOBJ;

initialization
  if IsLibrary and (gdiplusToken = 0) then
  begin
    StartupInput.DebugEventCallback := nil;
    StartupInput.SuppressBackgroundThread := False;
    StartupInput.SuppressExternalCodecs := False;
    StartupInput.GdiplusVersion := 1;
    if GdiplusStartup(gdiplusToken, @StartupInput, nil) <> Ok then gdiplusToken := 0;
  end;

finalization
  if IsLibrary and (gdiplusToken <> 0) then begin
    GdiplusShutdown(gdiplusToken);
    gdiplusToken := 0;
  end;
end.

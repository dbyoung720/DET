unit uHeidiSQL;
{ HeidiSQL DLL 嵌入宿主：
  按 DET 的 Delphi 插件约定（db_ShowDllForm_Plugins）从 plugins\heidisql\heidisql.dll 创建 TMainForm，
  嵌入到配置窗体的面板中；连接数据库时先卸载窗体再更新 portable_settings.txt，
  下次激活时重新加载 DLL 并自动连接。 }

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.IniFiles, System.IOUtils, System.Math,
  Vcl.Controls, Vcl.Forms, uCommon;

{ 当前宿主是否支持加载 HeidiSQL（HeidiSQL 12.12 起仅提供 64 位版本） }
function IsHeidiSQLSupported: Boolean;

const
  c_strHeidiSQLDir      = 'heidisql\';
  c_strHeidiSQLDll      = 'heidisql.dll';
  c_strHeidiSQLSettings = 'portable_settings.txt';

{ 更新 HeidiSQL portable_settings.txt 中当前会话的数据库 }
procedure UpdateHeidiSQLDatabase(const ADatabase: string);

type
  { HeidiSQL 嵌入宿主：负责加载 DLL、创建/销毁窗体、显示隐藏、缩放以及同步数据库 }
  THeidiSQLHost = class(TComponent)
  private
    FHostPanel : TWinControl;
    FForm      : TForm;
    FModule    : HMODULE;
    FActive    : Boolean;
    function  DllFileName: string;
    function  EnsureLoaded: Boolean;
    procedure UnloadForm;
    procedure SetHostPanel(AValue: TWinControl);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    { 修改连接数据库：卸载已加载的窗体并更新配置文件，下次激活时重新加载 }
    procedure SetDatabase(const ADatabase: string);
    { 页签被选中时调用 }
    procedure Activate;
    { 页签切走时隐藏 }
    procedure Deactivate;
    { 宿主容器大小变化时调整嵌入窗体 }
    procedure Fit;
    { 关闭 HeidiSQL }
    procedure Close;
    property HostPanel: TWinControl read FHostPanel write SetHostPanel;
  end;

implementation

const
  c_strSettingDelimiter = '<|||>';

{ 把一行拆成 键 / 值；格式：键<|||>类型<|||>值 }
function SplitSettingLine(const ALine: string; out AKey, AValue: string): Boolean;
var
  LParts: TArray<string>;
begin
  Result := False;
  LParts := ALine.Split([c_strSettingDelimiter]);
  if Length(LParts) < 3 then Exit;
  AKey   := LParts[0];
  AValue := LParts[2];
  Result := True;
end;

{ 更新 HeidiSQL portable_settings.txt 中当前会话的数据库 }
procedure UpdateHeidiSQLDatabase(const ADatabase: string);
var
  LFileName       : string;
  LBytes          : TBytes;
  LText           : string;
  LStart          : Integer;
  LLines          : TStringList;
  LActiveSession  : string;
  LSessionsValue  : string;
  LSession        : string;
  LKey, LValue    : string;
  LKeyPrefix      : string;
  LDatabaseFound  : Boolean;
  LLastUsedFound  : Boolean;
  LContent        : string;

  function SessionExists(const ASession: string): Boolean;
  var
    LPrefix: string;
    LKey2, LValue2: string;
  begin
    Result := False;
    if ASession = '' then Exit;
    LPrefix := 'Servers\' + ASession + '\';
    for var I := 0 to LLines.Count - 1 do
    begin
      if not SplitSettingLine(LLines[I], LKey2, LValue2) then Continue;
      if LKey2.StartsWith(LPrefix, True) then Exit(True);
    end;
  end;

  function FirstSession: string;
  var
    LKey2, LValue2, LRest: string;
    LPos: Integer;
  begin
    Result := '';
    for var I := 0 to LLines.Count - 1 do
    begin
      if not SplitSettingLine(LLines[I], LKey2, LValue2) then Continue;
      if not LKey2.StartsWith('Servers\', True) then Continue;
      LRest := LKey2.Substring(Length('Servers\'));
      LPos  := LRest.LastIndexOf('\');
      if LPos > 0 then Exit(LRest.Substring(0, LPos));
    end;
  end;

begin
  LDatabaseFound := False;
  LLastUsedFound := False;
  if ADatabase.Trim.IsEmpty then Exit;

  LFileName := ExtractFilePath(ParamStr(0)) + c_strPlugins + c_strHeidiSQLDir + c_strHeidiSQLSettings;
  if not FileExists(LFileName) then Exit;

  LBytes := TFile.ReadAllBytes(LFileName);
  LStart := IfThen((Length(LBytes) >= 3) and (LBytes[0] = $EF) and (LBytes[1] = $BB) and (LBytes[2] = $BF), 3, 0);
  LText  := TEncoding.UTF8.GetString(LBytes, LStart, Length(LBytes) - LStart);

  LLines := TStringList.Create;
  try
    LLines.Text := LText;
    while (LLines.Count > 0) and (LLines[LLines.Count - 1] = '') do LLines.Delete(LLines.Count - 1);

    { 找当前激活的会话：优先 LastActiveSession，其次 LastSessions 中存在的第一个，最后取任意已有会话 }
    for var I := 0 to LLines.Count - 1 do
    begin
      if not SplitSettingLine(LLines[I], LKey, LValue) then Continue;
      if SameText(LKey, 'LastActiveSession') then LActiveSession := LValue
      else if SameText(LKey, 'LastSessions') then LSessionsValue := LValue;
    end;

    LSession := '';
    if SessionExists(LActiveSession) then LSession := LActiveSession else
    begin
      for var LItem in LSessionsValue.Split(['|']) do
      begin
        if SessionExists(LItem) then
        begin
          LSession := LItem;
          Break;
        end;
      end;
      if LSession = '' then LSession := FirstSession;
    end;
    if LSession = '' then Exit;

    { 更新该会话的数据库与上次使用的数据库；数据库为空时也可正常连接 }
    LKeyPrefix := 'Servers\' + LSession + '\';
    for var I := 0 to LLines.Count - 1 do
    begin
      if not SplitSettingLine(LLines[I], LKey, LValue) then Continue;
      if SameText(LKey, LKeyPrefix + 'Databases') then
      begin
        LLines[I]      := LKey + c_strSettingDelimiter + '1' + c_strSettingDelimiter + ADatabase;
        LDatabaseFound := True;
      end
      else if SameText(LKey, LKeyPrefix + 'lastUsedDB') then
      begin
        LLines[I]      := LKey + c_strSettingDelimiter + '1' + c_strSettingDelimiter + ADatabase;
        LLastUsedFound := True;
      end;
    end;

    if not LDatabaseFound then LLines.Add(LKeyPrefix + 'Databases' + c_strSettingDelimiter + '1' + c_strSettingDelimiter + ADatabase);
    if not LLastUsedFound then LLines.Add(LKeyPrefix + 'lastUsedDB' + c_strSettingDelimiter + '1' + c_strSettingDelimiter + ADatabase);

    LContent := '';
    for var I := 0 to LLines.Count - 1 do LContent := LContent + LLines[I] + #13#10;
    TFile.WriteAllBytes(LFileName, TEncoding.UTF8.GetBytes(LContent));
  finally
    LLines.Free;
  end;
end;

{ 加载 DLL 前把 HeidiSQL 主题固定为 Windows10 Dark 深色皮肤：
  已配合 HeidiSQL 源码中的 TStyleManager.FormBorderStyle := fbsSystemStyle，
  VCL 样式钩子不再自绘边框/标题栏与主菜单条，因此使用深色皮肤时也能正常嵌入 }
procedure EnsureHeidiSQLPortableTheme;
var
  LFileName: string;
  LBytes   : TBytes;
  LText    : string;
  LLines   : TStringList;
  LStart   : Integer;
  LFound   : Boolean;
  LKey, LValue: string;
begin
  LFileName := ExtractFilePath(ParamStr(0)) + c_strPlugins + c_strHeidiSQLDir + c_strHeidiSQLSettings;
  if not FileExists(LFileName) then Exit;

  LBytes := TFile.ReadAllBytes(LFileName);
  LStart := IfThen((Length(LBytes) >= 3) and (LBytes[0] = $EF) and (LBytes[1] = $BB) and (LBytes[2] = $BF), 3, 0);
  LText  := TEncoding.UTF8.GetString(LBytes, LStart, Length(LBytes) - LStart);

  LLines := TStringList.Create;
  try
    LLines.Text := LText;
    LFound := False;
    for var I := 0 to LLines.Count - 1 do
    begin
      if not SplitSettingLine(LLines[I], LKey, LValue) then Continue;
      if SameText(LKey, 'Theme') then
      begin
        if not SameText(LValue, 'Windows10 Dark') then LLines[I] := 'Theme' + c_strSettingDelimiter + '1' + c_strSettingDelimiter + 'Windows10 Dark';
        LFound := True;
        Break;
      end;
    end;
    if not LFound then LLines.Add('Theme' + c_strSettingDelimiter + '1' + c_strSettingDelimiter + 'Windows10 Dark');

    LText := '';
    for var I := 0 to LLines.Count - 1 do LText := LText + LLines[I] + #13#10;
    if LText <> TEncoding.UTF8.GetString(LBytes, LStart, Length(LBytes) - LStart) then
      TFile.WriteAllBytes(LFileName, TEncoding.UTF8.GetBytes(LText));
  finally
    LLines.Free;
  end;
end;


{ config.ini 中是否存在数据库连接配置（[DB] 节且 LINK 非空） }
function HasDatabaseConfig: Boolean;
var
  LIni     : TIniFile;
  LFileName: string;
begin
  Result    := False;
  LFileName := ExtractFilePath(ParamStr(0)) + 'config.ini';
  if not FileExists(LFileName) then Exit;
  LIni := TIniFile.Create(LFileName);
  try
    Result := LIni.SectionExists('DB') and (not LIni.ReadString('DB', 'LINK', '').Trim.IsEmpty);
  finally
    LIni.Free;
  end;
end;

{ 当前宿主是否支持加载 HeidiSQL（HeidiSQL 12.12 起仅提供 64 位版本） }
function IsHeidiSQLSupported: Boolean;
begin
  Result := SizeOf(Pointer) = 8;
end;

{ THeidiSQLHost }

constructor THeidiSQLHost.Create(AOwner: TComponent);
begin
  inherited;
end;

destructor THeidiSQLHost.Destroy;
begin
  UnloadForm;
  inherited;
end;

procedure THeidiSQLHost.SetHostPanel(AValue: TWinControl);
begin
  FHostPanel := AValue;
end;

function THeidiSQLHost.DllFileName: string;
begin
  Result := ExtractFilePath(ParamStr(0)) + c_strPlugins + c_strHeidiSQLDir + c_strHeidiSQLDll;
end;

{ 加载 DLL 并按 uDllDelphi 的方式创建窗体、嵌入宿主面板 }
function THeidiSQLHost.EnsureLoaded: Boolean;
var
  LDllProc  : Tdb_ShowDllForm_Plugins_Delphi;
  LLang     : TLangStyle;
  LFrmClass : TFormClass;
  LForm     : TForm;
  LModuleName: PAnsiChar;
begin
  Result := FForm <> nil;
  if Result or (FHostPanel = nil) then Exit;

  var LFileName := DllFileName;
  if not FileExists(LFileName) then
  begin
    MyMSG(Application.Handle, '未找到 HeidiSQL 模块：' + LFileName);
    Exit;
  end;

  EnsureHeidiSQLPortableTheme;

  FModule := LoadLibrary(PChar(LFileName));
  if FModule = 0 then
  begin
    MyMSG(Application.Handle, '加载 HeidiSQL 模块失败：' + SysErrorMessage(GetLastError));
    Exit;
  end;

  try
    @LDllProc := GetProcAddress(FModule, c_strDllExportFuncName);
    if not Assigned(LDllProc) then raise Exception.Create('找不到导出函数 ' + c_strDllExportFuncName);

    LFrmClass   := nil;
    LModuleName := nil;
    LDllProc(LLang, LFrmClass, LModuleName);
    if (LLang <> lsDelphi) or (LFrmClass = nil) then raise Exception.Create('HeidiSQL 模块导出信息无效');

    LForm := LFrmClass.Create(nil);
    FForm := LForm;
    try
      LForm.Position       := poDesigned;
      LForm.DoubleBuffered := True;
      LForm.Anchors        := [akLeft, akTop, akRight, akBottom];
      LForm.BorderStyle    := bsNone;
      LForm.BorderIcons    := [];

      var LHwnd := LForm.Handle;
      { 子类化拦截 Alt+F4，避免嵌入窗体自行关闭 }
      var LOldProc := TFNWndProc(SetWindowLongPtr(LHwnd, GWL_WNDPROC, NativeInt(@PluginFormWndProc)));
      SetWindowLongPtr(LHwnd, GWLP_USERDATA, NativeInt(LOldProc));

      Winapi.Windows.SetParent(LHwnd, FHostPanel.Handle);
      if (FHostPanel.ClientWidth > 0) and (FHostPanel.ClientHeight > 0) then
        SetWindowPos(LHwnd, 0, 0, 0, FHostPanel.ClientWidth, FHostPanel.ClientHeight, SWP_NOZORDER or SWP_NOACTIVATE);
      LForm.Show;
      Result := True;
    except
      FForm := nil;
      try LForm.Free; except end;
      raise;
    end;
  except
    on E: Exception do
    begin
      UnloadForm;
      MyMSG(Application.Handle, '初始化 HeidiSQL 模块失败：' + E.Message);
      Result := False;
    end;
  end;
end;

{ 卸载窗体并释放 DLL；窗体销毁时会回写 portable_settings.txt }
procedure THeidiSQLHost.UnloadForm;
var
  LForm: TForm;
begin
  FActive := False;
  LForm  := FForm;
  FForm  := nil;
  if LForm <> nil then
  begin
    try
      if LForm.HandleAllocated then ShowWindow(LForm.Handle, SW_HIDE);
      LForm.Free;
    except
      { 宿主退出等场景下忽略释放异常 }
    end;
  end;
  if FModule <> 0 then
  begin
    FreeLibrary(FModule);
    FModule := 0;
  end;
end;

procedure THeidiSQLHost.SetDatabase(const ADatabase: string);
begin
  if ADatabase.Trim.IsEmpty then Exit;
  { 已加载的窗体退出时会回写配置，先卸载再改配置文件；下次激活时重新加载并自动连接 }
  if (FForm <> nil) or (FModule <> 0) then UnloadForm;
  UpdateHeidiSQLDatabase(ADatabase);
end;

procedure THeidiSQLHost.Activate;
begin
  if FHostPanel = nil then Exit;
  { HeidiSQL 12.12 起只提供 64 位版本，32 位宿主不加载（由配置窗体在页签内显示提示） }
  if not IsHeidiSQLSupported then Exit;
  FActive := True;
  { 没有数据库连接配置时不加载 HeidiSQL 界面窗体 }
  if not HasDatabaseConfig then Exit;
  if (FForm = nil) and (not EnsureLoaded) then Exit;
  if not FForm.HandleAllocated then Exit;
  Fit;
  ShowWindow(FForm.Handle, SW_SHOW);
end;

procedure THeidiSQLHost.Deactivate;
begin
  FActive := False;
  if (FForm <> nil) and FForm.HandleAllocated then ShowWindow(FForm.Handle, SW_HIDE);
end;

procedure THeidiSQLHost.Fit;
begin
  if (FHostPanel = nil) or (FForm = nil) then Exit;
  if (FHostPanel.ClientWidth <= 0) or (FHostPanel.ClientHeight <= 0) then Exit;
  if not FForm.HandleAllocated then Exit;
  SetWindowPos(FForm.Handle, 0, 0, 0, FHostPanel.ClientWidth, FHostPanel.ClientHeight, SWP_NOZORDER or SWP_NOACTIVATE);
end;

procedure THeidiSQLHost.Close;
begin
  UnloadForm;
end;

end.

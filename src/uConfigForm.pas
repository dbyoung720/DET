unit uConfigForm;
{ 参数配置窗体，动态嵌入 pnlConfig }

interface

uses
  Winapi.Windows, Winapi.Messages, System.IniFiles, System.SysUtils, System.Variants, System.Classes, System.Math, System.StrUtils, System.Types, System.ImageList,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.BaseImageCollection, Vcl.ImageCollection,
  Vcl.VirtualImageList, Vcl.ImgList, Vcl.StdCtrls, Vcl.Menus, Vcl.Imaging.pngimage, Vcl.ComCtrls, Vcl.Buttons, Vcl.WinXCtrls,
  RzTabs, RzEdit, RzBtnEdt,
  Data.DB, DBAccess, UniDacVcl, Uni, PostgreSQLUniProvider, InterBaseUniProvider, DB2UniProvider, ODBCUniProvider, OracleUniProvider, MySQLUniProvider, UniProvider, SQLServerUniProvider,
  uCommon, uLang, uAddModuleExe, uHeidiSQL;

type
  { 查询事件：返回 True 表示允许继续操作 }
  TConfigQueryEvent = function(Sender: TObject): Boolean of object;
  { 模块顺序保存事件：参数为排序后的模块树 }
  TConfigSortTreeEvent = procedure(Sender: TObject; ASortTree: TTreeView) of object;

  TfrmConfig = class(TForm)
    rzpgcntrlConfig: TRzPageControl;
    rztbshtEXEPath: TRzTabSheet;
    lblVlcPath: TLabel;
    imgVLCOK: TImage;
    lblChromePath: TLabel;
    imgChromeOK: TImage;
    lblChromePath1: TLabel;
    lblJavaPath: TLabel;
    btnVlcPath: TRzButtonEdit;
    btnChromePath: TRzButtonEdit;
    btnChromePath1: TRzButtonEdit;
    btnJavaPath: TRzButtonEdit;
    edtTemp: TEdit;
    rztbshtDatabase: TRzTabSheet;
    rzpgcntrlDataBaseConfig: TRzPageControl;
    rztbshtDataBaseLink: TRzTabSheet;
    grpLogin: TGroupBox;
    lblLoginTable: TLabel;
    lblLoginNameField: TLabel;
    lblLoginPassField: TLabel;
    btnLoginCheckSave: TSpeedButton;
    lblLoginDLL: TLabel;
    lblLoginDLLFunc: TLabel;
    cbbLoginTable: TComboBox;
    cbbLoginNameField: TComboBox;
    cbbLoginPassField: TComboBox;
    btnLoginDLL: TRzButtonEdit;
    cbbLoginDLLFunc: TComboBox;
    btnDBConnect: TButton;
    btnDBDisconnect: TButton;
    btnDelConnect: TButton;
    rztbshtDataBaseManager: TRzTabSheet;
    pnlHeidiSQL: TPanel;
    lblHeidiSQLHint: TLabel;
    rztbshtModuleConfig: TRzTabSheet;
    rzpgcntrlModuleSortAndExeManager: TRzPageControl;
    rztbshtModuleSort: TRzTabSheet;
    pnlModuleMove: TPanel;
    btnDown: TSpeedButton;
    btnUP: TSpeedButton;
    btnModuleMoveSave: TSpeedButton;
    tvModuleSort: TTreeView;
    rztbshtModuleEXE: TRzTabSheet;
    lvModuleEXE: TListView;
    pnlModuleEXE: TPanel;
    btnAddModuleEXE: TSpeedButton;
    btnDelModuleEXE: TSpeedButton;
    btnModModuleEXE: TSpeedButton;
    rztbshtSystem: TRzTabSheet;
    lblWelcome: TLabel;
    lblOnlyOneInstance: TLabel;
    lblLanguage: TLabel;
    cbbLanguage: TComboBox;
    edtAppTile: TEdit;
    tglswtchOnlyOneRunInstance: TToggleSwitch;
    imgclctnButton: TImageCollection;
    vrtlmglstButton: TVirtualImageList;
    UniConnection: TUniConnection;
    UniConnectDialog: TUniConnectDialog;
    SQLServerUniProvider1: TSQLServerUniProvider;
    MySQLUniProvider1: TMySQLUniProvider;
    OracleUniProvider1: TOracleUniProvider;
    ODBCUniProvider1: TODBCUniProvider;
    DB2UniProvider1: TDB2UniProvider;
    InterBaseUniProvider1: TInterBaseUniProvider;
    PostgreSQLUniProvider1: TPostgreSQLUniProvider;
    dlgOpenLoginCheck: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormAfterMonitorDpiChanged(Sender: TObject; OldDPI, NewDPI: Integer);
    procedure cbbLanguageChange(Sender: TObject);
    procedure btnDBConnectClick(Sender: TObject);
    procedure UniConnectionAfterConnect(Sender: TObject);
    procedure UniConnectionAfterDisconnect(Sender: TObject);
    procedure rzpgcntrlDataBaseConfigPageChange(Sender: TObject);
    procedure pnlHeidiSQLResize(Sender: TObject);
    { 按当前页签与连接状态同步 HeidiSQL 的显示 }
    procedure UpdateHeidiSQLActive;
    procedure btnDBDisconnectClick(Sender: TObject);
    procedure btnDelConnectClick(Sender: TObject);
    procedure cbbLoginTableChange(Sender: TObject);
    procedure rzpgcntrlConfigPageChange(Sender: TObject);
    procedure tvModuleSortChange(Sender: TObject; Node: TTreeNode);
    procedure btnUPClick(Sender: TObject);
    procedure btnDownClick(Sender: TObject);
    procedure btnModuleMoveSaveClick(Sender: TObject);
    procedure btnLoginCheckSaveClick(Sender: TObject);
    procedure btnLoginDLLButtonClick(Sender: TObject);
    procedure rzpgcntrlModuleSortAndExeManagerChange(Sender: TObject);
    procedure lvModuleEXEClick(Sender: TObject);
    procedure btnAddModuleEXEClick(Sender: TObject);
    procedure btnModModuleEXEClick(Sender: TObject);
    procedure btnDelModuleEXEClick(Sender: TObject);
    procedure lvModuleEXEDblClick(Sender: TObject);
  private
    { HeidiSQL 嵌入宿主 }
    FHeidiSQL: THeidiSQLHost;
    { 语言下拉框是否正在初始化 }
    FUpdatingLanguage: Boolean;
    { 语言下拉框各项对应的语言代码 }
    FLangCodes: TArray<string>;
    { 主窗体的模块树，进入模块配置页时复制到 tvModuleSort }
    FSourceModuleTree: TTreeView;
    { 是否可以进入模块配置页 }
    FOnCheckModulesIdle: TConfigQueryEvent;
    { 进入模块配置页时通知主窗体折叠左侧模块列表 }
    FOnCollapseModulePanel: TNotifyEvent;
    { 模块顺序保存后通知主窗体同步模块列表 }
    FOnModuleOrderSaved: TConfigSortTreeEvent;
    { 请求关闭配置页签 }
    FOnCloseConfig: TNotifyEvent;
    { 语言已切换，通知主窗体重新应用语言 }
    FOnLanguageChanged: TNotifyEvent;
    { 初始化语言下拉框 }
    procedure InitLanguageCombo;
    { RzTabs 的页签尺寸不随 DPI 缩放，按当前 DPI 重新换算 }
    procedure ApplyTabControlSize(APageControl: TRzPageControl; const ADesignWidth, ADesignHeight: Integer);
    { 调整模块位置时，上移、下移按钮的可用状态 }
    procedure UpdateModuleMoveButtonState;
    { 添加修改 EXE}
    procedure AddModuleExe(const iIndex : Integer);
  public
    { 创建并嵌入到指定容器中的配置窗体 }
    class function CreateEmbedded(AOwner: TComponent; AParent: TWinControl): TfrmConfig;
    { 配置页面初始化 }
    procedure Init;
    { 应用当前语言到界面（支持运行时动态切换） }
    procedure ApplyLanguage;
    { 重算配置页里三个 RzPageControl 的页签尺寸 }
    procedure ApplyTabSizes;
    { 数据库连接 }
    procedure LinkDataBase;
    { 主窗体的模块树 }
    property SourceModuleTree: TTreeView read FSourceModuleTree write FSourceModuleTree;
    { 是否可以进入模块配置页（没有正在运行的模块） }
    property OnCheckModulesIdle: TConfigQueryEvent read FOnCheckModulesIdle write FOnCheckModulesIdle;
    { 进入模块配置页（折叠左侧模块列表） }
    property OnCollapseModulePanel: TNotifyEvent read FOnCollapseModulePanel write FOnCollapseModulePanel;
    { 模块顺序已保存，主窗体同步 tvModule 与弹出菜单 }
    property OnModuleOrderSaved: TConfigSortTreeEvent read FOnModuleOrderSaved write FOnModuleOrderSaved;
    { 请求关闭配置页签 }
    property OnCloseConfig: TNotifyEvent read FOnCloseConfig write FOnCloseConfig;
    { 界面语言已切换，主窗体重新应用语言 }
    property OnLanguageChanged: TNotifyEvent read FOnLanguageChanged write FOnLanguageChanged;
  end;

implementation

{$R *.dfm}

{ 创建并嵌入到指定容器中的配置窗体 }
class function TfrmConfig.CreateEmbedded(AOwner: TComponent; AParent: TWinControl): TfrmConfig;
begin
  Result             := TfrmConfig.Create(AOwner);
  Result.BorderStyle := bsNone;
  Result.Parent      := AParent;
  Result.Align       := alClient;
end;

procedure TfrmConfig.FormCreate(Sender: TObject);
begin
  OnAfterMonitorDpiChanged := FormAfterMonitorDpiChanged;

  { HeidiSQL 嵌入宿主 }
  FHeidiSQL           := THeidiSQLHost.Create(Self);
  FHeidiSQL.HostPanel := pnlHeidiSQL;

  { 32 位不支持 HeidiSQL，在页签内显示提示文字 }
  lblHeidiSQLHint.Visible := not IsHeidiSQLSupported;
  if lblHeidiSQLHint.Visible then lblHeidiSQLHint.Caption := LangGet('Common.HeidiSQLOnly64', 'HeidiSQL 仅支持 64 位版本，当前为 32 位程序，无法使用该功能。');
end;

{ 配置页面初始化 }
procedure TfrmConfig.Init;
begin
  rzpgcntrlConfig.ActivePageIndex                  := 3;
  rzpgcntrlModuleSortAndExeManager.ActivePageIndex := 0;
  edtAppTile.Text                                  := GetTitleText;
  rzpgcntrlDataBaseConfig.ActivePage               := rztbshtDataBaseLink;
  InitLanguageCombo;
  LinkDataBase;
end;

{ 屏幕 DPI 变化之后：VCL 已按比例缩放了控件，这里把页签尺寸再换算一次 }
procedure TfrmConfig.FormAfterMonitorDpiChanged(Sender: TObject; OldDPI, NewDPI: Integer);
begin
  ApplyTabSizes;
end;

{ 应用当前语言到界面（支持运行时动态切换） }
procedure TfrmConfig.ApplyLanguage;
begin
  { 控件翻译键沿用原 frmMain 节，保持已有语言文件兼容 }
  TranslateFormSection(Self, 'frmMain');
  tglswtchOnlyOneRunInstance.StateCaptions.CaptionOn  := LangGet('frmMain.tglswtchOnlyOneRunInstance.On');
  tglswtchOnlyOneRunInstance.StateCaptions.CaptionOff := LangGet('frmMain.tglswtchOnlyOneRunInstance.Off');
  if lvModuleEXE.Columns.Count >= 4 then
  begin
    lvModuleEXE.Columns[0].Caption := LangGet('frmMain.lvModuleEXE.Col0');
    lvModuleEXE.Columns[1].Caption := LangGet('frmMain.lvModuleEXE.Col1');
    lvModuleEXE.Columns[2].Caption := LangGet('frmMain.lvModuleEXE.Col2');
    lvModuleEXE.Columns[3].Caption := LangGet('frmMain.lvModuleEXE.Col3');
  end;
  edtAppTile.Text := GetTitleText;
  if lblHeidiSQLHint.Visible then lblHeidiSQLHint.Caption := LangGet('Common.HeidiSQLOnly64', 'HeidiSQL 仅支持 64 位版本，当前为 32 位程序，无法使用该功能。');

  rzpgcntrlConfig.Invalidate;
  rzpgcntrlDataBaseConfig.Invalidate;
  rzpgcntrlModuleSortAndExeManager.Invalidate;
end;

{ 初始化语言下拉框 }
procedure TfrmConfig.InitLanguageCombo;
begin
  FUpdatingLanguage := True;
  try
    cbbLanguage.Items.Clear;
    var LLangs := GetLanguageList;
    SetLength(FLangCodes, Length(LLangs));
    for var I := 0 to High(LLangs) do
    begin
      FLangCodes[I] := LLangs[I].Code;
      cbbLanguage.Items.Add(LLangs[I].Name);
      if SameText(LLangs[I].Code, CurrentLanguage) then cbbLanguage.ItemIndex := I;
    end;
  finally
    FUpdatingLanguage := False;
  end;
end;

procedure TfrmConfig.cbbLanguageChange(Sender: TObject);
begin
  if FUpdatingLanguage then Exit;
  if (cbbLanguage.ItemIndex < 0) or (cbbLanguage.ItemIndex >= Length(FLangCodes)) then Exit;
  var LCode := FLangCodes[cbbLanguage.ItemIndex];
  if SameText(LCode, CurrentLanguage) then Exit;
  if not LoadLanguage(LCode) then Exit;
  SaveLanguage(LCode);
  if Assigned(FOnLanguageChanged) then FOnLanguageChanged(Self) else ApplyLanguage;
end;

{ RzTabs 的 TabWidth / TabHeight 是固定像素，组件本身不参与 DPI 缩放，
  这里按当前 DPI 重新换算；否则 150% 下字体放大了页签却没变宽，字符会被裁掉 }
procedure TfrmConfig.ApplyTabControlSize(APageControl: TRzPageControl;
  const ADesignWidth, ADesignHeight: Integer);
var
  LWidth, LHeight: Integer;
begin
  if APageControl = nil then Exit;

  LWidth  := ScaleValue(ADesignWidth);
  LHeight := ScaleValue(ADesignHeight);

  { 赋值会触发 Rebuild，值没变就不要动 }
  if APageControl.TabWidth <> LWidth then
    APageControl.TabWidth := LWidth;
  if APageControl.TabHeight <> LHeight then
    APageControl.TabHeight := LHeight;
end;

{ 配置页里三个 RzPageControl 的页签，都是 96 DPI 下按 200 像素宽设计的 }
procedure TfrmConfig.ApplyTabSizes;
begin
  ApplyTabControlSize(rzpgcntrlConfig, c_intTabWidth, c_intTabHeightConfig);
  ApplyTabControlSize(rzpgcntrlDataBaseConfig, c_intTabWidth, c_intTabHeightDataBase);
  ApplyTabControlSize(rzpgcntrlModuleSortAndExeManager, c_intTabWidth, c_intTabHeightModuleSort);
end;

procedure TfrmConfig.btnDBConnectClick(Sender: TObject);
var
  strEnc: string;
begin
  with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
  begin
    strEnc := ReadString('DB', 'LINK', '');
    Free;
  end;

  UniConnection.LoginPrompt := Trim(strEnc) = '';
  try
    UniConnection.Connect;
  except
    on E: Exception do
    begin
      MyMSG(Handle, E.Message);
    end;
  end;
end;

procedure TfrmConfig.btnDBDisconnectClick(Sender: TObject);
begin
  UniConnection.Disconnect;
end;

procedure TfrmConfig.btnDelConnectClick(Sender: TObject);
begin
  UniConnection.Disconnect;
  btnDelConnect.Enabled := False;
  with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
  begin
    DeleteKey('DB', 'LINK');
    Free;
  end;
end;

procedure TfrmConfig.btnLoginCheckSaveClick(Sender: TObject);
begin
  with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
  begin
    WriteString('DB', 'LoginTable', cbbLoginTable.Text);
    WriteString('DB', 'LoginNameField', cbbLoginNameField.Text);
    WriteString('DB', 'LoginPassField', cbbLoginPassField.Text);
    WriteString('DB', 'LoginCheckDll', btnLoginDLL.Text);
    WriteString('DB', 'LoginCheckFunc', cbbLoginDLLFunc.Text);
    Free;
  end;
end;

procedure TfrmConfig.btnLoginDLLButtonClick(Sender: TObject);
begin
  dlgOpenLoginCheck.InitialDir := ExtractFilePath(ParamStr(0)) + c_strPlugins;
  if not dlgOpenLoginCheck.Execute then Exit;

  var ls := TStringList.Create;
  try
    btnLoginDLL.Text := dlgOpenLoginCheck.FileName;
    CheckDllExportFunc(btnLoginDLL.Text, ls);
    cbbLoginDLLFunc.Clear;
    cbbLoginDLLFunc.Items.AddStrings(ls);
    cbbLoginDLLFunc.ItemIndex := IfThen(ls.Count > 0, 0, -1);
    btnLoginCheckSave.Enabled := Boolean(IfThen(ls.Count > 0, 1, 0));
  finally
    ls.Free;
  end;
end;

procedure TfrmConfig.UniConnectionAfterConnect(Sender: TObject);
var
  strConnected: String;
  strEnc      : string;
  ls          : TStringList;
begin
  btnDBConnect.Enabled    := False;
  btnDBDisconnect.Enabled := True;
  btnDelConnect.Enabled   := True;
  rztbshtDataBaseManager.Enabled    := True;
  rztbshtDataBaseManager.TabEnabled := True;

  strConnected            := Format('%s;%s;%s;%s;%d;%s', [UniConnection.ProviderName, UniConnection.Username, UniConnection.Password, UniConnection.Server, UniConnection.Port, UniConnection.Database]);
  strEnc                  := EncryptString(strConnected, c_strAESKey);
  with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
  begin
    WriteString('DB', 'LINK', strEnc);
    Free;
  end;

  with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
  begin
    ls := TStringList.Create;
    try
      UniConnection.GetTableNames(cbbLoginTable.Items);
      cbbLoginTable.ItemIndex := cbbLoginTable.Items.IndexOf(ReadString('DB', 'LoginTable', ''));
      if cbbLoginTable.ItemIndex <> -1 then
      begin
        UniConnection.GetFieldNames(cbbLoginTable.Text, cbbLoginNameField.Items);
        UniConnection.GetFieldNames(cbbLoginTable.Text, cbbLoginPassField.Items);
        cbbLoginNameField.ItemIndex := cbbLoginNameField.Items.IndexOf(ReadString('DB', 'LoginNameField', ''));
        cbbLoginPassField.ItemIndex := cbbLoginPassField.Items.IndexOf(ReadString('DB', 'LoginPassField', ''));
      end;
      btnLoginDLL.Text := ReadString('DB', 'LoginCheckDll', '');

      CheckDllExportFunc(btnLoginDLL.Text, ls);
      cbbLoginDLLFunc.Clear;
      cbbLoginDLLFunc.Items.AddStrings(ls);
      cbbLoginDLLFunc.ItemIndex := cbbLoginDLLFunc.Items.IndexOf(ReadString('DB', 'LoginCheckFunc', ''));
      btnLoginCheckSave.Enabled := Boolean(IfThen(ls.Count > 0, 1, 0));
    finally
      ls.Free;
    end;
    Free;
  end;

  { 数据库连接成功，同步 HeidiSQL 当前会话使用的数据库；再按当前页签决定是否加载 DLL }
  if FHeidiSQL <> nil then FHeidiSQL.SetDatabase(UniConnection.Database);
  UpdateHeidiSQLActive;
end;

procedure TfrmConfig.UniConnectionAfterDisconnect(Sender: TObject);
begin
  if rzpgcntrlDataBaseConfig.ActivePage = rztbshtDataBaseManager then rzpgcntrlDataBaseConfig.ActivePage := rztbshtDataBaseLink;
  if FHeidiSQL <> nil then FHeidiSQL.Close;
  btnDBConnect.Enabled              := True;
  btnDBDisconnect.Enabled           := False;
  btnDelConnect.Enabled             := True;
  rztbshtDataBaseManager.Enabled    := False;
  rztbshtDataBaseManager.TabEnabled := False;
  cbbLoginTable.Items.Clear;
  cbbLoginNameField.Items.Clear;
  cbbLoginPassField.Items.Clear;
  btnLoginDLL.Text :='';
  cbbLoginDLLFunc.Items.Clear;
end;

{ 数据库连接 }
procedure TfrmConfig.LinkDataBase;
var
  strConnected : String;
  strEnc       : string;
begin
  with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
  begin
    strEnc := ReadString('DB', 'LINK', '');
    Free;
  end;

  if Trim(strEnc) = '' then Exit;

  strConnected := DecryptString(strEnc, c_strAESKey);
  if Trim(strConnected) = '' then Exit;
  var arrInfo := strConnected.Split([';']);
  if Length(arrInfo) < 6 then Exit;

  UniConnection.ProviderName := arrInfo[0];
  UniConnection.Username     := arrInfo[1];
  UniConnection.Password     := arrInfo[2];
  UniConnection.Server       := arrInfo[3];
  UniConnection.Port         := StrToIntDef(arrInfo[4], 0);
  UniConnection.Database     := arrInfo[5];
  UniConnection.LoginPrompt  := False;
  try
    UniConnection.Connect;
  except
    on E: Exception do
    begin
      MyMSG(Handle, E.Message);
    end;
  end;
end;

procedure TfrmConfig.cbbLoginTableChange(Sender: TObject);
begin
  UniConnection.GetFieldNames(cbbLoginTable.Text, cbbLoginNameField.Items);
  UniConnection.GetFieldNames(cbbLoginTable.Text, cbbLoginPassField.Items);
end;

{ 调整模块位置时，上移、下移按钮的可用状态 }
procedure TfrmConfig.UpdateModuleMoveButtonState;
begin
  btnUP.Enabled   := (tvModuleSort.Selected <> nil) and (tvModuleSort.Selected.GetPrevSibling <> nil);
  btnDown.Enabled := (tvModuleSort.Selected <> nil) and (tvModuleSort.Selected.GetNextSibling <> nil);
end;

procedure TfrmConfig.rzpgcntrlConfigPageChange(Sender: TObject);
begin
  UpdateHeidiSQLActive;

  if (rzpgcntrlConfig.ActivePage = rztbshtModuleConfig) then
  begin
    if Assigned(FOnCheckModulesIdle) and (not FOnCheckModulesIdle(Self)) then
    begin
      MyMSG(Handle, LangGet('Common.CloseModulesFirst', '修改模块信息，请先关闭所有正在运行的模块'));
      Exit;
    end;

    if Assigned(FOnCollapseModulePanel) then FOnCollapseModulePanel(Self);
    if FSourceModuleTree <> nil then CopyTreeView(FSourceModuleTree, tvModuleSort);

    Winapi.Windows.SetFocus(tvModuleSort.Handle);
    if tvModuleSort.Items.Count > 0 then
      tvModuleSort.Selected := tvModuleSort.Items[0];
    UpdateModuleMoveButtonState;
  end;
end;

procedure TfrmConfig.rzpgcntrlDataBaseConfigPageChange(Sender: TObject);
begin
  UpdateHeidiSQLActive;
end;

{ 按当前页签与连接状态同步 HeidiSQL 的显示 }
procedure TfrmConfig.UpdateHeidiSQLActive;
begin
  if FHeidiSQL = nil then Exit;
  if (rzpgcntrlConfig.ActivePage = rztbshtDatabase) and (rzpgcntrlDataBaseConfig.ActivePage = rztbshtDataBaseManager) and rztbshtDataBaseManager.Enabled then FHeidiSQL.Activate else FHeidiSQL.Deactivate;
end;

procedure TfrmConfig.pnlHeidiSQLResize(Sender: TObject);
begin
  if FHeidiSQL <> nil then FHeidiSQL.Fit;
end;

procedure TfrmConfig.tvModuleSortChange(Sender: TObject; Node: TTreeNode);
begin
  UpdateModuleMoveButtonState;
end;

procedure TfrmConfig.btnUPClick(Sender: TObject);
var
  Node, PrevNode: TTreeNode;
begin
  if not btnUP.Enabled then Exit;

  btnModuleMoveSave.Enabled := True;
  Node                      := tvModuleSort.Selected;
  PrevNode                  := Node.GetPrevSibling;

  if PrevNode <> nil then
  begin
    Node.MoveTo(PrevNode, naInsert);
    tvModuleSort.Selected := Node;
    UpdateModuleMoveButtonState;
  end;
end;

procedure TfrmConfig.btnDownClick(Sender: TObject);
var
  Node, NextNode: TTreeNode;
begin
  if not btnDown.Enabled then Exit;

  btnModuleMoveSave.Enabled := True;
  Node                      := tvModuleSort.Selected;
  NextNode                  := Node.GetNextSibling;

  if NextNode <> nil then
  begin
    NextNode.MoveTo(Node, naInsert);
    tvModuleSort.Selected := Node;
    UpdateModuleMoveButtonState;
  end;
end;

procedure TfrmConfig.btnModuleMoveSaveClick(Sender: TObject);
begin
  if Assigned(FOnModuleOrderSaved) then FOnModuleOrderSaved(Self, tvModuleSort);

  if MessageBox(Handle, PChar(LangGet('Common.CloseConfigForEffect', '希望立即查看效果，关闭配置窗体吗？')), PChar(LangGet('Common.TipTitle', c_strTip)), MB_YESNO OR MB_ICONQUESTION) = ID_YES then
  begin
    if Assigned(FOnCloseConfig) then FOnCloseConfig(Self);
  end;
end;

procedure TfrmConfig.rzpgcntrlModuleSortAndExeManagerChange(Sender: TObject);
begin
  if (rzpgcntrlModuleSortAndExeManager.ActivePage = rztbshtModuleEXE) and (lvModuleEXE.Items.Count = 0) then
  begin
    with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
    begin
      var lstEXE := TStringList.Create();
      ReadSectionValues('EXE', lstEXE);
      for var I := 0 to lstExe.Count - 1 do
      begin
        var strText := lstExe.Strings[I];
        with lvModuleEXE.Items.Add do
        begin
          Caption := strText.Split(['='])[0];
          SubItems.Add(strText.Split(['='])[1].Split([';'])[1]);
          SubItems.Add(strText.Split(['='])[1].Split([';'])[2]);
          SubItems.Add(strText.Split(['='])[1].Split([';'])[3]);
        end;
      end;
      lstEXE.Free;
      Free;
    end;
  end;
end;

procedure TfrmConfig.lvModuleEXEClick(Sender: TObject);
begin
  btnDelModuleEXE.Enabled := lvModuleEXE.SelCount <> 0;
  btnModModuleEXE.Enabled := lvModuleEXE.SelCount <> 0;
end;

procedure TfrmConfig.lvModuleEXEDblClick(Sender: TObject);
begin
  if lvModuleEXE.Selected <> nil then AddModuleExe(lvModuleEXE.Selected.Index);
end;

procedure TfrmConfig.btnDelModuleEXEClick(Sender: TObject);
begin
  var strText := lvModuleEXE.Selected.Caption;
  with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
  begin
    DeleteKey('EXE', strText);
    Free;
  end;
  lvModuleEXE.Selected.Delete;
end;

procedure TfrmConfig.btnAddModuleEXEClick(Sender: TObject);
begin
  AddModuleExe(-1);
end;

procedure TfrmConfig.btnModModuleEXEClick(Sender: TObject);
begin
  AddModuleExe(lvModuleEXE.Selected.Index);
end;

{ 添加修改 EXE }
procedure TfrmConfig.AddModuleExe(const iIndex : Integer);
var
  item: TListItem;
begin
  var frmAddModuleExe      := TfrmAddModuleExe.Create(nil);
  try
    TranslateForm(frmAddModuleExe);
    frmAddModuleExe.Position := poScreenCenter;
    frmAddModuleExe.Caption  := IfThen(iIndex = -1, LangGet('Common.AddEXEModuleTitle', '添加 EXE 模块：'), LangGet('Common.ModifyEXEModuleTitle', '修改 EXE 模块：'));
    if iIndex <> -1 then
    begin
      frmAddModuleExe.btnSelectEXE.Text := lvModuleEXE.Selected.Caption;
      frmAddModuleExe.edt2.Text         := lvModuleEXE.Selected.SubItems[0];
      frmAddModuleExe.edt3.Text         := lvModuleEXE.Selected.SubItems[1];
      frmAddModuleExe.edt4.Text         := lvModuleEXE.Selected.SubItems[2];
    end;

    if frmAddModuleExe.ShowModal <> mrOK then Exit;

    if (string(frmAddModuleExe.btnSelectEXE.Text).IsEmpty) or (string(frmAddModuleExe.edt2.Text).IsEmpty) or (string(frmAddModuleExe.edt3.Text).IsEmpty) or (string(frmAddModuleExe.edt4.Text).IsEmpty) then
    begin
      MyMSG(Handle, IfThen(iIndex = -1, LangGet('Common.AddEXEModuleEmpty', '添加 EXE 模块，四个字段不能有空值'), LangGet('Common.ModifyEXEModuleEmpty', '修改 EXE 模块，四个字段不能有空值')));
      Exit;
    end;

    { 保存到配置文件 }
    var strText := Format('4;%s;%s;%s;',[frmAddModuleExe.edt2.Text,frmAddModuleExe.edt3.Text,frmAddModuleExe.edt4.Text]);
    with TIniFile.Create(ExtractFilePath(ParamStr(0)) + 'config.ini') do
    begin
      WriteString('EXE', frmAddModuleExe.btnSelectEXE.Text, strText);
      Free;
    end;

    { 更新界面 }
    if iIndex = -1 then item := lvModuleEXE.Items.Add else item := lvModuleEXE.Selected;
    with item do
    begin
     Caption := frmAddModuleExe.btnSelectEXE.Text;
     SubItems.Add(frmAddModuleExe.edt2.Text);
     SubItems.Add(frmAddModuleExe.edt3.Text);
     SubItems.Add(frmAddModuleExe.edt4.Text);
    end;
  finally
    frmAddModuleExe.free;
  end;
end;

end.

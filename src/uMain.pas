unit uMain;

interface

uses
  Winapi.Windows, Winapi.Messages, System.IniFiles, System.SysUtils, System.Variants, System.Classes, System.Math, System.StrUtils, System.Types, System.ImageList,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.TitleBarCtrls, Vcl.ExtCtrls,Vcl.BaseImageCollection, Vcl.ImageCollection,
  Vcl.VirtualImageList, Vcl.ImgList, Vcl.StdCtrls, Vcl.Menus, Vcl.Imaging.pngimage, Vcl.Mask, Vcl.WinXCtrls, Vcl.ComCtrls, Vcl.Buttons, Vcl.TabView,
  Data.DB, DBAccess, UniDacVcl,Uni, PostgreSQLUniProvider, InterBaseUniProvider, DB2UniProvider, ODBCUniProvider, OracleUniProvider, MySQLUniProvider, UniProvider, SQLServerUniProvider,
  RzTabs, RzEdit, RzBtnEdt, uCommon, uLang, uLogger, uTabView, uAddModuleExe;

type
  TPanel = class(Vcl.ExtCtrls.TPanel)
  private
    FCornerRadius: Integer;
    procedure UpdateRoundedRegion;
    procedure SetCornerRadius(const Value: Integer);
  protected
    procedure CreateWnd; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
  published
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius default 20;
  end;

type
  TfrmMain = class(TForm)
    tlbrpnl1: TTitleBarPanel;
    tmrStart: TTimer;
    tmrExpand: TTimer;
    pnlModule: TPanel;
    pnlPages: TPanel;
    pgModule: uTabView.TTabView;
    pnlWelcome: TPanel;
    pnlConfig: TPanel;
    tvModule: TTreeView;
    imlToolImages: TImageList;
    vrtlmglstTreeView: TVirtualImageList;
    imgclctnTreeViewModule: TImageCollection;
    lblTitle: TLabel;
    lblTime: TLabel;
    tmrTime: TTimer;
    trycnModule: TTrayIcon;
    pmModule: TPopupMenu;
    mniShow: TMenuItem;
    mniLine01: TMenuItem;
    mniExit: TMenuItem;
    vrtlmglstModule: TVirtualImageList;
    imgclctnModule: TImageCollection;
    rzpgcntrlConfig: TRzPageControl;
    rztbshtSystem: TRzTabSheet;
    lblWelcome: TLabel;
    lblOnlyOneInstance: TLabel;
    lblLanguage: TLabel;
    cbbLanguage: TComboBox;
    edtAppTile: TEdit;
    tglswtchOnlyOneRunInstance: TToggleSwitch;
    rztbshtModuleConfig: TRzTabSheet;
    rzpgcntrlModuleSortAndExeManager: TRzPageControl;
    rztbshtModuleEXE: TRzTabSheet;
    lvModuleEXE: TListView;
    pnlModuleEXE: TPanel;
    btnAddModuleEXE: TSpeedButton;
    btnDelModuleEXE: TSpeedButton;
    rztbshtModuleSort: TRzTabSheet;
    pnlModuleMove: TPanel;
    btnDown: TSpeedButton;
    btnUP: TSpeedButton;
    btnModuleMoveSave: TSpeedButton;
    tvModuleSort: TTreeView;
    rztbshtDatabase: TRzTabSheet;
    rztbshtEXEPath: TRzTabSheet;
    lblVlcPath: TLabel;
    imgVLCOK: TImage;
    lblChromePath: TLabel;
    imgChromeOK: TImage;
    btnVlcPath: TRzButtonEdit;
    btnChromePath: TRzButtonEdit;
    rzpgcntrlDataBaseConfig: TRzPageControl;
    rztbshtDataBaseManager: TRzTabSheet;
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
    imgclctnButton: TImageCollection;
    vrtlmglstButton: TVirtualImageList;
    btnDBConnect: TButton;
    btnDBDisconnect: TButton;
    btnDelConnect: TButton;
    lblChromePath1: TLabel;
    btnChromePath1: TRzButtonEdit;
    UniConnection: TUniConnection;
    UniConnectDialog: TUniConnectDialog;
    SQLServerUniProvider1: TSQLServerUniProvider;
    MySQLUniProvider1: TMySQLUniProvider;
    OracleUniProvider1: TOracleUniProvider;
    ODBCUniProvider1: TODBCUniProvider;
    DB2UniProvider1: TDB2UniProvider;
    InterBaseUniProvider1: TInterBaseUniProvider;
    PostgreSQLUniProvider1: TPostgreSQLUniProvider;
    lblJavaPath: TLabel;
    btnJavaPath: TRzButtonEdit;
    edtTemp: TEdit;
    dlgOpenLoginCheck: TOpenDialog;
    lblLoginUser: TLabel;
    btnExpand: TSpeedButton;
    btnModModuleEXE: TSpeedButton;
    procedure tlbrpnl1CustomButtons0Click(Sender: TObject);
    procedure tlbrpnl1CustomButtons0Paint(Sender: TObject);
    procedure tlbrpnl1CustomButtons1Click(Sender: TObject);
    procedure tlbrpnl1CustomButtons1Paint(Sender: TObject);
    procedure tmrStartTimer(Sender: TObject);
    procedure tmrExpandTimer(Sender: TObject);
    procedure btnExpandClick(Sender: TObject);
    procedure cbbLanguageChange(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure tmrTimeTimer(Sender: TObject);
    procedure pgModuleCloseTab(Sender: TObject; ATab: TTabViewTab; var ACanClose: Boolean);
    procedure pgModuleTabFloat(Sender: TObject; ATab: TTabViewTab; var AAllow: Boolean);
    procedure pgModuleTabDockBack(Sender: TObject);
    procedure mniShowClick(Sender: TObject);
    procedure mniExitClick(Sender: TObject);
    procedure tvModuleDblClick(Sender: TObject);
    procedure pgModuleChange(Sender: TObject);
    procedure btnExpandMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure btnDBConnectClick(Sender: TObject);
    procedure UniConnectionAfterConnect(Sender: TObject);
    procedure UniConnectionAfterDisconnect(Sender: TObject);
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
    FbExit          : Boolean;
    { 模块面板当前是否展开 }
    FModuleExpanded : Boolean;
    { 模块列表展开 / 折叠动画状态 }
    FExpandAnimating: Boolean;
    FExpandAnimFrom : Integer;
    FExpandAnimTo   : Integer;
    FExpandAnimTick : UInt64;
    FModuleAnimLayout: Boolean;
    { 托盘菜单是否已插入显示 / 退出项 }
    FModuleMenuHasShowItems: Boolean;
    { 语言下拉框是否正在初始化 }
    FUpdatingLanguage: Boolean;
    { 语言下拉框各项对应的语言代码 }
    FLangCodes: TArray<string>;
    { 当前激活的页签内容容器 }
    function  ActivePage: TTabPage;
    { 模块页签数量（不含参数配置页签） }
    function  ModuleTabCount: Integer;
    { 参数配置页签是否已打开 }
    function  ConfigTabOpen: Boolean;
    { 参数配置页签的序号；未打开时返回 -1 }
    function  ConfigTabIndex: Integer;
    { 显示当前激活页签的内容 }
    procedure ShowActiveTabPage;
    { 显示欢迎页面（没有激活的页签） }
    procedure ShowWelcomePage;
    { 打开 / 关闭参数配置页签 }
    procedure ActivateConfigPage;
    procedure CloseConfigTab;
    { 激活指定序号的页签（强制触发 OnChangeTab） }
    procedure ActivateTabIndex(AIndex: Integer);
    { 绘制自定义按钮 }
    procedure DrawTitleBarButton(Sender: TObject; const iIndex: Integer);
  	{ 居中显示 }
    procedure CenterTitle;
  	{检查 DLL 窗体模块是否已经创建了 }
    function CheckExistModule(const strModuleInfo : string) : Boolean;
  	{ 创建 DLL 窗体模块 }
    procedure CreateDllForm(const strModuleInfo : string);
  	{ 销毁 DLL 窗体模块 }
    procedure FreeDllForm;
    { 销毁指定页签上的 DLL 窗体模块 }
    procedure FreeDllFormOf(APage: TTabPage);
    procedure ModuleMenuItemOnClick(Sender: TObject);
    { 程序退出时，销毁所有的 DLL 模块 }
    procedure FreeAllDllForm;
    { 配置页面初始化 }
    procedure InitConfigPage;
  	{ 数据库连接 }
    procedure LinkDataBase;
    { 调整模块位置时，上移、下移按钮的可用状态 }
    procedure UpdateModuleMoveButtonState;
    { 页签销毁之后 }
    procedure AfterTabFree;
    { 添加修改 EXE}
    procedure AddModuleExe(const iIndex : Integer);
    { 把 96 DPI 下的设计像素换算成当前 DPI 的像素 }
    function  ScalePx(const AValue: Integer): Integer;
    { 按当前展开状态 + 当前 DPI 应用模块面板宽度 }
    procedure ApplyModulePanelWidth;
    { 设置模块面板的展开 / 折叠 }
    procedure SetModuleExpanded(const AValue: Boolean);
    { 模块列表展开 / 折叠动画 }
    procedure AnimateModulePanel(const ATargetWidth: Integer);
    procedure StopModuleAnimation;
    procedure FinishModuleAnimation;
    { 动画期间保持模块列表宽度固定并裁切显示，避免出现横向滚动条 }
    procedure BeginModuleAnimLayout(const AContentWidth: Integer);
    procedure EndModuleAnimLayout;
    { 应用当前语言到界面（支持运行时动态切换） }
    procedure ApplyLanguage;
    { 初始化语言下拉框 }
    procedure InitLanguageCombo;
    { 重算页签条右侧要为标题栏按钮预留的宽度 }
    procedure UpdateTabViewRightMargin;
    { 屏幕 DPI 变化之后重新对齐按像素写死的宽度 }
    procedure FormAfterMonitorDpiChanged(Sender: TObject; OldDPI, NewDPI: Integer);
    { RzTabs 的页签尺寸不随 DPI 缩放，按当前 DPI 重新换算 }
    procedure ApplyTabControlSize(APageControl: TRzPageControl; const ADesignWidth, ADesignHeight: Integer);
    { 重算配置页里三个 RzPageControl 的页签尺寸 }
    procedure ApplyConfigTabSizes;
  protected
    { 绘制非客户区 }
    procedure WMNCACTIVE(var msg: TWMNCActivate); message WM_NCACTIVATE;
    { 销毁所有的 DLL Form 模块 }
    procedure WMFREEALLDLLFORM(var msg: TMessage); message WM_FREEALLDLLFORM;
  end;

var
  frmMain: TfrmMain;

implementation

uses uDllDelphi, uDllExe, uDllVCDLG;

{$R *.dfm}
{$I config.inc}

{ 使用定时器，避免界面初始化时界面的闪烁；窗口默认最小化，初始化完成后最大化显示 }
procedure TfrmMain.tmrStartTimer(Sender: TObject);
begin
  tmrStart.Enabled      := False;
  FbExit                := False;
  FModuleExpanded       := True;
  CustomTitleBar.Height := ScalePx(cTitleBarHeight);
  lblTime.Caption       := GetCurrentTime;
  ApplyLanguage;
  AddDllDirectory(PChar(ExtractFilePath(ParamStr(0)) + c_strPlugIns));

  ShowWelcomePage;
  ApplyModulePanelWidth;
  UpdateTabViewRightMargin;
  ApplyConfigTabSizes;

  { 加载模块列表 }
  var strMouduleFileName := ChangeFileExt(ParamStr(0), '.dat');
  if FileExists(strMouduleFileName) then
  begin
    with TMemoryStream.Create do
    begin
      LoadFromFile(strMouduleFileName);
      Position := 0;
      ReadComponent(tvModule);
      tvModule.Visible := True;
      Free;
    end;
  end
  else
  begin
    LoadModuleList(tvModule);
  end;
  Winapi.Windows.SetFocus(tvModule.Handle);
  if tvModule.Items.Count > 0 then tvModule.Selected := tvModule.Items[0];
  LoadModuleToPopMenu(tvModule, pmModule, ModuleMenuItemOnClick);

  { 配置页面初始化 }
  InitConfigPage;

  { 程序初始化完毕，最大化显示窗体 }
  WindowState := TWindowState.wsMaximized;
end;

{ 配置页面初始化 }
procedure TfrmMain.InitConfigPage;
begin
  rzpgcntrlConfig.ActivePageIndex                  := 3;
  rzpgcntrlModuleSortAndExeManager.ActivePageIndex := 0;
  edtAppTile.Text                                  := GetTitleText;
  rzpgcntrlDataBaseConfig.ActivePageIndex          := 1;
  InitLanguageCombo;
  LinkDataBase;
end;

procedure TfrmMain.tmrTimeTimer(Sender: TObject);
begin
  lblTime.Caption := GetCurrentTime;
end;

{ 应用当前语言到界面（支持运行时动态切换） }
procedure TfrmMain.ApplyLanguage;
begin
  TranslateForm(Self);
  if tlbrpnl1.CustomButtons.Count > 1 then
  begin
    tlbrpnl1.CustomButtons[0].Hint := LangGet('frmMain.CustomButton0.Hint');
    tlbrpnl1.CustomButtons[1].Hint := LangGet('frmMain.CustomButton1.Hint');
  end;
  tglswtchOnlyOneRunInstance.StateCaptions.CaptionOn  := LangGet('frmMain.tglswtchOnlyOneRunInstance.On');
  tglswtchOnlyOneRunInstance.StateCaptions.CaptionOff := LangGet('frmMain.tglswtchOnlyOneRunInstance.Off');
  if lvModuleEXE.Columns.Count >= 4 then
  begin
    lvModuleEXE.Columns[0].Caption := LangGet('frmMain.lvModuleEXE.Col0');
    lvModuleEXE.Columns[1].Caption := LangGet('frmMain.lvModuleEXE.Col1');
    lvModuleEXE.Columns[2].Caption := LangGet('frmMain.lvModuleEXE.Col2');
    lvModuleEXE.Columns[3].Caption := LangGet('frmMain.lvModuleEXE.Col3');
  end;

  var strTitle := StringReplace(LangGet('Common.WelcomeTitle'), '%s', GetTitleText, []);
  Caption              := strTitle;
  Application.Title    := strTitle;
  lblTitle.Caption     := StringReplace(LangGet('Common.WelcomeTitle'), '%s', GetShortTitleText, []);
  lblTitle.Hint        := GetTitleText;
  lblTitle.ShowHint    := True;
  trycnModule.Hint     := strTitle;
  lblLoginUser.Caption := IfThen(Hint.IsEmpty, '', StringReplace(LangGet('Common.CurrentUser'), '%s', Hint, []));
  btnExpand.Hint       := IfThen(FModuleExpanded, LangGet('Common.ExpandHint', c_strExpandHint), LangGet('Common.CollapseHint', c_strCollapHint));
  edtAppTile.Text      := GetTitleText;

  var LConfigIndex := ConfigTabIndex;
  if LConfigIndex >= 0 then pgModule.Tabs[LConfigIndex].Caption := LangGet('Common.ConfigTab');
  if FModuleMenuHasShowItems and (pmModule.Items.Count >= 4) then
  begin
    pmModule.Items[0].Caption := LangGet('Common.Show');
    pmModule.Items[pmModule.Items.Count - 1].Caption := LangGet('Common.Exit');
  end;

  rzpgcntrlConfig.Invalidate;
  rzpgcntrlDataBaseConfig.Invalidate;
  rzpgcntrlModuleSortAndExeManager.Invalidate;
  CenterTitle;
end;

{ 初始化语言下拉框 }
procedure TfrmMain.InitLanguageCombo;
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

procedure TfrmMain.cbbLanguageChange(Sender: TObject);
begin
  if FUpdatingLanguage then Exit;
  if (cbbLanguage.ItemIndex < 0) or (cbbLanguage.ItemIndex >= Length(FLangCodes)) then Exit;
  var LCode := FLangCodes[cbbLanguage.ItemIndex];
  if SameText(LCode, CurrentLanguage) then Exit;
  if not LoadLanguage(LCode) then Exit;
  SaveLanguage(LCode);
  ApplyLanguage;
end;

procedure TfrmMain.btnExpandClick(Sender: TObject);
begin
  SetModuleExpanded(not FModuleExpanded);
end;

{ 把 96 DPI 下的设计像素换算成当前 DPI 的像素 }
function TfrmMain.ScalePx(const AValue: Integer): Integer;
begin
  Result := IfThen(pnlModule <> nil, pnlModule.ScaleValue(AValue), AValue);
end;

{ 按当前展开状态 + 当前 DPI 应用模块面板宽度 }
procedure TfrmMain.ApplyModulePanelWidth;
begin
  if pnlModule = nil then Exit;
  pnlModule.Width := ScalePx(IfThen(FModuleExpanded, c_intModuleMaxWidth, c_intModuleMinWidth));
end;

{ 设置模块面板的展开 / 折叠 }
procedure TfrmMain.SetModuleExpanded(const AValue: Boolean);
begin
  FModuleExpanded := AValue;
  btnExpand.Hint  := IfThen(FModuleExpanded, LangGet('Common.ExpandHint', c_strExpandHint), LangGet('Common.CollapseHint', c_strCollapHint));
  AnimateModulePanel(ScalePx(IfThen(FModuleExpanded, c_intModuleMaxWidth, c_intModuleMinWidth)));
end;

{ 启动模块列表宽度动画；动画中途再次触发时从当前宽度平滑转向新目标 }
procedure TfrmMain.AnimateModulePanel(const ATargetWidth: Integer);
begin
  if pnlModule = nil then Exit;
  if pnlModule.Width = ATargetWidth then
  begin
    StopModuleAnimation;
    tvModule.Visible := FModuleExpanded;
    Exit;
  end;

  BeginModuleAnimLayout(ScalePx(c_intModuleMaxWidth));
  if FModuleExpanded then tvModule.Visible := True;
  FExpandAnimFrom := pnlModule.Width;
  FExpandAnimTo   := ATargetWidth;
  FExpandAnimTick := GetTickCount64;
  if FExpandAnimating then Exit;
  FExpandAnimating  := True;
  tmrExpand.Enabled := True;
end;

{ 停止宽度动画（不改变当前宽度） }
procedure TfrmMain.StopModuleAnimation;
begin
  if not FExpandAnimating then Exit;
  FExpandAnimating  := False;
  tmrExpand.Enabled := False;
  EndModuleAnimLayout;
end;

{ 动画期间固定模块列表为展开宽度，由 pnlModule 裁切，避免树内容被压缩时闪现横向滚动条 }
procedure TfrmMain.BeginModuleAnimLayout(const AContentWidth: Integer);
begin
  if FModuleAnimLayout then Exit;
  FModuleAnimLayout   := True;
  tvModule.Align      := TAlign.alNone;
  tvModule.SetBounds(0, 0, AContentWidth, pnlModule.ClientHeight);
end;

procedure TfrmMain.EndModuleAnimLayout;
begin
  if not FModuleAnimLayout then Exit;
  FModuleAnimLayout   := False;
  tvModule.Align      := TAlign.alClient;
end;

{ 动画结束：对齐目标宽度并同步内容可见性 }
procedure TfrmMain.FinishModuleAnimation;
begin
  { 先对齐目标宽度：折叠时先隐藏再恢复布局，避免恢复 alClient 的瞬间闪现横向滚动条 }
  pnlModule.Width := FExpandAnimTo;
  if not FModuleExpanded then tvModule.Visible := False;
  StopModuleAnimation;
  tvModule.Visible := FModuleExpanded;
  OnResize(nil);
end;

procedure TfrmMain.tmrExpandTimer(Sender: TObject);
begin
  if not FExpandAnimating then Exit;
  var LProgress := (GetTickCount64 - FExpandAnimTick) / cAnimDurationDefault;
  if LProgress >= 1 then
  begin
    FinishModuleAnimation;
    Exit;
  end;

  var LWidth := EaseInt(FExpandAnimFrom, FExpandAnimTo, aeEaseInOutCubic, LProgress);
  if LWidth = pnlModule.Width then Exit;
  pnlModule.Width := LWidth;
  if FModuleAnimLayout then tvModule.Height := pnlModule.ClientHeight;
  OnResize(nil);
end;

{ 重算页签条右侧要为标题栏按钮预留的宽度：系统按钮宽度取 DWM 的实际值（物理像素），两个自定义按钮按当前 DPI 换算 }
procedure TfrmMain.UpdateTabViewRightMargin;
var
  LReserved: Integer;
begin
  if (pgModule = nil) or (CustomTitleBar = nil) then Exit;

  LReserved := CustomTitleBar.CaptionButtonsRect.Width;
  if LReserved <= 0 then LReserved := ScalePx(c_intCaptionButtonsWidth);
  LReserved := LReserved + ScalePx(c_intTitleBarButtonWidth) * 2 + ScalePx(c_intTitleBarMarginGap);
  if pgModule.Margins.Right <> LReserved then pgModule.Margins.Right := LReserved;
end;

{ 屏幕 DPI 变化之后：VCL 已按比例缩放了控件，这里把按像素写死的宽度再对齐一次 }
procedure TfrmMain.FormAfterMonitorDpiChanged(Sender: TObject; OldDPI, NewDPI: Integer);
begin
  if not FModuleExpanded then tvModule.Visible := False;
  StopModuleAnimation;
  ApplyModulePanelWidth;
  tvModule.Visible := FModuleExpanded;
  UpdateTabViewRightMargin;
  ApplyConfigTabSizes;
end;

{ RzTabs 的 TabWidth / TabHeight 是固定像素，组件本身不参与 DPI 缩放，
  这里按当前 DPI 重新换算；否则 150% 下字体放大了页签却没变宽，字符会被裁掉 }
procedure TfrmMain.ApplyTabControlSize(APageControl: TRzPageControl;
  const ADesignWidth, ADesignHeight: Integer);
var
  LWidth, LHeight: Integer;
begin
  if APageControl = nil then Exit;

  LWidth  := ScalePx(ADesignWidth);
  LHeight := ScalePx(ADesignHeight);

  { 赋值会触发 Rebuild，值没变就不要动 }
  if APageControl.TabWidth <> LWidth then
    APageControl.TabWidth := LWidth;
  if APageControl.TabHeight <> LHeight then
    APageControl.TabHeight := LHeight;
end;

{ 配置页里三个 RzPageControl 的页签，都是 96 DPI 下按 200 像素宽设计的 }
procedure TfrmMain.ApplyConfigTabSizes;
begin
  ApplyTabControlSize(rzpgcntrlConfig, c_intTabWidth, c_intTabHeightConfig);
  ApplyTabControlSize(rzpgcntrlDataBaseConfig, c_intTabWidth, c_intTabHeightDataBase);
  ApplyTabControlSize(rzpgcntrlModuleSortAndExeManager, c_intTabWidth, c_intTabHeightModuleSort);
end;

procedure TfrmMain.btnExpandMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = TMouseButton.mbRight then
  begin
    if FModuleMenuHasShowItems and (pmModule.Items.Count >= 4) then
    begin
      pmModule.Items[0].Visible := False;
      pmModule.Items[1].Visible := False;
      pmModule.Items[pmModule.Items.Count - 1].Visible := False;
      pmModule.Items[pmModule.Items.Count - 2].Visible := False;
    end;
    pmModule.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
  end;
end;

{ 居中显示 }
procedure TfrmMain.CenterTitle;
begin
  lblTitle.Left     := (lblTitle.Parent.Width - lblTitle.Width) div 2;
  lblTitle.Top      := (Height - lblTitle.Height - tlbrpnl1.Height) div 2 - 100;
  lblTime.Top       := lblTitle.Top  + lblTitle.Height + 20;
  lblTime.Left      := lblTitle.Left + lblTitle.Width  - lblTime.Width;
  lblLoginUser.Top  := lblTime.Top   + lblTime.Height  + 20;
  lblLoginUser.Left := lblTitle.Left + lblTitle.Width  - lblLoginUser.Width;
end;

{ 绘制自定义按钮 }
procedure TfrmMain.DrawTitleBarButton(Sender: TObject; const iIndex: Integer);
begin
  var SysButton := TSystemTitleBarButton(Sender);
  var X         := SysButton.ClientRect.Left + (SysButton.ClientRect.Width - 16) div 2;
  var Y         := SysButton.ClientRect.Top  + (SysButton.ClientRect.Height - 16) div 2;
  imlToolImages.Draw(SysButton.Canvas, X, Y, iIndex);
end;

{ 窗体关闭时，销毁所有的 DLL 窗体模块 }
procedure TfrmMain.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if not FbExit then
  begin
    Action := TCloseAction.caNone;
    Hide;
    PostMessage(Handle, WM_FREEALLDLLFORM, 0, 0);
  end
  else
  begin
    Action := TCloseAction.caFree;
  end;
end;

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  pgModule.OnTabFloat   := pgModuleTabFloat;
  pgModule.OnTabDockBack:= pgModuleTabDockBack;
  Constraints.MinHeight := 900;
  Constraints.MinWidth  := 1500;
  OnAfterMonitorDpiChanged := FormAfterMonitorDpiChanged;
end;

procedure TfrmMain.FormResize(Sender: TObject);
var
  rt1, rt2: TRect;
begin
  CenterTitle;
  UpdateTabViewRightMargin;

  var LPage := ActivePage;
  if LPage = nil then Exit;

  var hDllForm := LPage.DisabledIndex;
  if hDllForm = -1 then Exit;

  { 只同步真正挂在本页签上的窗口；嵌入失败时窗口会作为独立窗口运行，不能按页签尺寸去挪它 }
  if GetAncestor(hDllForm, GA_PARENT) <> LPage.Handle then Exit;

  { DLL 窗体最大化；判断窗体大小是否发生改变，如果发生改变，刷新界面大小，否则不刷新。目的是减少界面闪烁 }
  GetWindowRect(LPage.Handle, rt1);
  GetWindowRect(hDllForm, rt2);
  if rt1 <> rt2 then SetWindowPos(hDllForm, 0, 0, 0, LPage.ClientWidth, LPage.ClientHeight, SWP_NOZORDER + SWP_NOACTIVATE);
end;

procedure TfrmMain.mniExitClick(Sender: TObject);
begin
   tmrTime.Enabled := False;
   Close;
end;

procedure TfrmMain.mniShowClick(Sender: TObject);
begin
  Show;
  PostMessage(Handle, WM_SYSCOMMAND, SC_RESTORE, 0);
  trycnModule.Visible := False;
end;

procedure TfrmMain.ModuleMenuItemOnClick(Sender: TObject);
begin
  var iTag := TMenuItem(Sender).Tag;
  if iTag < c_iMinModuleIndex then Exit;

  for var I := 0 to tvModule.Items.Count - 1 do
  begin
    if (not (tvModule.Items[I].HasChildren)) and (tvModule.Items[I].ExpandedImageIndex = iTag) then
    begin
      tvModule.Items[I].Selected := True;
      tvModule.OnDblClick(nil);
      if not Visible then mniShowClick(nil);
      Break;
    end;
  end;
end;

procedure TfrmMain.tlbrpnl1CustomButtons0Paint(Sender: TObject);
begin
  DrawTitleBarButton(Sender, 0);
end;

procedure TfrmMain.tlbrpnl1CustomButtons1Paint(Sender: TObject);
begin
  DrawTitleBarButton(Sender, 1);
end;

procedure TfrmMain.tlbrpnl1CustomButtons0Click(Sender: TObject);
begin
  if FModuleExpanded then btnExpandClick(nil);
  ActivateConfigPage;
end;

procedure TfrmMain.tlbrpnl1CustomButtons1Click(Sender: TObject);
begin
  if not FModuleMenuHasShowItems then
  begin
    var mmItem1     := TMenuItem.Create(Self);
    mmItem1.Caption := LangGet('Common.Show');
    mmItem1.OnClick := mniShowClick;
    pmModule.Items.Insert(0, mmItem1);

    var mmItem2     := TMenuItem.Create(Self);
    mmItem2.Caption := '-';
    pmModule.Items.Insert(1, mmItem2);

    var mmItem3     := TMenuItem.Create(Self);
    mmItem3.Caption := '-';
    pmModule.Items.Add(mmItem3);

    var mmItem4     := TMenuItem.Create(Self);
    mmItem4.Caption := LangGet('Common.Exit');
    mmItem4.OnClick := mniExitClick;
    pmModule.Items.Add(mmItem4);
    FModuleMenuHasShowItems := True;
  end
  else
  begin
    pmModule.Items[0].Visible := True;
    pmModule.Items[1].Visible := True;
    pmModule.Items[pmModule.Items.Count - 1].Visible := True;
    pmModule.Items[pmModule.Items.Count - 2].Visible := True;
  end;

  WindowState := TWindowState.wsMinimized;
  Hide;
  trycnModule.Visible := True;
end;

{ 销毁所有的 DLL Form 模块 }
procedure TfrmMain.WMFREEALLDLLFORM(var msg: TMessage);
begin
  FreeAllDllForm;
  FbExit := True;
  Close;
end;

{ 程序退出时，销毁所有的 DLL 模块 }
procedure TfrmMain.FreeAllDllForm;
begin
  for var I := 0 to pgModule.Tabs.Count - 1 do
  begin
    ActivateTabIndex(I); // 设置激活页面
    DelayTime(100);      // 等待页签切换完成
    FreeDllForm;         // 销毁激活页面 DLL Form 模块
  end;

  { 已拖出为独立窗体的模块同样要销毁 }
  for var I := 0 to pgModule.FloatingCount - 1 do FreeDllFormOf(pgModule.FloatingPage(I));

  { 关闭所有浮动窗体，页面放回主界面（随后随主窗体一起销毁） }
  pgModule.CloseAllFloating;
end;

{ 销毁 DLL 窗体模块 }
procedure TfrmMain.FreeDllForm;
begin
  FreeDllFormOf(ActivePage);
end;

{ 销毁指定页签上的 DLL 窗体模块 }
procedure TfrmMain.FreeDllFormOf(APage: TTabPage);
begin
  if APage = nil then Exit;
  var strInfo := APage.Hint;
  if Trim(strInfo).IsEmpty then Exit;
  if tvModule.Selected = nil then Exit;
  
  FLogger.Log('销毁模块：' + tvModule.Selected.Text + '(' + strInfo.Split([';'])[0] + ')'); 
  var lsDll := TLangStyle(StrToInt(strInfo.Split([';'])[1]));
  case lsDll of
    lsDelphi: FreeDelphiFormDll(APage);
    lsEXE   : FreeEXEForm(APage);
    lsVCDLG : FreeVcDlgFormDll(APage);
    lsQT    : FreeVcDlgFormDll(APage);
    lsVCMFC : ;
  end;
end;

procedure TfrmMain.WMNCACTIVE(var msg: TWMNCActivate);
begin
  msg.Result := 1;
end;

procedure TfrmMain.pgModuleChange(Sender: TObject);
begin
  { 页签全部拖出为独立窗体时，主界面显示欢迎页 }
  if pgModule.ActiveTab = nil then
  begin
    ShowWelcomePage;
    Exit;
  end;

  ShowActiveTabPage;
  OnResize(nil);

  var iTag := pgModule.ActiveTab.Tag;
  if iTag < c_iMinModuleIndex then Exit;
  for var I := 0 to tvModule.Items.Count - 1 do
  begin
    if (not (tvModule.Items[I].HasChildren)) and (tvModule.Items[I].ExpandedImageIndex = iTag) then
    begin
      tvModule.Items[I].Selected := True;
      Break;
    end;
  end;
end;

{ 当前激活的页签内容容器 }
function TfrmMain.ActivePage: TTabPage;
begin
  Result := nil;
  if pgModule.ActiveTab = nil then Exit;
  var LControl := pgModule.ActiveTab.Control;
  if LControl is TTabPage then Result := TTabPage(LControl);
end;

{ 模块页签数量（不含参数配置页签） }
function TfrmMain.ModuleTabCount: Integer;
begin
  Result := pgModule.Tabs.Count;
  if ConfigTabOpen then Dec(Result);
end;

{ 参数配置页签的序号；未打开时返回 -1 }
function TfrmMain.ConfigTabIndex: Integer;
begin
  Result := -1;
  for var I := 0 to pgModule.Tabs.Count - 1 do
    if pgModule.Tabs[I].Control = pnlConfig then Exit(I);
end;

{ 参数配置页签是否已打开 }
function TfrmMain.ConfigTabOpen: Boolean;
begin
  Result := ConfigTabIndex >= 0;
end;

{ 显示当前激活页签的内容 }
procedure TfrmMain.ShowActiveTabPage;
begin
  pgModule.ShowPage(pgModule.ActiveTab);
  if pgModule.ActiveTab <> nil then pnlWelcome.Visible := False;
end;

{ 显示欢迎页面（没有激活的页签） }
procedure TfrmMain.ShowWelcomePage;
begin
  pgModule.ShowPage(nil);
  pgModule.TabIndex  := -1;
  pnlWelcome.Visible := True;
  Resize;
end;

{ 激活指定序号的页签（强制触发 OnChangeTab） }
procedure TfrmMain.ActivateTabIndex(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex >= pgModule.Tabs.Count) then Exit;
  pgModule.TabIndex := -1;
  pgModule.TabIndex := AIndex;
end;

{ 打开参数配置页签 }
procedure TfrmMain.ActivateConfigPage;
begin
  ApplyConfigTabSizes;

  if not ConfigTabOpen then
  begin
    var LTab := pgModule.AddTabPage(pnlConfig, LangGet('Common.ConfigTab'), -1);
    LTab.Tag   := 1;
    { 参数配置页签固定在最左边 }
    LTab.Index := 0;
  end;
  ActivateTabIndex(ConfigTabIndex);
end;

{ 关闭参数配置页签（只隐藏，不销毁内容） }
procedure TfrmMain.CloseConfigTab;
var
  LIndex: Integer;
begin
  LIndex := ConfigTabIndex;
  if LIndex < 0 then Exit;

  pgModule.Tabs.Delete(LIndex);
  pnlConfig.Visible := False;

  if ModuleTabCount > 0 then
    ActivateTabIndex(pgModule.Tabs.Count - 1)
  else
  begin
    if not FModuleExpanded then btnExpandClick(nil);
    ShowWelcomePage;
  end;
end;

{ 页签销毁之后 }
procedure TfrmMain.AfterTabFree;
begin
  if ModuleTabCount > 0 then Exit;

  if ConfigTabOpen then
    ActivateTabIndex(ConfigTabIndex)
  else
  begin
    if not FModuleExpanded then btnExpandClick(nil);
    ShowWelcomePage;
  end;
end;

procedure TfrmMain.pgModuleCloseTab(Sender: TObject; ATab: TTabViewTab; var ACanClose: Boolean);
begin
  { 配置页签不允许销毁，只隐藏 }
  if ATab.Control = pnlConfig then
  begin
    ACanClose := False;
    CloseConfigTab;
    Exit;
  end;

  { 关闭的不是当前激活页签时，先激活它，确保销毁的是对应的 DLL 窗体 }
  if (ATab <> pgModule.ActiveTab) and (ATab.Index >= 0) then
    ActivateTabIndex(ATab.Index);

  { 销毁激活页面 DLLForm 模块 }
  FreeDllForm;

  { 销毁页签的内容容器（页签本身由 TTabView 销毁） }
  if ATab.Control is TTabPage then
  begin
    var LPage := TTabPage(ATab.Control);
    ATab.Control := nil;
    LPage.Free;
  end;

  { 销毁页签 }
  ACanClose := True;

  { 延迟到消息队列中执行，不阻碍页签的销毁；等待页签销毁完毕 }
  TThread.ForceQueue(nil, procedure begin AfterTabFree; end);
end;

{ 页签被拖出为独立窗体之前询问：参数配置页签不允许拖出 }
procedure TfrmMain.pgModuleTabFloat(Sender: TObject; ATab: TTabViewTab; var AAllow: Boolean);
begin
  if ATab.Control = pnlConfig then AAllow := False;
end;

{ 独立窗体关闭、页签回嵌之后：主窗体已重新显示，收起托盘图标 }
procedure TfrmMain.pgModuleTabDockBack(Sender: TObject);
begin
  if trycnModule.Visible then trycnModule.Visible := False;
  { 回到主窗体时，若左侧模块列表没有折叠则先折叠起来 }
  if FModuleExpanded then btnExpandClick(nil);
end;

{检查 DLL 窗体模块是否已经创建了 }
function TfrmMain.CheckExistModule(const strModuleInfo: string): Boolean;
begin
  Result := False;
  for var I := 0 to pgModule.Tabs.Count - 1 do
  begin
    if SameText(pgModule.Tabs[I].Hint, strModuleInfo) then
    begin
       Result := True;
       ActivateTabIndex(I);
    end;
  end;
  if Result then Exit;

  { 模块可能已拖出为独立窗体：把它提到最前 }
  var LFloatPage := pgModule.FindFloatingPage(strModuleInfo);
  if LFloatPage <> nil then
  begin
    pgModule.ActivateFloating(LFloatPage);
    Result := True;
  end;
end;

procedure TfrmMain.tvModuleDblClick(Sender: TObject);
begin
  if tvModule.Selected = nil then Exit;
  if tvModule.Selected.HasChildren then Exit;
  if tvModule.Selected.ExpandedImageIndex < c_iMinModuleIndex then Exit;
  var strModuleInfo := tvModule.Selected.Hint;
  if Trim(strModuleInfo).IsEmpty then Exit;
  if CheckExistModule(strModuleInfo) then Exit;

  CreateDllForm(strModuleInfo);
end;

{ 创建 DLL 窗体模块 }
procedure TfrmMain.CreateDllForm(const strModuleInfo: string);
begin
  var strArrInfo     := strModuleInfo.Split([';']);
  var lsDll          := TLangStyle(StrToInt(strArrInfo[1]));
  var strDllFileName := Ifthen(lsDll = lsEXE, WhereIs(strArrInfo[0]), ExtractFilePath(ParamStr(0)) + c_strPlugins + strArrInfo[0]);

  if FModuleExpanded then
  begin
    btnExpandClick(nil);
    DelayTime(cAnimDurationDefault);
  end;

  var LPage           := TTabPage.Create(pnlPages);
  LPage.Parent        := pnlPages;
  LPage.Caption       := strArrInfo[2].Substring(strArrInfo[2].LastIndexOf('/') + 1);
  LPage.Hint          := strModuleInfo;                        // 判断模块是否已经创建时使用；
  LPage.Tag           := tvModule.Selected.ExpandedImageIndex; // 菜单和模块列表关联时使用；
  LPage.DisabledIndex := -1;                                   // 存放 DLL 模块主窗体句柄；暂时置为 -1；
  pgModule.AddTabPage(LPage, LPage.Caption, -1);

  FLogger.Log('运行模块：' + tvModule.Selected.Text + '(' + strArrInfo[0] + ')'); 
  case lsDll of
    lsDelphi: CreateDelphiFormDll(strDllFileName);
    lsEXE   : CreateEXEForm(strDllFileName);
    lsVCDLG : CreateVCDLGDllForm(strDllFileName);
    lsQT    : CreateVCDLGDllForm(strDllFileName);
  end;
end;


constructor TPanel.Create(AOwner: TComponent);
begin
  inherited;
  BevelInner := bvNone;
  BevelOuter := bvNone;
  FCornerRadius := 30;
end;

procedure TPanel.CreateWnd;
begin
  inherited;
  if SameText(Name, 'pnlPages') then UpdateRoundedRegion;
end;

procedure TPanel.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  inherited;
  if HandleAllocated and SameText(Name, 'pnlPages') then UpdateRoundedRegion;
end;

procedure TPanel.SetCornerRadius(const Value: Integer);
begin
  if FCornerRadius <> Value then
  begin
    FCornerRadius := Value;
    if SameText(Name, 'pnlPages') then UpdateRoundedRegion;
  end;
end;

procedure TPanel.UpdateRoundedRegion;
begin
  if not HandleAllocated then Exit;
  if not SameText(Name, 'pnlPages') then Exit;

  var Rgn := CreateRoundRectRgn(0, 0, ClientWidth, ClientHeight, FCornerRadius, FCornerRadius);
  try
    SetWindowRgn(Handle, Rgn, True);
  finally
    DeleteObject(Rgn);
  end;
end;

end.

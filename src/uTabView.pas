unit uTabView;
{ Chrome 风格的 TTabView }

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.GDIPAPI, Winapi.GDIPOBJ, System.SysUtils, System.Classes, System.Math, System.StrUtils, System.Types, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls, Vcl.TabView, Vcl.ViewCtrlUtil, Vcl.GraphUtil, Vcl.Buttons, Vcl.ImgList, uTabFloat;

type
  TTabViewTab  = Vcl.TabView.TTabViewTab;
  TTabViewTabs = Vcl.TabView.TTabViewTabs;

  { 页签被拖出成为独立窗体之前触发；AAllow 置为 False 可禁止拖出 }
  TTabViewTabFloatEvent = procedure(Sender: TObject; ATab: TTabViewTab; var AAllow: Boolean) of object;

  TChromeViewButton = class(TViewControlButton)
  protected
    procedure Paint; override;
  end;

  TTabPage = class;
  TTabView = class;

  { 已拖出为独立窗体的页签记录 }
  TFloatTabInfo = record
    Form      : TTabFloatForm;
    Page      : TTabPage;
    OrigParent: TWinControl;
    OrigIndex : Integer;
    Caption   : string;
    Hint      : string;
    Tag       : Integer;
  end;

  { Chrome 风格页签控件 }
  TTabView = class(Vcl.TabView.TTabView)
  private
    FHotIndex: Integer;
    FPressedIndex: Integer;
    FDragTab: TTabViewTab;
    FDragging: Boolean;
    FDragOut: Boolean;
    FDragStartX: Integer;
    { 拖出后正在跟随鼠标移动的浮动窗体 }
    FDragForm: TTabFloatForm;
    FDragFormGrabX: Integer;
    FDragFormGrabY: Integer;
    FClosePressed: Boolean;
    FOnTabFloat: TTabViewTabFloatEvent;
    FOnTabDockBack: TNotifyEvent;
    FFloats: TArray<TFloatTabInfo>;
    procedure SetHotIndex(AValue: Integer);
    { 光标是否已经离开页签条范围（离开即视为拖出） }
    function  IsDragOutPoint(X, Y: Integer): Boolean;
    { 把页签拖出为独立窗体；返回新建的浮动窗体（未拖出返回 nil） }
    function  FloatTab(ATab: TTabViewTab; const AGrabX: Integer; const AScreenPt: TPoint): TTabFloatForm;
    { 拖出过程中让浮动窗体跟随鼠标 }
    procedure MoveDragForm(const AScreenPt: TPoint);
    { 把浮动窗体限制在所在显示器工作区内 }
    procedure ClampFloatForm(AForm: TTabFloatForm);
    { 关闭独立窗体时把页面回嵌为页签 }
    procedure DockBackFromForm(AForm: TTabFloatForm);
    function  IndexOfFloatForm(AForm: TTabFloatForm): Integer;
    procedure FloatFormClose(Sender: TObject; var Action: TCloseAction);
    procedure FloatFormResize(Sender: TObject);
    { 让页签上的内嵌模块窗口铺满页签客户区 }
    procedure FitPageModule(APage: TTabPage);
    { 把页签上的内嵌模块窗口临时挂到 AHost 上，避免页签句柄重建时连带销毁模块窗口 }
    function  ParkModuleWindow(APage: TTabPage; AHost: TWinControl): THandle;
    { 把内嵌模块窗口挂回页签并铺满客户区 }
    procedure RestoreModuleWindow(APage: TTabPage; const AModuleHandle: THandle);
  protected
    function GetButtonClass: TViewControlButtonClass; override;
    function GetTabWidth(ATab: TTabViewTab): Integer; override;
    function GetCloseButtonRect(ARect: TRect): TRect; override;
    procedure DrawBackground(ACanvas: TCanvas); override;
    procedure DrawTab(ACanvas: TCanvas; AIndex: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    { 新建一个页签，并与页签内容控件绑定；返回新建的页签 }
    function AddTabPage(APage: TControl; const ACaption: string; AImageIndex: Integer = -1): TTabViewTab;
    { 显示指定页签的内容容器，其余隐藏；ATab 为 nil 时全部隐藏 }
    procedure ShowPage(ATab: TTabViewTab);
    { 浮动为独立窗体的页签数量 }
    function FloatingCount: Integer;
    { 取指定序号的浮动页签内容容器 }
    function FloatingPage(const AIndex: Integer): TTabPage;
    { 按页签 Hint 查找浮动页签的内容容器；未找到返回 nil }
    function FindFloatingPage(const AHint: string): TTabPage;
    { 按窗口句柄查找页签内容容器（含浮动页签）；未找到返回 nil }
    function FindPageByHandle(const AHandle: THandle): TTabPage;
    { 把浮动窗体提到最前 }
    procedure ActivateFloating(APage: TTabPage);
    { 关闭所有浮动窗体并把页面放回原父控件（程序退出时调用，不再回嵌为页签） }
    procedure CloseAllFloating;
  published
    { 页签被拖出成为独立窗体之前触发 }
    property OnTabFloat: TTabViewTabFloatEvent read FOnTabFloat write FOnTabFloat;
    { 独立窗体关闭、页签回嵌到主界面之后触发 }
    property OnTabDockBack: TNotifyEvent read FOnTabDockBack write FOnTabDockBack;
  end;

  { 页签内容容器；承载 DLL / EXE 子窗体 }
  TTabPage = class(TPanel)
  private
    FTab: TTabViewTab;
    FTabView: TTabView;
    FDisabledIndex: NativeInt;
    FData: TObject;
    FImageIndex: Integer;
    function  GetImageIndex: System.UITypes.TImageIndex;
    procedure SetImageIndex(AValue: System.UITypes.TImageIndex);
  public
    constructor Create(AOwner: TComponent); override;
    property Tab: TTabViewTab read FTab write FTab;
    property TabView: TTabView read FTabView write FTabView;
    { 模块窗体句柄；-1 表示尚未加载 }
    property DisabledIndex: NativeInt read FDisabledIndex write FDisabledIndex;
    { 页签关联的数据对象（DLL 模块窗体） }
    property Data: TObject read FData write FData;
  published
    property ImageIndex: System.UITypes.TImageIndex read GetImageIndex write SetImageIndex default -1;
  end;

const
  cTabTextLeft      = 14;
  cTabIconSize      = 17;
  cTabIconGap       = 9;
  cTabTextRight     = 12;
  cTabCloseSpace    = 30;
  cTabMinWidth      = 200;
  cTabMaxWidth      = 252;

  cTitleBarHeight   = 45;
  cCaptionAreaWidth = 200;

  // Chrome dark palette. TColor is $00BBGGRR.
  CH_BG            : TColor = $0020201F; // $00242120; // #202124
  CH_BG_DEEP       : TColor = $001A1817; // #17181A
  CH_PANEL         : TColor = $00262423; // #232426
  CH_TAB_ACTIVE    : TColor = $002B2B2B; // #2B2B2B
  CH_TAB_HOVER     : TColor = $00754619; // $754619
  CH_TAB_PRESSED   : TColor = $0043403C; // #3C4043
  CH_CARD          : TColor = $002E2A29; // #292A2E
  CH_CARD_LINE     : TColor = $00423D3A; // #3A3D42
  CH_LINE          : TColor = $003B3835; // #35383B
  CH_TEXT          : TColor = $00F4F3F1; // #F1F3F4
  CH_TEXT_DIM      : TColor = $00A6A09A; // #9AA0A6
  CH_TEXT_MUTED    : TColor = $00857F7A; // #7A7F85
  CH_BLUE          : TColor = $00F8B48A; // #8AB4F8
  CH_GREEN         : TColor = $0095C981; // #81C995
  CH_YELLOW        : TColor = $0063D6FD; // #FDD663
  CH_RED           : TColor = $00828BF2; // #F28B82
  CH_WHITE         : TColor = $00FFFFFF;
  CH_CLOSE_HOVER   : TColor = $0068635F; // #5F6368
  CH_CLOSE_DOWN    : TColor = $00857F7A; // #7A7F85
  CH_STROKE        : TColor = $00514D4A; // #4A4D51
  CH_CLOSE_ICON    : TColor = $00C2BDB8; // #B8BDC2

implementation

function GPColor(Color: TColor; Alpha: Byte): ARGB;
begin
  Result := MakeColor(Alpha, GetRValue(Color), GetGValue(Color), GetBValue(Color));
end;

function BlendColor(const C1, C2: TColor; Pct: Integer): TColor;
var
  P: Integer;
begin
  P := EnsureRange(Pct, 0, 100);
  Result := TColor(RGB(
    (GetRValue(C1) * (100 - P) + GetRValue(C2) * P) div 100,
    (GetGValue(C1) * (100 - P) + GetGValue(C2) * P) div 100,
    (GetBValue(C1) * (100 - P) + GetBValue(C2) * P) div 100));
end;

procedure AddRoundRectPath(Path: TGPGraphicsPath; const R: TGPRectF; Radius: Single);
begin
  var D := Radius * 2;
  if D > R.Width then D := R.Width;
  if D > R.Height then D := R.Height;
  if D < 1 then D := 1;

  Path.StartFigure;
  Path.AddArc(R.X, R.Y, D, D, 180, 90);
  Path.AddArc(R.X + R.Width - D, R.Y, D, D, 270, 90);
  Path.AddArc(R.X + R.Width - D, R.Y + R.Height - D, D, D, 0, 90);
  Path.AddArc(R.X, R.Y + R.Height - D, D, D, 90, 90);
  Path.CloseFigure;
end;

procedure ChromeFillRoundRect(ACanvas: TCanvas; const R: TRect; Radius: Integer; Color: TColor; Alpha: Byte = 255);
var
  RF: TGPRectF;
begin
  if (R.Width <= 0) or (R.Height <= 0) then Exit;
  var G := TGPGraphics.Create(ACanvas.Handle);
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    var B := TGPSolidBrush.Create(GPColor(Color, Alpha));
    try
      var P := TGPGraphicsPath.Create;
      try
        RF.X := R.Left;
        RF.Y := R.Top;
        RF.Width := R.Width;
        RF.Height := R.Height;
        AddRoundRectPath(P, RF, Radius);
        G.FillPath(B, P);
      finally
        P.Free;
      end;
    finally
      B.Free;
    end;
  finally
    G.Free;
  end;
end;

procedure AddOutwardBottomRoundRectPath(Path: TGPGraphicsPath; const R: TGPRectF; Radius: Single);
begin
  var D := Radius * 2;
  if D > R.Width then D := R.Width;
  if D > R.Height then D := R.Height;
  if D < 1 then D := 1;
  Radius := D / 2;
  var Outset := Radius * 3 / 4;
  var Right := R.X + R.Width;
  var Bottom := R.Y + R.Height;

  Path.StartFigure;
  Path.AddArc(R.X, R.Y, D, D, 180, 90);
  Path.AddArc(Right - D, R.Y, D, D, 270, 90);
  Path.AddLine(Right, R.Y + Radius, Right, Bottom - Radius);
  Path.AddBezier(Right, Bottom - Radius, Right, Bottom - Radius / 3, Right + Outset * 2 / 3, Bottom, Right + Outset, Bottom);
  Path.AddLine(Right + Outset, Bottom, R.X - Outset, Bottom);
  Path.AddBezier(R.X - Outset, Bottom, R.X - Outset * 2 / 3, Bottom, R.X, Bottom - Radius / 3, R.X, Bottom - Radius);
  Path.AddLine(R.X, Bottom - Radius, R.X, R.Y + Radius);
  Path.CloseFigure;
end;

procedure ChromeFillOutwardBottomRoundRect(ACanvas: TCanvas; const R: TRect; Radius: Integer; Color: TColor; Alpha: Byte);
var
  RF: TGPRectF;
begin
  if (R.Width <= 0) or (R.Height <= 0) then Exit;
  var G := TGPGraphics.Create(ACanvas.Handle);
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    var B := TGPSolidBrush.Create(GPColor(Color, Alpha));
    try
      var P := TGPGraphicsPath.Create;
      try
        RF.X := R.Left;
        RF.Y := R.Top;
        RF.Width := R.Width;
        RF.Height := R.Height;
        AddOutwardBottomRoundRectPath(P, RF, Radius);
        G.FillPath(B, P);
      finally
        P.Free;
      end;
    finally
      B.Free;
    end;
  finally
    G.Free;
  end;
end;

procedure AddTopRoundRectPath(Path: TGPGraphicsPath; const R: TGPRectF; Radius: Single);
begin
  var D := Radius * 2;
  if D > R.Width then D := R.Width;
  if D > R.Height then D := R.Height;
  if D < 1 then D := 1;

  Path.StartFigure;
  Path.AddArc(R.X, R.Y, D, D, 180, 90);
  Path.AddArc(R.X + R.Width - D, R.Y, D, D, 270, 90);
  Path.AddLine(R.X + R.Width, R.Y + R.Height, R.X, R.Y + R.Height);
  Path.CloseFigure;
end;

procedure ChromeFillTopRoundRect(ACanvas: TCanvas; const R: TRect; Radius: Integer; Color: TColor; Alpha: Byte);
var
  RF: TGPRectF;
begin
  if (R.Width <= 0) or (R.Height <= 0) then Exit;
  var G := TGPGraphics.Create(ACanvas.Handle);
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    var B := TGPSolidBrush.Create(GPColor(Color, Alpha));
    try
      var P := TGPGraphicsPath.Create;
      try
        RF.X := R.Left;
        RF.Y := R.Top;
        RF.Width := R.Width;
        RF.Height := R.Height;
        AddTopRoundRectPath(P, RF, Radius);
        G.FillPath(B, P);
      finally
        P.Free;
      end;
    finally
      B.Free;
    end;
  finally
    G.Free;
  end;
end;

procedure ChromeFillCircle(ACanvas: TCanvas; const R: TRect; Color: TColor; Alpha: Byte);
begin
  if (R.Width <= 0) or (R.Height <= 0) then Exit;
  var G := TGPGraphics.Create(ACanvas.Handle);
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    var B := TGPSolidBrush.Create(GPColor(Color, Alpha));
    try
      G.FillEllipse(B, MakeRect(Single(R.Left), Single(R.Top), Single(R.Width), Single(R.Height)));
    finally
      B.Free;
    end;
  finally
    G.Free;
  end;
end;

procedure ChromeDrawCloseButton(ACanvas: TCanvas; const R: TRect; Hover, Pressed: Boolean; IconColor: TColor);
var
  B: TGPSolidBrush;
begin
  if (R.Width <= 0) or (R.Height <= 0) then Exit;

  var G := TGPGraphics.Create(ACanvas.Handle);
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    if Hover or Pressed then
    begin
      B := TGPSolidBrush.Create(GPColor(IfThen(Pressed, CH_CLOSE_DOWN, CH_CLOSE_HOVER), 255));
      try
        G.FillEllipse(B, MakeRect(Single(R.Left), Single(R.Top), Single(R.Width), Single(R.Height)));
      finally
        B.Free;
      end;
    end;

    var C := R.CenterPoint;
    var D := Max(3, R.Width div 4);
    var P := TGPPen.Create(GPColor(IconColor, 255), Max(1.2, R.Width / 12));
    try
      P.SetStartCap(LineCapRound);
      P.SetEndCap(LineCapRound);
      G.DrawLine(P, C.X - D, C.Y - D, C.X + D, C.Y + D);
      G.DrawLine(P, C.X + D, C.Y - D, C.X - D, C.Y + D);
    finally
      P.Free;
    end;
  finally
    G.Free;
  end;
end;

{ TChromeViewButton }

procedure TChromeViewButton.Paint;
begin
  var LColor := IfThen(not Enabled, CH_TEXT_MUTED, CH_TEXT);
  var R      := ClientRect;
  InflateRect(R, -1, -1);
  if MouseInControl then ChromeFillRoundRect(Canvas, R, 5, IfThen(FState in [bsDown, bsExclusive], CH_CLOSE_DOWN, CH_TAB_PRESSED),  255);

  case ButtonStyle of
    vcbsAdd:         DrawAddIcon(Canvas, ClientRect, LColor, 10, CurrentPPI);
    vcbsScrollLeft:  DrawModernArrow(Canvas, sdLeft, ClientRect, LColor, 10, CurrentPPI);
    vcbsScrollRight: DrawModernArrow(Canvas, sdRight, ClientRect, LColor, 10, CurrentPPI);
    vcbsScrollUp:    DrawModernArrow(Canvas, sdUp, ClientRect, LColor, 10, CurrentPPI);
    vcbsScrollDown:  DrawModernArrow(Canvas, sdDown, ClientRect, LColor, 10, CurrentPPI);
  else
    inherited;
  end;
end;

{ TTabView }

constructor TTabView.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHotIndex                    := -1;
  FPressedIndex                := -1;
  FDragging                    := False;
  FDragOut                     := False;
  DoubleBuffered               := True;
  ParentFont                   := False;
  Color                        := CH_BG;
  Font.Name                    := 'Microsoft YaHei UI';
  Font.Size                    := 12;
  Font.Quality                 := fqAntialiased;
  ForegroundColor              := CH_TEXT;
  TabOptions.Draggable         := True;
  TabOptions.ShowCloseButton   := True;
  TabOptions.ShowHints         := False;
  TabOptions.WordWrap          := False;
  ShowAddTabButton             := False;
  ShowTabsMenuButton           := False;
  ShowBottomLine               := False;
  BackgroundHitTestTransparent := False;
  MouseWheelScroll             := True;
  TabMinWidth                  := 200;
  TabMaxWidth                  := 252;
end;

procedure TTabView.DrawBackground(ACanvas: TCanvas);
begin
  var R := ClientRect;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := Color;
  ACanvas.FillRect(R);
end;

procedure TTabView.DrawTab(ACanvas: TCanvas; AIndex: Integer);
var
  LActive                           : Boolean;
  LFill, LTextColor, LCloseIconColor: TColor;
begin
  if (AIndex < 0) or (AIndex >= Tabs.Count) then Exit;

  var LTab := Tabs[AIndex];
  if FDragging and (FDragTab <> nil) then
    LActive := LTab = FDragTab
  else
    LActive := AIndex = TabIndex;

  var LHot     := (not LActive) and (AIndex = FHotIndex);
  var LPressed := AIndex = FPressedIndex;

  if LActive then
  begin
    LFill := CH_TAB_ACTIVE;
    if LPressed and not FClosePressed then LFill := BlendColor(CH_TAB_ACTIVE, CH_BG_DEEP, 26);
  end
  else if LPressed then
    LFill := CH_TAB_PRESSED
  else if LHot then
    LFill := CH_TAB_HOVER
  else
    LFill := Color;

  var R := LTab.BoundsRect;
  Inc(R.Left, ScaleValue(2));
  Dec(R.Right, ScaleValue(2));
  Inc(R.Top, ScaleValue(4));
  var LRadius := ScaleValue(10);

  if LActive then ChromeFillOutwardBottomRoundRect(ACanvas, R, LRadius, LFill, 255);
  if not LActive and (LHot or LPressed) then
  begin
    var HoverR := LTab.BoundsRect;
    InflateRect(HoverR, -ScaleValue(4), -ScaleValue(4));
    OffsetRect(HoverR, 0, -ScaleValue(2));
    ChromeFillRoundRect(ACanvas, HoverR, ScaleValue(8), LFill, 255);
  end;

  if LActive then
  begin
    ACanvas.Pen.Color := BlendColor(LFill, CH_WHITE, 12);
    ACanvas.Pen.Width := 1;
    ACanvas.MoveTo(R.Left + LRadius, R.Top + 1);
    ACanvas.LineTo(R.Right - LRadius, R.Top + 1);
  end
  else if not LHot then
  begin
    var LNextActive := (AIndex + 1 = TabIndex);
    var LNextHot    := (AIndex + 1 = FHotIndex);
    if (AIndex < Tabs.Count - 1) and not LNextActive and not LNextHot then
    begin
      ACanvas.Pen.Color := CH_LINE;
      ACanvas.Pen.Width := 1;
      ACanvas.MoveTo(R.Right + ScaleValue(2), R.Top + ScaleValue(12));
      ACanvas.LineTo(R.Right + ScaleValue(2), R.Bottom - ScaleValue(11));
    end;
  end;

  LTextColor := IfThen(LActive or LHot, CH_TEXT, CH_TEXT_DIM);
  ACanvas.Font.Assign(Font);
  ACanvas.Font.Color   := LTextColor;
  ACanvas.Font.Style   := [];
  ACanvas.Font.Quality := fqAntialiased;
  ACanvas.Brush.Style  := bsClear;
  SetBkMode(ACanvas.Handle, 1);

  var LContentLeft  := R.Left + ScaleValue(cTabTextLeft);
  var LContentRight := R.Right - ScaleValue(cTabCloseSpace);
  var LTextWidth    := Min(ACanvas.TextWidth(LTab.Caption), Max(0, LContentRight - LContentLeft - ScaleValue(cTabIconSize + cTabIconGap)));
  var LGroupWidth   := ScaleValue(cTabIconSize + cTabIconGap) + LTextWidth;
  var LGroupLeft    := LContentLeft + (LContentRight - LContentLeft - LGroupWidth) div 2;

  var IconR := Rect(
    LGroupLeft,
    LTab.BoundsRect.CenterPoint.Y - ScaleValue(cTabIconSize) div 2,
    LGroupLeft + ScaleValue(cTabIconSize),
    LTab.BoundsRect.CenterPoint.Y - ScaleValue(cTabIconSize) div 2 + ScaleValue(cTabIconSize));

  { 有模块图标时绘制图标，否则退回色块 + 圆点占位 }
  if (Images <> nil) and (LTab.ImageIndex >= 0) and (LTab.ImageIndex < Images.Count) then
    Images.Draw(ACanvas, IconR.Left + (IconR.Width  - Images.Width)  div 2, IconR.Top  + (IconR.Height - Images.Height) div 2, LTab.ImageIndex)
  else
  begin
    var LIconColor := CH_BLUE;
    ChromeFillRoundRect(ACanvas, IconR, ScaleValue(5), LIconColor, 255);
    var DotR := Rect(0, 0, ScaleValue(5), ScaleValue(5));
    OffsetRect(DotR, IconR.CenterPoint.X - DotR.Width div 2, IconR.CenterPoint.Y - DotR.Height div 2);
    ChromeFillCircle(ACanvas, DotR, CH_WHITE, 235);
  end;

  var TextR    := R;
  TextR.Left   := IconR.Right + ScaleValue(cTabIconGap);
  TextR.Right  := TextR.Left + LTextWidth;
  TextR.Top    := LTab.BoundsRect.Top;
  TextR.Bottom := LTab.BoundsRect.Bottom;

  var LFlags   := DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX;
  var LTextTop := (TextR.Top + TextR.Bottom - ACanvas.TextHeight(LTab.Caption)) div 2;
  TextR.Top    := LTextTop;
  TextR.Bottom := LTextTop + ACanvas.TextHeight(LTab.Caption);
  DrawText(ACanvas.Handle, PChar(LTab.Caption), Length(LTab.Caption), TextR, DrawTextBiDiModeFlags(LFlags));

  var CloseR := inherited GetCloseButtonRect(LTab.BoundsRect);
  if not CloseR.IsEmpty then
  begin
    LCloseIconColor := IfThen(LActive, CH_WHITE, CH_CLOSE_ICON);
    ChromeDrawCloseButton(ACanvas, CloseR, LTab.CloseButtonMouseIn, LTab.CloseButtonMouseDown, LCloseIconColor);
  end;
end;

function TTabView.GetButtonClass: TViewControlButtonClass;
begin
  Result := TChromeViewButton;
end;

function TTabView.GetCloseButtonRect(ARect: TRect): TRect;
begin
  Result := TRect.Empty;
  for var I := 0 to Tabs.Count - 1 do
    if (Tabs[I].BoundsRect.Left = ARect.Left) and (Tabs[I].BoundsRect.Top = ARect.Top) and (Tabs[I].BoundsRect.Right = ARect.Right) and (Tabs[I].BoundsRect.Bottom = ARect.Bottom) then
    begin
      Result := inherited GetCloseButtonRect(ARect);
      Exit;
    end;
end;

function TTabView.GetTabWidth(ATab: TTabViewTab): Integer;
begin
  Canvas.Font.Assign(Font);
  var LTextWidth := Canvas.TextWidth(ATab.Caption);
  Result := ScaleValue(cTabTextLeft + cTabIconSize + cTabIconGap) + LTextWidth + ScaleValue(cTabTextRight + cTabCloseSpace);
  Result := EnsureRange(Result, ScaleValue(cTabMinWidth), ScaleValue(cTabMaxWidth));
end;

procedure TTabView.SetHotIndex(AValue: Integer);
begin
  if FHotIndex <> AValue then
  begin
    FHotIndex := AValue;
    Invalidate;
  end;
end;

procedure TTabView.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;
  if Button <> mbLeft then Exit;

  FDragForm := nil;
  if Screen.Cursor = crDrag then Screen.Cursor := crDefault;
  FDragTab      := nil;
  FDragging     := False;
  FDragOut      := False;
  FPressedIndex := -1;
  var LTab      := TabFromPoint(Point(X, Y));
  if (LTab <> nil) and not (TabOptions.ShowCloseButton and GetCloseButtonRect(LTab.BoundsRect).Contains(Point(X, Y))) then
  begin
    FDragTab      := LTab;
    FDragStartX   := X;
    FPressedIndex := LTab.Index;
  end;
end;

{ 光标是否已经离开页签条范围（离开即视为拖出） }
function TTabView.IsDragOutPoint(X, Y: Integer): Boolean;
begin
  var LMargin := ScaleValue(4);
  Result := (Y > Height + LMargin) or (Y < -LMargin) or (X < -LMargin) or (X > Width + LMargin);
end;

procedure TTabView.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  { 已拖出为浮动窗体：窗体跟随鼠标移动 }
  if FDragForm <> nil then
  begin
    if ssLeft in Shift then MoveDragForm(ClientToScreen(Point(X, Y)));
    Exit;
  end;

  if not (ssLeft in Shift) or (FDragTab = nil) then
  begin
    if Screen.Cursor = crDrag then Screen.Cursor := crDefault;
    inherited;
    SetHotIndex(TabIndexFromPoint(Point(X, Y)));
    Exit;
  end;

  { 拖出页签条范围后不再交给父类做页签内重排，避免拖着页签往外走时页签还在来回换位 }
  var LOut := FDragging and IsDragOutPoint(X, Y);
  FDragOut := LOut;
  if not FDragOut then inherited;

  if not FDragging and TabOptions.Draggable and ((Abs(X - FDragStartX) > ScaleValue(5)) or IsDragOutPoint(X, Y)) then
  begin
    FDragging := True;
    if IsDragOutPoint(X, Y) then FDragOut := True;
    Invalidate;
  end;
  { 拖拽过程中光标切换为拖拽样式 }
  if FDragging and (Screen.Cursor <> crDrag) then Screen.Cursor := crDrag;

  { 光标离开页签条：立即浮动为独立窗体，之后带着窗体跟随鼠标 }
  if FDragging and FDragOut and (FDragTab <> nil) then
  begin
    var LTab   := FDragTab;
    var LGrabX := FDragStartX - LTab.BoundsRect.Left;
    FDragTab      := nil;
    FDragging     := False;
    FDragOut      := False;
    FPressedIndex := -1;
    FloatTab(LTab, LGrabX, ClientToScreen(Point(X, Y)));
    Invalidate;
    Exit;
  end;

  if not FDragOut then SetHotIndex(TabIndexFromPoint(Point(X, Y)));
end;

procedure TTabView.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  { 正在拖出的浮动窗体：松开鼠标即落位 }
  if (FDragForm <> nil) and (Button = mbLeft) then
  begin
    var LForm := FDragForm;
    FDragForm := nil;
    if Screen.Cursor = crDrag then Screen.Cursor := crDefault;
    ClampFloatForm(LForm);
    inherited;
    Exit;
  end;

  var LWasDragging := (Button = mbLeft) and FDragging;
  var LDragTab     := FDragTab;
  if Screen.Cursor = crDrag then Screen.Cursor := crDefault;
  inherited;

  if LWasDragging and (LDragTab <> nil) and (LDragTab.Index >= 0) and (LDragTab.Index < Tabs.Count) and (Tabs[LDragTab.Index] = LDragTab) then
  begin
    var LIndex := LDragTab.Index;
    TabIndex   := -1;
    TabIndex   := LIndex;
  end;

  if Button = mbLeft then
  begin
    FDragTab      := nil;
    FDragging     := False;
    FDragOut      := False;
    FPressedIndex := -1;
    Invalidate;
  end;
end;

procedure TTabView.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  SetHotIndex(-1);
end;

function TTabView.AddTabPage(APage: TControl; const ACaption: string; AImageIndex: Integer): TTabViewTab;
begin
  AddTab;
  Result            := Tabs[Tabs.Count - 1];
  Result.Caption    := ACaption;
  Result.ImageIndex := AImageIndex;
  if APage <> nil then
  begin
    Result.Control := APage;
    Result.Hint    := APage.Hint;
    Result.Tag     := Integer(APage.Tag);
    if APage is TTabPage then
    begin
      TTabPage(APage).Tab        := Result;
      TTabPage(APage).TabView    := Self;
      TTabPage(APage).FImageIndex := AImageIndex;
    end;
  end;
  TabIndex := -1;
  TabIndex := Result.Index;
end;

procedure TTabView.ShowPage(ATab: TTabViewTab);
begin
  for var I := 0 to Tabs.Count - 1 do
    if Tabs[I].Control <> nil then Tabs[I].Control.Visible := Tabs[I] = ATab;
  if (ATab <> nil) and (ATab.Control <> nil) then ATab.Control.BringToFront;
end;

destructor TTabView.Destroy;
begin
  CloseAllFloating;
  inherited;
end;

{ 把页签拖出为独立窗体：页面容器挂到浮动窗体，页签从页签条移除 }
function TTabView.FloatTab(ATab: TTabViewTab; const AGrabX: Integer; const AScreenPt: TPoint): TTabFloatForm;
var
  LAllow: Boolean;
begin
  Result := nil;
  if ATab = nil then Exit;
  if not (ATab.Control is TTabPage) then Exit;

  LAllow := True;
  if Assigned(FOnTabFloat) then FOnTabFloat(Self, ATab, LAllow);
  if not LAllow then Exit;

  var LPage    := TTabPage(ATab.Control);
  var LOrigP   := LPage.Parent;
  var LIndex   := ATab.Index;
  var LCaption := ATab.Caption;
  var LHint    := ATab.Hint;
  var LTag     := ATab.Tag;

  { 按光标所在显示器的工作区确定浮动窗体的大小与位置 }
  var LCursor := AScreenPt;
  var LWork   := Screen.MonitorFromPoint(LCursor, mdNearest).WorkAreaRect;
  var LClientW := Min(Max(LPage.Width,  ScaleValue(480)), Max(ScaleValue(320), LWork.Width  - 80));
  var LClientH := Min(Max(LPage.Height, ScaleValue(320)), Max(ScaleValue(240), LWork.Height - 80));

  var LForm := TTabFloatForm.Create(nil);
  try
    LForm.Caption      := LCaption;
    LForm.Color        := CH_TAB_ACTIVE;
    LForm.OnClose      := FloatFormClose;
    LForm.OnPageResize := FloatFormResize;
    LForm.Left         := LCursor.X - EnsureRange(AGrabX, 0, LClientW);
    LForm.Top          := LCursor.Y - ScaleValue(16);
    LForm.HandleNeeded;

    { 页签改父控件时 VCL 会销毁并重建页签窗口句柄，挂在页签下的模块窗口会跟着被销毁；
      先把模块窗口临时挂到（尚未显示的）浮动窗体上，等页签句柄重建后再挂回去 }
    var LModuleHandle := ParkModuleWindow(LPage, LForm);

    { 页面容器挂到浮动窗体 }
    LPage.Tab  := nil;
    LForm.Page := LPage;

    { 先按实际边框把客户区调好，再把窗口挪回工作区内 }
    LForm.ClientWidth  := LClientW;
    LForm.ClientHeight := LClientH;
    LForm.Left         := EnsureRange(LForm.Left, LWork.Left, Max(LWork.Left, LWork.Right  - LForm.Width));
    LForm.Top          := EnsureRange(LForm.Top,  LWork.Top,  Max(LWork.Top,  LWork.Bottom - LForm.Height));

    { 模块窗口挂回页签的新句柄并铺满客户区，然后整体显示 }
    RestoreModuleWindow(LPage, LModuleHandle);
    LForm.Show;

    { 显示浮动窗体后继续由页签控件捕获鼠标，保证后续鼠标移动仍能带动窗体 }
    if GetCapture <> Handle then Winapi.Windows.SetCapture(Handle);

    { 从页签条移除页签 }
    Tabs.Delete(LIndex);
    { 激活相邻页签；没有页签时通知宿主显示欢迎页 }
    TabIndex := -1;
    if Tabs.Count > 0 then TabIndex := EnsureRange(LIndex, 0, Tabs.Count - 1)
    else if Assigned(OnChangeTab) then OnChangeTab(Self);

    FitPageModule(LPage);

    var LInfo: TFloatTabInfo;
    LInfo.Form       := LForm;
    LInfo.Page       := LPage;
    LInfo.OrigParent := LOrigP;
    LInfo.OrigIndex  := LIndex;
    LInfo.Caption    := LCaption;
    LInfo.Hint       := LHint;
    LInfo.Tag        := LTag;
    SetLength(FFloats, Length(FFloats) + 1);
    FFloats[High(FFloats)] := LInfo;

    { 记录抓取点相对窗体左上角的偏移，拖拽过程中按鼠标位置移动窗体 }
    FDragForm      := LForm;
    FDragFormGrabX := EnsureRange(LCursor.X - LForm.Left, 0, LForm.Width);
    FDragFormGrabY := EnsureRange(LCursor.Y - LForm.Top,  0, LForm.Height);
    Result := LForm;
  except
    FDragForm          := nil;
    LForm.OnClose      := nil;
    LForm.OnPageResize := nil;
    LForm.Free;
    raise;
  end;
end;

{ 拖出过程中让浮动窗体跟随鼠标 }
procedure TTabView.MoveDragForm(const AScreenPt: TPoint);
begin
  if FDragForm = nil then Exit;
  FDragForm.Left := AScreenPt.X - FDragFormGrabX;
  FDragForm.Top  := AScreenPt.Y - FDragFormGrabY;
  if Screen.Cursor <> crDrag then Screen.Cursor := crDrag;
end;

{ 把浮动窗体限制在所在显示器工作区内 }
procedure TTabView.ClampFloatForm(AForm: TTabFloatForm);
begin
  if AForm = nil then Exit;
  var LWork := Screen.MonitorFromRect(AForm.BoundsRect, mdNearest).WorkAreaRect;
  AForm.Left := EnsureRange(AForm.Left, LWork.Left, Max(LWork.Left, LWork.Right  - AForm.Width));
  AForm.Top  := EnsureRange(AForm.Top,  LWork.Top,  Max(LWork.Top,  LWork.Bottom - AForm.Height));
end;

function TTabView.IndexOfFloatForm(AForm: TTabFloatForm): Integer;
begin
  Result := -1;
  for var I := 0 to High(FFloats) do
    if FFloats[I].Form = AForm then Exit(I);
end;

{ 独立窗体被关闭：把页面回嵌到主界面，恢复为页签 }
procedure TTabView.DockBackFromForm(AForm: TTabFloatForm);
begin
  var LIndex := IndexOfFloatForm(AForm);
  if LIndex < 0 then Exit;

  var LInfo := FFloats[LIndex];
  Delete(FFloats, LIndex, 1);
  if FDragForm = AForm then FDragForm := nil;

  AForm.OnClose      := nil;
  AForm.OnPageResize := nil;
  AForm.Hide;

  { 页签改父控件时 VCL 会销毁并重建页签窗口句柄，先把模块窗口临时挂到隐藏的浮动窗体上 }
  var LModuleHandle := ParkModuleWindow(LInfo.Page, AForm);

  { 页面放回原来的父控件，再恢复为页签 }
  LInfo.Page.Parent  := LInfo.OrigParent;
  LInfo.Page.Align   := alClient;
  LInfo.Page.Visible := True;

  { 模块窗口挂回页签的新句柄并铺满客户区 }
  RestoreModuleWindow(LInfo.Page, LModuleHandle);

  var LTab := AddTabPage(LInfo.Page, LInfo.Caption, LInfo.Page.ImageIndex);
  LTab.Hint := LInfo.Hint;
  LTab.Tag  := LInfo.Tag;
  if (LInfo.OrigIndex >= 0) and (LInfo.OrigIndex < Tabs.Count) then LTab.Index := LInfo.OrigIndex;

  TabIndex := -1;
  TabIndex := LTab.Index;
  FitPageModule(LInfo.Page);

  { 回到主程序界面：把主窗体提到最前 }
  if (Application.MainForm <> nil) and (Application.MainForm <> AForm) then
  begin
    if not Application.MainForm.Visible then Application.MainForm.Show;
    if IsIconic(Application.MainForm.Handle) then ShowWindow(Application.MainForm.Handle, SW_RESTORE);
    SetForegroundWindow(Application.MainForm.Handle);
  end;

  if Assigned(FOnTabDockBack) then FOnTabDockBack(Self);
end;

procedure TTabView.FloatFormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
  if Sender is TTabFloatForm then DockBackFromForm(TTabFloatForm(Sender));
end;

procedure TTabView.FloatFormResize(Sender: TObject);
begin
  if not (Sender is TTabFloatForm) then Exit;
  var LPage := TTabFloatForm(Sender).Page;
  if LPage is TTabPage then FitPageModule(TTabPage(LPage));
end;

{ 让页签上的内嵌模块窗口铺满页签客户区 }
procedure TTabView.FitPageModule(APage: TTabPage);
begin
  if APage = nil then Exit;
  var LHandle := APage.DisabledIndex;
  if (LHandle = -1) or (not IsWindow(LHandle)) then Exit;
  { 只同步真正挂在本页签上的窗口；嵌入失败时窗口会作为独立窗口运行，不能按页签尺寸去挪它 }
  if GetAncestor(LHandle, GA_PARENT) <> APage.Handle then Exit;
  if (APage.ClientWidth <= 0) or (APage.ClientHeight <= 0) then Exit;
  SetWindowPos(LHandle, 0, 0, 0, APage.ClientWidth, APage.ClientHeight, SWP_NOZORDER or SWP_NOACTIVATE);
end;

{ 把页签上的内嵌模块窗口临时挂到 AHost 上：页签重设父控件时 VCL 会销毁并重建页签窗口句柄，
  挂在页签下的模块窗口会跟着被销毁，先移出来就能保住模块内容；返回被移走的窗口句柄 }
function TTabView.ParkModuleWindow(APage: TTabPage; AHost: TWinControl): THandle;
begin
  Result := 0;
  if (APage = nil) or (AHost = nil) then Exit;
  var LHandle := APage.DisabledIndex;
  if (LHandle = -1) or (not IsWindow(LHandle)) then Exit;
  { 只处理真正挂在本页签上的窗口；嵌入失败的独立窗口不能动 }
  if GetAncestor(LHandle, GA_PARENT) <> APage.Handle then Exit;
  if Winapi.Windows.SetParent(LHandle, AHost.Handle) <> 0 then Result := LHandle;
end;

{ 把内嵌模块窗口挂回页签的新窗口句柄，并铺满页签客户区 }
procedure TTabView.RestoreModuleWindow(APage: TTabPage; const AModuleHandle: THandle);
begin
  if (APage = nil) or (AModuleHandle = 0) then Exit;
  if not IsWindow(AModuleHandle) then Exit;
  Winapi.Windows.SetParent(AModuleHandle, APage.Handle);
  FitPageModule(APage);
end;

function TTabView.FloatingCount: Integer;
begin
  Result := Length(FFloats);
end;

function TTabView.FloatingPage(const AIndex: Integer): TTabPage;
begin
  Result := nil;
  if (AIndex >= 0) and (AIndex < Length(FFloats)) then Result := FFloats[AIndex].Page;
end;

function TTabView.FindFloatingPage(const AHint: string): TTabPage;
begin
  Result := nil;
  for var I := 0 to High(FFloats) do
    if SameText(FFloats[I].Page.Hint, AHint) then Exit(FFloats[I].Page);
end;

function TTabView.FindPageByHandle(const AHandle: THandle): TTabPage;
begin
  Result := nil;
  if AHandle = 0 then Exit;
  for var I := 0 to Tabs.Count - 1 do
  begin
    var LControl := Tabs[I].Control;
    if (LControl is TTabPage) and TTabPage(LControl).HandleAllocated and (TTabPage(LControl).Handle = AHandle) then Exit(TTabPage(LControl));
  end;
  for var I := 0 to High(FFloats) do
    if FFloats[I].Page.HandleAllocated and (FFloats[I].Page.Handle = AHandle) then Exit(FFloats[I].Page);
end;

procedure TTabView.ActivateFloating(APage: TTabPage);
begin
  for var I := 0 to High(FFloats) do
    if FFloats[I].Page = APage then
    begin
      var LForm := FFloats[I].Form;
      if IsIconic(LForm.Handle) then ShowWindow(LForm.Handle, SW_RESTORE);
      LForm.Show;
      SetForegroundWindow(LForm.Handle);
      Exit;
    end;
end;

procedure TTabView.CloseAllFloating;
begin
  while Length(FFloats) > 0 do
  begin
    var LInfo := FFloats[High(FFloats)];
    Delete(FFloats, High(FFloats), 1);

    LInfo.Form.OnClose      := nil;
    LInfo.Form.OnPageResize := nil;
    LInfo.Form.Hide;

    { 先把模块窗口临时挂到浮动窗体上，避免页签句柄重建时被销毁 }
    var LModuleHandle := ParkModuleWindow(LInfo.Page, LInfo.Form);

    { 页面先放回原父控件，避免随浮动窗体一起销毁窗口句柄 }
    LInfo.Page.Parent := LInfo.OrigParent;
    LInfo.Page.Align  := alClient;
    RestoreModuleWindow(LInfo.Page, LModuleHandle);

    if FDragForm = LInfo.Form then FDragForm := nil;
    LInfo.Form.Free;
  end;
end;

{ TTabPage }

constructor TTabPage.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FDisabledIndex   := -1;
  FImageIndex      := -1;
  Align            := alClient;
  BevelOuter       := bvNone;
  ShowCaption      := False;
  ParentBackground := False;
  ParentColor      := False;
  Color            := CH_TAB_ACTIVE;
  Visible          := False;
end;

function TTabPage.GetImageIndex: System.UITypes.TImageIndex;
begin
  { FTab 在页签拖出为独立窗体期间为 nil，不能直接用 IfThen（会同时求值 FTab.ImageIndex） }
  if FTab <> nil then Result := FTab.ImageIndex else Result := FImageIndex;
end;

procedure TTabPage.SetImageIndex(AValue: System.UITypes.TImageIndex);
begin
  FImageIndex := AValue;
  if FTab <> nil then FTab.ImageIndex := AValue;
end;

end.

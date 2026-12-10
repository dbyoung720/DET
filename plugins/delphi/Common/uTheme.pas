unit uTheme;

// Appearance of the ActionManager menu.
//
// The menu is built from actMain: TActionManager.  The bar itself is a
// TActionMainMenuBar and every drop down is a TActionPopupMenu that the
// manager creates on its own - there is no TMainMenu anywhere.  That is what
// makes the font, the colours, the spacing and the icons adjustable: the
// manager asks a TActionBarStyle which control class and which colour map to
// use for every entry, and the classes below answer.
//
// One place decides the whole look: the DxvpMenuTheme instance at the bottom
// of this unit.  The painter reads its metrics and colours, the colour map is
// built from it, and DxvpApplyBarFont pushes the font into the bars.
//
// The icon column is the left most part of a drop down entry.  Its width and
// height come from a TVirtualImageList, and its height also decides how tall a
// row becomes, so swapping the image list is all it takes to resize the menu.
// An entry that carries an icon and is checked keeps the icon and is marked
// with a thin accent bar on the left edge instead of a check mark, so the two
// never compete for the same place.

interface

uses WinApi.Windows, WinApi.Messages, System.SysUtils, System.Classes, System.Types, System.UITypes, System.Math,
     Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Menus, Vcl.ImgList, Vcl.ActnMan, Vcl.ActnMenus, Vcl.ActnCtrls, Vcl.StdActnMenus;

const
  { The palette of the application.  A dark grey that matches the window
    frame, with a single orange accent. }
  CLR_BACKGROUND = $00282828;
  CLR_PANEL      = $00202021;
  CLR_FOREGROUND = $00E8E8E8;
  { A TColor holds $00BBGGRR, so this is RGB(240, 140, 60). }
  CLR_ACCENT = $003C8CF0;
  { The hairline that separates a panel from the frame of the window.  It is
    only a step or two above the panel colour on purpose: it has to be seen as
    the edge of the window, not as a strip of its own. }
  CLR_BORDER = $002B2B2B;

  { The rail of the seek bar: a step above the panel so that it reads as a
    groove, and far below the foreground so that it stays quiet. }
  CLR_TRACK = $00343434;

  { Menu specific. }
  CLR_MENU_BACK      = $002B2B2B;
  CLR_MENU_BAR       = $002B2B2B;
  CLR_MENU_BORDER    = $003D3D3D;
  CLR_MENU_HOT       = $003F3F3F;
  CLR_MENU_BAR_HOT   = $003D3D3D;
  CLR_MENU_TEXT      = $00E9E9E9;
  CLR_MENU_TEXT_HOT  = $00FFFFFF;
  CLR_MENU_DISABLED  = $00848484;
  CLR_MENU_ACCEL     = $00A8A8A8;
  CLR_MENU_SEPARATOR = $003E3E3E;

type
  TDXVPMenuTheme = class;

  { Every metric and every colour of the menu.  The values are pixels at 96 DPI
    and get scaled to the DPI the control is painted on. }
  TDXVPMenuTheme = class(TPersistent)
  private
    FFontName       : string;
    FFontSize       : Integer;
    FImages         : TCustomImageList;
    FIconWidth      : Integer;
    FIconHeight     : Integer;
    FGutter         : Integer;
    FTextGap        : Integer;
    FRightPad       : Integer;
    FBarPad         : Integer;
    FItemPadY       : Integer;
    FBarPadY        : Integer;
    FSeparatorHeight: Integer;
    FArrowWidth     : Integer;
    FShortCutGap    : Integer;
    FItemHeight     : Integer;
    FBarHeight      : Integer;
    FAccentWidth    : Integer;
    FBackColor      : TColor;
    FBarColor       : TColor;
    FHotColor       : TColor;
    FBarHotColor    : TColor;
    FTextColor      : TColor;
    FHotTextColor   : TColor;
    FDisabledColor  : TColor;
    FAccelColor     : TColor;
    FSeparatorColor : TColor;
    FAccentColor    : TColor;
    FBorderColor    : TColor;
    procedure SetImages(const Value: TCustomImageList);
  public
    constructor Create;

    function Scale(AValue, APPI: Integer): Integer;
    { Width and height of the icon column.  The image list wins; the fixed
      size is only used while none is assigned. }
    function IconWidthOf(APPI: Integer): Integer;
    function IconHeightOf(APPI: Integer): Integer;
    { Height of one drop down row.  Zero in ItemHeight means "derive it from
      the icons", which is what makes the image list the authority. }
    function RowHeightOf(APPI, ATextHeight: Integer): Integer;
    { Height of the menu bar, derived from the height of the caption. }
    function BarHeightOf(APPI, ATextHeight: Integer): Integer;
  public
    property FontName       : string read FFontName write FFontName;
    property FontSize       : Integer read FFontSize write FFontSize;
    property Images         : TCustomImageList read FImages write SetImages;
    property IconWidth      : Integer read FIconWidth write FIconWidth;
    property IconHeight     : Integer read FIconHeight write FIconHeight;
    property Gutter         : Integer read FGutter write FGutter;
    property TextGap        : Integer read FTextGap write FTextGap;
    property RightPad       : Integer read FRightPad write FRightPad;
    property BarPad         : Integer read FBarPad write FBarPad;
    property ItemPadY       : Integer read FItemPadY write FItemPadY;
    property BarPadY        : Integer read FBarPadY write FBarPadY;
    property SeparatorHeight: Integer read FSeparatorHeight write FSeparatorHeight;
    property ArrowWidth     : Integer read FArrowWidth write FArrowWidth;
    property ShortCutGap    : Integer read FShortCutGap write FShortCutGap;
    property ItemHeight     : Integer read FItemHeight write FItemHeight;
    property BarHeight      : Integer read FBarHeight write FBarHeight;
    property AccentWidth    : Integer read FAccentWidth write FAccentWidth;
    property BackColor      : TColor read FBackColor write FBackColor;
    property BarColor       : TColor read FBarColor write FBarColor;
    property HotColor       : TColor read FHotColor write FHotColor;
    property BarHotColor    : TColor read FBarHotColor write FBarHotColor;
    property TextColor      : TColor read FTextColor write FTextColor;
    property HotTextColor   : TColor read FHotTextColor write FHotTextColor;
    property DisabledColor  : TColor read FDisabledColor write FDisabledColor;
    property AccelColor     : TColor read FAccelColor write FAccelColor;
    property SeparatorColor : TColor read FSeparatorColor write FSeparatorColor;
    property AccentColor    : TColor read FAccentColor write FAccentColor;
    property BorderColor    : TColor read FBorderColor write FBorderColor;
  end;

  { The colour map of the bars.  The manager creates one per bar through the
    style, so the framework - the pop up frame, the drop shadow, the design
    focus - uses the same palette as the painter. }
  TDXVPColorMap = class(TCustomActionBarColorMap)
  public
    constructor Create(AOwner: TComponent); override;
  published
    { The framework asks a colour map for these four and the base class only
      keeps them public, so a form that carries them cannot be read at all -
      the loader dies with "property does not exist".  The IDE writes them
      into a form as soon as its colour map editor is used, which is what an
      older form of this project already did, so they are published here: an
      old form then loads, and the values are harmless because the bar throws
      this map away in FormCreate and asks for a fresh one built from the
      theme. }
    property BtnSelectedFont;
    property DisabledFontColor;
    property HighlightColor;
    property UnusedColor;
  end;

  { One entry of a drop down. }
  TDXVPMenuItem = class(TCustomMenuItem)
  public
    procedure CalcBounds; override;
  protected
    procedure Paint; override;
    { The base class draws the parts separately; this one paints the whole
      row itself, so every one of these becomes a no-op. }
    procedure DrawBackground(var PaintRect: TRect); override;
    procedure DrawText(var ARect: TRect; var Flags: Cardinal; Text: string); override;
    procedure DrawSeparator(const Offset: Integer); override;
    procedure DrawGlyph(const Location: TPoint); override;
    procedure DrawLargeGlyph(Location: TPoint); override;
    procedure DrawSubMenuGlyph; override;
    procedure DrawUnusedEdges; override;
    procedure DrawEdge(Edges: TMenuEdges); override;
  end;

  { One entry of the menu bar itself. }
  TDXVPMenuButton = class(TCustomMenuButton)
  public
    procedure CalcBounds; override;
  protected
    procedure Paint; override;
    procedure DrawBackground(var PaintRect: TRect); override;
    procedure DrawText(var ARect: TRect; var Flags: Cardinal; Text: string); override;
    procedure DrawFrame(ARect: TRect; Down: Boolean); override;
    procedure DrawLargeGlyph(Location: TPoint); override;
  end;

  { The drop down window.  It has no non client frame of its own, so the one
    pixel outline is painted into the client area, in the margin the items leave
    free. }
  TDXVPMenuPopup = class(TStandardMenuPopup)
  protected
    procedure DrawBackground; override;
    { The window has no non client area; whatever the base class would paint
      there would land on top of the items. }
    procedure NCPaint(DC: HDC); override;
  public
    { The pop up is created by the menu bar, not by the form, so it has to
      pick up the font of the theme itself - before the first item is built,
      otherwise every row is measured with the wrong metrics. }
    function CreateControl(AnItem: TActionClientItem): TCustomActionControl; override;
  end;

  { The style the action manager asks for everything it needs. }
  TDXVPActionBarStyle = class(TActionBarStyleEx)
  public
    function GetColorMapClass(ActionBar: TCustomActionBar): TCustomColorMapClass; override;
    function GetControlClass(ActionBar: TCustomActionBar; AnItem: TActionClientItem): TCustomActionControlClass; override;
    function GetPopupClass(ActionBar: TCustomActionBar): TCustomPopupClass; override;
    function GetAddRemoveItemClass(ActionBar: TCustomActionBar): TCustomAddRemoveItemClass; override;
    function GetScrollBtnClass(ActionBar: TCustomActionBar): TCustomToolScrollBtnClass; override;
    function GetStyleName: string; override;
  end;

var
  { The single place the menu appearance is tuned in. }
  DxvpMenuTheme: TDXVPMenuTheme;
  { The style that has to be selected on the action manager: the manager then
    builds the bars, the pop ups and the colour maps from the classes above.
    Until it is assigned the manager keeps using the platform default. }
  DxvpMenuStyle: TDXVPActionBarStyle;

  { Pushes the font of the theme into a bar.  Called before the bar is linked
    to its client items, so the controls are measured with the right metrics
    from the start. }
procedure DxvpApplyBarFont(ABar: TCustomActionBar);

{ A context menu cannot be a pop up bar of the action manager: the framework
  lays a pop up bar out the way it lays out a tool bar - one row, one row high,
  entries side by side - which is what made the right click menu horizontal.
  The context menu is an ordinary TPopupMenu instead, and these two routines
  paint its rows with the colours and the metrics of the theme, so that it is
  hard to tell apart from a drop down of the menu bar. }
procedure DxvpMeasureMenuItem(ACanvas: TCanvas; AItem: TMenuItem; var AWidth, AHeight: Integer);
procedure DxvpDrawMenuItem(ACanvas: TCanvas; const ARect: TRect; AItem: TMenuItem; ASelected: Boolean);

{ The pop up menu window paints the border and the margins the items leave
  free in the colours of the current visual style, which puts a light outline
  around a dark menu.  Giving the menu the background brush of the theme
  paints all of that dark too.  Call it whenever the menu is about to be shown,
  because the brush is attached to the menu handle. }
procedure DxvpDarkenMenu(AMenu: HMENU);

implementation

{ ------------------------------------------------------------------ }
{ TDXVPMenuTheme }
{ ------------------------------------------------------------------ }

constructor TDXVPMenuTheme.Create;
begin
  inherited Create;
  FFontName := 'Microsoft YaHei UI';
  FFontSize := 12;
  FImages   := nil;
  { Used only while no image list is assigned. }
  FIconWidth       := 18;
  FIconHeight      := 18;
  FGutter          := 8;
  FTextGap         := 10;
  FRightPad        := 14;
  FBarPad          := 12;
  FItemPadY        := 5;
  FBarPadY         := 7;
  FSeparatorHeight := 9;
  FArrowWidth      := 12;
  FShortCutGap     := 16;
  { Zero means "derive it": the row from the icon list, the bar from the
    caption. }
  FItemHeight  := 0;
  FBarHeight   := 0;
  FAccentWidth := 3;

  FBackColor      := CLR_MENU_BACK;
  FBarColor       := CLR_MENU_BAR;
  FHotColor       := CLR_MENU_HOT;
  FBarHotColor    := CLR_MENU_BAR_HOT;
  FTextColor      := CLR_MENU_TEXT;
  FHotTextColor   := CLR_MENU_TEXT_HOT;
  FDisabledColor  := CLR_MENU_DISABLED;
  FAccelColor     := CLR_MENU_ACCEL;
  FSeparatorColor := CLR_MENU_SEPARATOR;
  FAccentColor    := CLR_ACCENT;
  FBorderColor    := CLR_MENU_BORDER;
end;

procedure TDXVPMenuTheme.SetImages(const Value: TCustomImageList);
begin
  FImages := Value;
end;

function TDXVPMenuTheme.Scale(AValue, APPI: Integer): Integer;
begin
  if APPI <= 0 then
    APPI := 96;
  Result := MulDiv(AValue, APPI, 96);
end;

function TDXVPMenuTheme.IconWidthOf(APPI: Integer): Integer;
begin
  if FImages <> nil then
    Result := FImages.Width
  else
    Result := Scale(FIconWidth, APPI);
end;

function TDXVPMenuTheme.IconHeightOf(APPI: Integer): Integer;
begin
  if FImages <> nil then
    Result := FImages.Height
  else
    Result := Scale(FIconHeight, APPI);
end;

function TDXVPMenuTheme.RowHeightOf(APPI, ATextHeight: Integer): Integer;
var
  ContentH: Integer;
begin
  if FItemHeight > 0 then
    Result := Scale(FItemHeight, APPI)
  else
  begin
    { The virtual image list still owns the row height while its icons are
      the taller of the two; if the caption grows past it (larger font) the
      row follows the caption so nothing is clipped. }
    ContentH := Max(IconHeightOf(APPI), ATextHeight);
    Result   := ContentH + 2 * Scale(FItemPadY, APPI);
  end;
end;

function TDXVPMenuTheme.BarHeightOf(APPI, ATextHeight: Integer): Integer;
begin
  if FBarHeight > 0 then
    Result := Scale(FBarHeight, APPI)
  else
    Result := ATextHeight + 2 * Scale(FBarPadY, APPI);
end;

{ ------------------------------------------------------------------ }
{ TDXVPColorMap }
{ ------------------------------------------------------------------ }

constructor TDXVPColorMap.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  { The painter does not read these, it reads the theme; the framework does,
    and it has to end up with the same palette. }
  Color                 := DxvpMenuTheme.BackColor;
  MenuColor             := DxvpMenuTheme.BackColor;
  FontColor             := DxvpMenuTheme.TextColor;
  HotColor              := DxvpMenuTheme.HotColor;
  HotFontColor          := DxvpMenuTheme.HotTextColor;
  SelectedColor         := DxvpMenuTheme.HotColor;
  SelectedFontColor     := DxvpMenuTheme.HotTextColor;
  DisabledColor         := DxvpMenuTheme.BackColor;
  DisabledFontShadow    := DxvpMenuTheme.BackColor;
  HighlightColor        := DxvpMenuTheme.AccentColor;
  BtnFrameColor         := DxvpMenuTheme.BorderColor;
  BtnSelectedColor      := DxvpMenuTheme.HotColor;
  BtnSelectedFont       := DxvpMenuTheme.HotTextColor;
  ShadowColor           := DxvpMenuTheme.SeparatorColor;
  UnusedColor           := DxvpMenuTheme.SeparatorColor;
  DesignFocus           := DxvpMenuTheme.AccentColor;
  FrameTopLeftOuter     := DxvpMenuTheme.BorderColor;
  FrameTopLeftInner     := DxvpMenuTheme.BorderColor;
  FrameBottomRightOuter := DxvpMenuTheme.BorderColor;
  FrameBottomRightInner := DxvpMenuTheme.BorderColor;
end;

{ ------------------------------------------------------------------ }
{ Shared painting }
{ ------------------------------------------------------------------ }

{ The DPI of the monitor the control sits on.  The application is system DPI
  aware, so the screen value is the right one for every window. }
function DxvpPPI: Integer;
begin
  Result := Screen.PixelsPerInch;
  if Result <= 0 then
    Result := 96;
end;

procedure DxvpFill(ACanvas: TCanvas; const ARect: TRect; AColor: TColor);
begin
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := AColor;
  ACanvas.FillRect(ARect);
end;

{ A tick in the icon column, for an entry that is checked and has no icon. }
procedure DxvpDrawCheck(ACanvas: TCanvas; const ARect: TRect; AWidth: Integer);
var
  P           : array [0 .. 2] of TPoint;
  L, T, RW, RH: Integer;
begin
  L                   := ARect.Left;
  T                   := ARect.Top;
  RW                  := ARect.Right - ARect.Left;
  RH                  := ARect.Bottom - ARect.Top;
  P[0]                := Point(L + RW * 18 div 100, T + RH * 52 div 100);
  P[1]                := Point(L + RW * 41 div 100, T + RH * 74 div 100);
  P[2]                := Point(L + RW * 82 div 100, T + RH * 26 div 100);
  ACanvas.Brush.Style := bsClear;
  ACanvas.Pen.Style   := psSolid;
  ACanvas.Pen.Color   := DxvpMenuTheme.AccentColor;
  ACanvas.Pen.Width   := Max(1, AWidth);
  ACanvas.Polyline(P);
end;

{ The thin accent bar that marks a checked entry which also carries an
  icon. }
procedure DxvpDrawAccentBar(ACanvas: TCanvas; const ARect: TRect; APPI: Integer);
var
  R     : TRect;
  W, Pad: Integer;
begin
  W                 := Max(2, DxvpMenuTheme.Scale(DxvpMenuTheme.AccentWidth, APPI));
  Pad               := DxvpMenuTheme.Scale(4, APPI);
  R                 := Rect(ARect.Left + DxvpMenuTheme.Scale(1, APPI), ARect.Top + Pad, ARect.Left + DxvpMenuTheme.Scale(1, APPI) + W, ARect.Bottom - Pad);
  ACanvas.Pen.Style := psClear;
  DxvpFill(ACanvas, R, DxvpMenuTheme.AccentColor);
end;

{ The little triangle that says "this entry opens another menu". }
procedure DxvpDrawArrow(ACanvas: TCanvas; ACx, ACy, ASize: Integer);
var
  P: array [0 .. 2] of TPoint;
begin
  P[0]                := Point(ACx - ASize, ACy - ASize);
  P[1]                := Point(ACx, ACy);
  P[2]                := Point(ACx - ASize, ACy + ASize);
  ACanvas.Pen.Style   := psClear;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := DxvpMenuTheme.AccelColor;
  ACanvas.Polygon(P);
end;

{ ------------------------------------------------------------------ }
{ TDXVPMenuItem }
{ ------------------------------------------------------------------ }

procedure TDXVPMenuItem.CalcBounds;
var
  PPI, W, H, TextW: Integer;
begin
  if ActionClient = nil then
    Exit;
  if ActionClient.Default then
    Font.Style := Font.Style + [fsBold];

  PPI := DxvpPPI;
  Canvas.Font.Assign(Font);
  UpdateTextBounds;
  TextW := TextBounds.Right;

  if Separator then
  begin
    { The bar stretches a separator to its own width; only the height is
      ours. }
    SetBounds(Left, Top, TextW, DxvpMenuTheme.Scale(DxvpMenuTheme.SeparatorHeight, PPI));
    Exit;
  end;

  H := DxvpMenuTheme.RowHeightOf(PPI, TextBounds.Bottom);
  W := DxvpMenuTheme.Scale(DxvpMenuTheme.Gutter, PPI) + DxvpMenuTheme.IconWidthOf(PPI) + DxvpMenuTheme.Scale(DxvpMenuTheme.TextGap, PPI) + TextW + DxvpMenuTheme.Scale(DxvpMenuTheme.RightPad, PPI);
  if ShowShortCut then
    Inc(W, DxvpMenuTheme.Scale(DxvpMenuTheme.ShortCutGap, PPI) + Canvas.TextWidth(ActionClient.ShortCutText));
  if ActionClient.HasItems then
    Inc(W, DxvpMenuTheme.Scale(DxvpMenuTheme.ArrowWidth, PPI));

  SetBounds(Left, Top, W, H);
end;

procedure TDXVPMenuItem.Paint;
var
  R, IconR, TextR                                               : TRect;
  PPI, Gutter, TextGap, RightPad, IconW, IconH, ArrowW, ShortGap: Integer;
  TextH                                                         : Integer;
  Bg, Fg                                                        : TColor;
  HasIcon, Checked                                              : Boolean;
  ShortTxt                                                      : string;
  Idx                                                           : Integer;
begin
  R                  := ClientRect;
  PPI                := DxvpPPI;
  Canvas.Brush.Style := bsSolid;
  Canvas.Pen.Style   := psSolid;
  Canvas.Font.Assign(Font);

  { ---- separator ---- }
  if Separator then
  begin
    DxvpFill(Canvas, R, DxvpMenuTheme.BackColor);
    Canvas.Pen.Color := DxvpMenuTheme.SeparatorColor;
    Canvas.Pen.Width := 1;
    Canvas.MoveTo(R.Left + DxvpMenuTheme.Scale(DxvpMenuTheme.Gutter, PPI), (R.Top + R.Bottom) div 2);
    Canvas.LineTo(R.Right - DxvpMenuTheme.Scale(DxvpMenuTheme.RightPad, PPI), (R.Top + R.Bottom) div 2);
    Exit;
  end;

  { ---- background ---- }
  if Selected then
    Bg := DxvpMenuTheme.HotColor
  else
    Bg := DxvpMenuTheme.BackColor;
  DxvpFill(Canvas, R, Bg);

  if not Enabled then
    Fg := DxvpMenuTheme.DisabledColor
  else if Selected then
    Fg := DxvpMenuTheme.HotTextColor
  else
    Fg := DxvpMenuTheme.TextColor;

  Gutter   := DxvpMenuTheme.Scale(DxvpMenuTheme.Gutter, PPI);
  TextGap  := DxvpMenuTheme.Scale(DxvpMenuTheme.TextGap, PPI);
  RightPad := DxvpMenuTheme.Scale(DxvpMenuTheme.RightPad, PPI);
  ArrowW   := DxvpMenuTheme.Scale(DxvpMenuTheme.ArrowWidth, PPI);
  ShortGap := DxvpMenuTheme.Scale(DxvpMenuTheme.ShortCutGap, PPI);
  IconW    := DxvpMenuTheme.IconWidthOf(PPI);
  IconH    := DxvpMenuTheme.IconHeightOf(PPI);

  Idx := -1;
  if ActionClient <> nil then
    Idx   := ActionClient.ImageIndex;
  HasIcon := (DxvpMenuTheme.Images <> nil) and (Idx >= 0) and (Idx < DxvpMenuTheme.Images.Count);
  Checked := IsChecked;

  { ---- icon column, the left most part of the row ---- }
  IconR := Rect(R.Left + Gutter, 0, R.Left + Gutter + IconW, 0);
  OffsetRect(IconR, 0, R.Top + (R.Bottom - R.Top - IconH) div 2);
  IconR.Bottom := IconR.Top + IconH;

  if HasIcon then
    DxvpMenuTheme.Images.Draw(Canvas, IconR.Left, IconR.Top, Idx, Enabled)
  else if Checked then
    DxvpDrawCheck(Canvas, IconR, Max(1, DxvpMenuTheme.Scale(2, PPI)));

  { A checked entry that carries an icon keeps the icon and is marked on the
    left edge instead. }
  if Checked and HasIcon then
    DxvpDrawAccentBar(Canvas, R, PPI);

  { ---- caption ---- }
  ShortTxt := '';
  if ShowShortCut and (ActionClient <> nil) then
    ShortTxt := ActionClient.ShortCutText;

  TextR       := R;
  TextR.Left  := IconR.Right + TextGap;
  TextR.Right := R.Right - RightPad;
  if ActionClient.HasItems then
    Dec(TextR.Right, ArrowW);
  if ShortTxt <> '' then
    Dec(TextR.Right, ShortGap + Canvas.TextWidth(ShortTxt));

  { DT_VCENTER centres the font cell, and the cell of a CJK font is a good
    deal taller than the glyphs, which leaves the caption sitting low.  The
    line box is measured and placed by hand instead. }
  TextH        := Canvas.TextHeight('Wg');
  TextR.Top    := R.Top + (R.Bottom - R.Top - TextH) div 2;
  TextR.Bottom := TextR.Top + TextH;

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Color  := Fg;
  WinApi.Windows.DrawText(Canvas.Handle, PChar(Caption), -1, TextR, DT_SINGLELINE or DT_TOP or DT_LEFT or DT_HIDEPREFIX);

  { ---- accelerator ---- }
  if ShortTxt <> '' then
  begin
    Canvas.Font.Color := DxvpMenuTheme.AccelColor;
    TextR             := R;
    TextR.Right       := R.Right - RightPad;
    if ActionClient.HasItems then
      Dec(TextR.Right, ArrowW);
    TextR.Left   := TextR.Right - Canvas.TextWidth(ShortTxt);
    TextR.Top    := R.Top + (R.Bottom - R.Top - TextH) div 2;
    TextR.Bottom := TextR.Top + TextH;
    WinApi.Windows.DrawText(Canvas.Handle, PChar(ShortTxt), -1, TextR, DT_SINGLELINE or DT_TOP or DT_RIGHT);
  end;

  { ---- sub menu arrow ---- }
  if ActionClient.HasItems then
    DxvpDrawArrow(Canvas, R.Right - RightPad + DxvpMenuTheme.Scale(4, PPI), (R.Top + R.Bottom) div 2, Max(3, DxvpMenuTheme.Scale(4, PPI)));
end;

procedure TDXVPMenuItem.DrawBackground(var PaintRect: TRect);
begin
end;

procedure TDXVPMenuItem.DrawText(var ARect: TRect; var Flags: Cardinal; Text: string);
begin
end;

procedure TDXVPMenuItem.DrawSeparator(const Offset: Integer);
begin
end;

procedure TDXVPMenuItem.DrawGlyph(const Location: TPoint);
begin
end;

procedure TDXVPMenuItem.DrawLargeGlyph(Location: TPoint);
begin
end;

procedure TDXVPMenuItem.DrawSubMenuGlyph;
begin
end;

procedure TDXVPMenuItem.DrawUnusedEdges;
begin
end;

procedure TDXVPMenuItem.DrawEdge(Edges: TMenuEdges);
begin
end;

{ ------------------------------------------------------------------ }
{ TDXVPMenuButton }
{ ------------------------------------------------------------------ }

procedure TDXVPMenuButton.CalcBounds;
var
  PPI: Integer;
begin
  if ActionClient = nil then
    Exit;
  PPI := DxvpPPI;
  Canvas.Font.Assign(Font);
  UpdateTextBounds;
  SetBounds(Left, Top, TextBounds.Right + 2 * DxvpMenuTheme.Scale(DxvpMenuTheme.BarPad, PPI), DxvpMenuTheme.BarHeightOf(PPI, TextBounds.Bottom));
end;

procedure TDXVPMenuButton.Paint;
var
  R     : TRect;
  Bg, Fg: TColor;
  TextH : Integer;
begin
  R := ClientRect;
  if Selected then
    Bg := DxvpMenuTheme.BarHotColor
  else
    Bg := DxvpMenuTheme.BarColor;
  DxvpFill(Canvas, R, Bg);

  if not Enabled then
    Fg := DxvpMenuTheme.DisabledColor
  else if Selected then
    Fg := DxvpMenuTheme.HotTextColor
  else
    Fg := DxvpMenuTheme.TextColor;

  Canvas.Font.Assign(Font);
  Canvas.Font.Color  := Fg;
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Style   := psClear;
  TextH              := Canvas.TextHeight('Wg');
  R.Top              := R.Top + (R.Bottom - R.Top - TextH) div 2;
  R.Bottom           := R.Top + TextH;
  WinApi.Windows.DrawText(Canvas.Handle, PChar(Caption), -1, R, DT_SINGLELINE or DT_TOP or DT_CENTER or DT_HIDEPREFIX);
end;

procedure TDXVPMenuButton.DrawBackground(var PaintRect: TRect);
begin
end;

procedure TDXVPMenuButton.DrawText(var ARect: TRect; var Flags: Cardinal; Text: string);
begin
end;

procedure TDXVPMenuButton.DrawFrame(ARect: TRect; Down: Boolean);
begin
end;

procedure TDXVPMenuButton.DrawLargeGlyph(Location: TPoint);
begin
end;

{ ------------------------------------------------------------------ }
{ TDXVPMenuPopup }
{ ------------------------------------------------------------------ }

{ The pop up has no non client frame, so the outline is painted here.  The
  items leave a one pixel margin free on every side, which is exactly what
  the frame needs. }
procedure TDXVPMenuPopup.DrawBackground;
begin
  { The themed background the base class would draw is a light gradient; the
    outline is painted by NCPaint. }
  DxvpFill(Canvas, ClientRect, DxvpMenuTheme.BackColor);
end;

{ A pop up window carries a two pixel non client frame, and the system would
  paint it with the colours of the current visual style, which leaves a light
  outline around every dark drop down.  The frame is filled with the
  background colour and the very outer edge gets the border colour, so a drop
  down looks like a dark panel with a thin outline. }
procedure TDXVPMenuPopup.NCPaint(DC: HDC);
var
  RC, RW   : TRect;
  OldHandle: THandle;
begin
  if DC = 0 then Exit;
  WinApi.Windows.GetClientRect(Handle, RC);
  GetWindowRect(Handle, RW);
  MapWindowPoints(0, Handle, RW, 2);
  OffsetRect(RC, -RW.Left, -RW.Top);
  { Everything outside the client rectangle is the frame. }
  ExcludeClipRect(DC, RC.Left, RC.Top, RC.Right, RC.Bottom);
  OffsetRect(RW, -RW.Left, -RW.Top);
  OldHandle := Canvas.Handle;
  try
    Canvas.Handle      := DC;
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := DxvpMenuTheme.BackColor;
    Canvas.FillRect(RW);
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Style   := psSolid;
    Canvas.Pen.Width   := 1;
    Canvas.Pen.Color   := DxvpMenuTheme.BorderColor;
    Canvas.Rectangle(RW.Left, RW.Top, RW.Right, RW.Bottom);
  finally
    Canvas.Handle := OldHandle;
  end;
end;

function TDXVPMenuPopup.CreateControl(AnItem: TActionClientItem): TCustomActionControl;
begin
  ParentFont := False;
  Font.Name  := DxvpMenuTheme.FontName;
  Font.Size  := DxvpMenuTheme.FontSize;
  Font.Color := DxvpMenuTheme.TextColor;
  Color      := DxvpMenuTheme.BackColor;
  Result     := inherited CreateControl(AnItem);
end;

{ ------------------------------------------------------------------ }
{ TDXVPActionBarStyle }
{ ------------------------------------------------------------------ }

function TDXVPActionBarStyle.GetColorMapClass(ActionBar: TCustomActionBar): TCustomColorMapClass;
begin
  Result := TDXVPColorMap;
end;

function TDXVPActionBarStyle.GetControlClass(ActionBar: TCustomActionBar; AnItem: TActionClientItem): TCustomActionControlClass;
begin
  if ActionBar is TCustomActionMainMenuBar then
    Result := TDXVPMenuButton
  else if ActionBar is TCustomActionPopupMenu then
    Result := TDXVPMenuItem
  else if ActionBar is TCustomActionToolBar then
  begin
    if AnItem.HasItems then
      Result := TStandardDropDownButton
    else
      Result := TStandardButtonControl;
  end
  else
    Result := TStandardButtonControl;
end;

function TDXVPActionBarStyle.GetPopupClass(ActionBar: TCustomActionBar): TCustomPopupClass;
begin
  if ActionBar is TCustomActionToolBar then
    Result := TStandardCustomizePopup
  else
    Result := TDXVPMenuPopup;
end;

function TDXVPActionBarStyle.GetAddRemoveItemClass(ActionBar: TCustomActionBar): TCustomAddRemoveItemClass;
begin
  Result := TStandardAddRemoveItem;
end;

function TDXVPActionBarStyle.GetScrollBtnClass(ActionBar: TCustomActionBar): TCustomToolScrollBtnClass;
begin
  Result := TStandardToolScrollBtn;
end;

function TDXVPActionBarStyle.GetStyleName: string;
begin
  Result := 'DXVP Dark'; { Do not localize }
end;

{ ------------------------------------------------------------------ }
{ Applying the theme }
{ ------------------------------------------------------------------ }

procedure DxvpApplyBarFont(ABar: TCustomActionBar);
begin
  if ABar = nil then Exit;
  ABar.Font.Name  := DxvpMenuTheme.FontName;
  ABar.Font.Size  := DxvpMenuTheme.FontSize;
  ABar.Font.Color := DxvpMenuTheme.TextColor;
  ABar.Color      := DxvpMenuTheme.BarColor;
end;

{ ------------------------------------------------------------------ }
{ The context menu }
{ ------------------------------------------------------------------ }

{ Both routines receive the canvas Windows hands over for an owner drawn
  pop up menu; the font of the theme is put on it here, because a pop up menu
  has no bar of its own to inherit from. }
procedure DxvpMeasureMenuItem(ACanvas: TCanvas; AItem: TMenuItem; var AWidth, AHeight: Integer);
var
  PPI, TextH, W: Integer;
  ShortTxt     : string;
begin
  ACanvas.Font.Name  := DxvpMenuTheme.FontName;
  ACanvas.Font.Size  := DxvpMenuTheme.FontSize;
  ACanvas.Font.Style := [];
  PPI                := DxvpPPI;
  AWidth             := 0;
  AHeight            := 1;
  if AItem = nil then Exit;

  if AItem.Caption = '-' then
  begin
    { The line itself is painted, the row only holds the air around it. }
    AHeight := DxvpMenuTheme.Scale(DxvpMenuTheme.SeparatorHeight, PPI);
    Exit;
  end;

  TextH   := ACanvas.TextHeight('Wg');
  AHeight := DxvpMenuTheme.RowHeightOf(PPI, TextH);
  W       := DxvpMenuTheme.Scale(DxvpMenuTheme.Gutter, PPI) + DxvpMenuTheme.IconWidthOf(PPI) + DxvpMenuTheme.Scale(DxvpMenuTheme.TextGap, PPI) + ACanvas.TextWidth(AItem.Caption) + DxvpMenuTheme.Scale(DxvpMenuTheme.RightPad, PPI);
  if AItem.ShortCut <> 0 then
  begin
    ShortTxt := ShortCutToText(AItem.ShortCut);
    Inc(W, DxvpMenuTheme.Scale(DxvpMenuTheme.ShortCutGap, PPI) + ACanvas.TextWidth(ShortTxt));
  end;
  if AItem.Count > 0 then
    Inc(W, DxvpMenuTheme.Scale(DxvpMenuTheme.ArrowWidth, PPI));
  AWidth := W;
end;

procedure DxvpDrawMenuItem(ACanvas: TCanvas; const ARect: TRect; AItem: TMenuItem; ASelected: Boolean);
var
  R, IconR, TextR                                               : TRect;
  PPI, Gutter, TextGap, RightPad, IconW, IconH, ArrowW, ShortGap: Integer;
  TextH, Idx                                                    : Integer;
  Bg, Fg                                                        : TColor;
  HasIcon, Checked                                              : Boolean;
  ShortTxt                                                      : string;
begin
  R                   := ARect;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Pen.Style   := psSolid;
  ACanvas.Font.Name   := DxvpMenuTheme.FontName;
  ACanvas.Font.Size   := DxvpMenuTheme.FontSize;
  ACanvas.Font.Style  := [];
  PPI                 := DxvpPPI;
  if AItem = nil then
    Exit;

  { ---- separator ---- }
  if AItem.Caption = '-' then
  begin
    DxvpFill(ACanvas, R, DxvpMenuTheme.BackColor);
    ACanvas.Pen.Color := DxvpMenuTheme.SeparatorColor;
    ACanvas.Pen.Width := 1;
    ACanvas.MoveTo(R.Left + DxvpMenuTheme.Scale(DxvpMenuTheme.Gutter, PPI), (R.Top + R.Bottom) div 2);
    ACanvas.LineTo(R.Right - DxvpMenuTheme.Scale(DxvpMenuTheme.RightPad, PPI), (R.Top + R.Bottom) div 2);
    Exit;
  end;

  { ---- background ---- }
  if ASelected and AItem.Enabled then
    Bg := DxvpMenuTheme.HotColor
  else
    Bg := DxvpMenuTheme.BackColor;
  DxvpFill(ACanvas, R, Bg);

  if not AItem.Enabled then
    Fg := DxvpMenuTheme.DisabledColor
  else if ASelected then
    Fg := DxvpMenuTheme.HotTextColor
  else
    Fg := DxvpMenuTheme.TextColor;

  Gutter   := DxvpMenuTheme.Scale(DxvpMenuTheme.Gutter, PPI);
  TextGap  := DxvpMenuTheme.Scale(DxvpMenuTheme.TextGap, PPI);
  RightPad := DxvpMenuTheme.Scale(DxvpMenuTheme.RightPad, PPI);
  ArrowW   := DxvpMenuTheme.Scale(DxvpMenuTheme.ArrowWidth, PPI);
  ShortGap := DxvpMenuTheme.Scale(DxvpMenuTheme.ShortCutGap, PPI);
  IconW    := DxvpMenuTheme.IconWidthOf(PPI);
  IconH    := DxvpMenuTheme.IconHeightOf(PPI);

  Idx     := AItem.ImageIndex;
  HasIcon := (DxvpMenuTheme.Images <> nil) and (Idx >= 0) and (Idx < DxvpMenuTheme.Images.Count);
  Checked := AItem.Checked;

  { ---- icon column ---- }
  IconR := Rect(R.Left + Gutter, 0, R.Left + Gutter + IconW, 0);
  OffsetRect(IconR, 0, R.Top + (R.Bottom - R.Top - IconH) div 2);
  IconR.Bottom := IconR.Top + IconH;

  if HasIcon then
    DxvpMenuTheme.Images.Draw(ACanvas, IconR.Left, IconR.Top, Idx, AItem.Enabled)
  else if Checked then
    DxvpDrawCheck(ACanvas, IconR, Max(1, DxvpMenuTheme.Scale(2, PPI)));

  if Checked and HasIcon then
    DxvpDrawAccentBar(ACanvas, R, PPI);

  { ---- caption ---- }
  ShortTxt := '';
  if AItem.ShortCut <> 0 then
    ShortTxt := ShortCutToText(AItem.ShortCut);

  TextR       := R;
  TextR.Left  := IconR.Right + TextGap;
  TextR.Right := R.Right - RightPad;
  if AItem.Count > 0 then
    Dec(TextR.Right, ArrowW);
  if ShortTxt <> '' then
    Dec(TextR.Right, ShortGap + ACanvas.TextWidth(ShortTxt));

  TextH        := ACanvas.TextHeight('Wg');
  TextR.Top    := R.Top + (R.Bottom - R.Top - TextH) div 2;
  TextR.Bottom := TextR.Top + TextH;

  ACanvas.Brush.Style := bsClear;
  ACanvas.Font.Color  := Fg;
  WinApi.Windows.DrawText(ACanvas.Handle, PChar(AItem.Caption), -1, TextR, DT_SINGLELINE or DT_TOP or DT_LEFT or DT_HIDEPREFIX);

  { ---- shortcut ---- }
  if ShortTxt <> '' then
  begin
    ACanvas.Font.Color := DxvpMenuTheme.AccelColor;
    TextR              := R;
    TextR.Right        := R.Right - RightPad;
    if AItem.Count > 0 then
      Dec(TextR.Right, ArrowW);
    TextR.Left   := TextR.Right - ACanvas.TextWidth(ShortTxt);
    TextR.Top    := R.Top + (R.Bottom - R.Top - TextH) div 2;
    TextR.Bottom := TextR.Top + TextH;
    WinApi.Windows.DrawText(ACanvas.Handle, PChar(ShortTxt), -1, TextR, DT_SINGLELINE or DT_TOP or DT_RIGHT);
  end;

  { ---- sub menu arrow ---- }
  if AItem.Count > 0 then
    DxvpDrawArrow(ACanvas, R.Right - RightPad + DxvpMenuTheme.Scale(4, PPI), (R.Top + R.Bottom) div 2, Max(3, DxvpMenuTheme.Scale(4, PPI)));
end;

var
  { One brush for all menus; created on first use, freed with the unit. }
  GDXVPMenuBrush: HBRUSH = 0;

procedure DxvpDarkenMenu(AMenu: HMENU);
var
  Info: TMenuInfo;
begin
  if AMenu = 0 then
    Exit;
  if GDXVPMenuBrush = 0 then
    GDXVPMenuBrush := CreateSolidBrush(ColorToRGB(DxvpMenuTheme.BackColor));
  FillChar(Info, SizeOf(Info), 0);
  Info.cbSize := SizeOf(Info);
  { Apply to the sub menus as well: they are separate windows and would
    otherwise come up with the light frame again. }
  Info.fMask   := MIM_BACKGROUND or MIM_APPLYTOSUBMENUS;
  Info.hbrBack := GDXVPMenuBrush;
  SetMenuInfo(AMenu, Info);
end;

initialization
  DxvpMenuTheme := TDXVPMenuTheme.Create;
  DxvpMenuStyle := TDXVPActionBarStyle.Create;
  RegisterActnBarStyle(DxvpMenuStyle);

finalization
  UnRegisterActnBarStyle(DxvpMenuStyle);
  if GDXVPMenuBrush <> 0 then DeleteObject(GDXVPMenuBrush);
  DxvpMenuStyle.Free;
  DxvpMenuTheme.Free;

end.

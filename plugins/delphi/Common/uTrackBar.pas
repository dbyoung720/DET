unit uTrackBar;

// Appearance of the seek bar.
//
// The bar stays a TTrackBar: the range, the position, the change notification
// and the rest of the plumbing are the business of the class, and the form
// already drives them.  Only the picture is wrong - a themed track bar paints
// a light sunken rail that stands out on the dark chrome, and it marks the
// keyboard focus with a dotted frame.
//
// Replacing it with a control of our own would mean registering that control
// for the IDE to keep the form openable, while the form is edited with the
// stock track bar.  The window proc of the control is hooked instead: WM_PAINT
// is answered here with a rail, a played part and a knob in the colours of the
// theme, the mouse moves the position and lets the control raise OnChange as
// it always did, and the dotted frame is gone because the control no longer
// paints itself.
//
// The hook lives on the VCL control, not on its HWND.  Crossing to a monitor
// with a different DPI makes Windows and the VCL resize - and in some cases
// recreate - the window of a PerMonitorV2 control.  A subclass of the old HWND
// is lost with that window and the stock track bar comes back, which is the
// cross monitor failure this unit used to have.  A WindowProc hook stays with
// the control for its whole life.  Every metric is also scaled with the DPI of
// the monitor the control is on, so the rail and the knob keep their shape at
// 100 %, 150 % or 200 % alike.

interface

uses WinApi.Windows, WinApi.Messages, WinApi.CommCtrl, System.SysUtils, System.Classes, System.Types, System.Math, System.UITypes, System.Generics.Collections, 
     Vcl.ComCtrls, Vcl.Graphics, Vcl.Controls, uTheme;

type
  { Called when the user takes the knob, while he is moving it, and when he
    lets it go.  ADragging is True from the press until the release, and False
    for the release itself - also for a release that is seen through the loss
    of the mouse capture rather than through WM_LBUTTONUP.  The knob has
    already been put where the mouse is, so a handler only has to decide what
    the picture should do: follow every single move, or seek once when the
    knob is let go. }
  TDXVPSeekBarEvent = procedure(ABar: TTrackBar; ADragging: Boolean) of object;

  { Turns the track bar into a dark, owner drawn seek bar.  The handle of the
    control has to exist, so call it after the form has been created.  The
    handler may be nil for a bar that only has to look right.  Calling it twice
    for the same bar only replaces the handler and the background.
    ABackColor is the colour the bar paints behind the rail and the knob; pass
    the colour of the panel the bar sits on, otherwise the control shows up as
    a rectangle of its own on that panel. }
procedure DXVPAttachSeekBar(ABar: TTrackBar; AOnUserSeek: TDXVPSeekBarEvent = nil;
  ABackColor: TColor = CLR_PANEL);

implementation

const
  { Height of the rail and width of the knob, in pixels at 96 DPI. }
  TRACK_H = 4;
  THUMB_W = 10;
  { Room the knob keeps above and below it. }
  THUMB_MARGIN = 3;
  { Corner rounding of the knob. }
  THUMB_ROUND = 4;
  { The DPI the metrics above are expressed in. }
  BASE_DPI = 96;

type
  { What the hook keeps between the messages: the bar it draws, the handler
    for the drag of the user, the proc it took over and whether the knob is
    held right now.  The component is owned by the bar, so it dies with the
    control and survives every recreation of its window. }
  TDXVPSeekBarHook = class(TComponent)
  private
    FBar          : TTrackBar;
    FOnUserSeek   : TDXVPSeekBarEvent;
    FBackColor    : TColor;
    FDragging     : Boolean;
    FOldWindowProc: TWndMethod;
    procedure WndProc(var AMessage: TMessage);
  public
    constructor Create(ABar: TTrackBar); reintroduce;
    destructor Destroy; override;
    procedure Notify(ADragging: Boolean);
    property Bar: TTrackBar read FBar;
    property OnUserSeek: TDXVPSeekBarEvent read FOnUserSeek write FOnUserSeek;
    property BackColor: TColor read FBackColor write FBackColor;
    property Dragging: Boolean read FDragging;
  end;

var
  { One entry per hooked bar.  The hooks are owned by their bars and remove
    themselves here when the bar goes away. }
  GHooks: TList<TDXVPSeekBarHook>;

  { ------------------------------------------------------------------ }
  { DPI and geometry }
  { ------------------------------------------------------------------ }

  { The DPI of the monitor the control is actually on.  Screen.PixelsPerInch is
    the DPI of the primary monitor and stays the same after a move, which is why
    a metric derived from it cannot work for a second, differently scaled
    monitor.  GetDpiForWindow asks the window itself. }
function SeekBarDPI(ABar: TTrackBar): Integer;
begin
  Result := BASE_DPI;
  if (ABar = nil) or (ABar.Handle = 0) then Exit;
  if CheckWin32Version(10, 0) then
  begin
    Result := GetDpiForWindow(ABar.Handle);
    if Result > 0 then Exit;
  end;
  Result := BASE_DPI;
end;

{ A metric from the 96 DPI layout, rounded up so a hairline never rounds
  away. }
function Px(AValue, APPI: Integer): Integer;
begin
  Result := MulDiv(AValue, APPI, BASE_DPI);
  if Result < 1 then Result := 1;
end;

{ The client rectangle of the HWND in physical pixels.  The VCL caches this
  size in ClientWidth/ClientHeight while it scales a form for a new monitor;
  reading the window itself never disagrees with the DC that paints it. }
function SeekBarClient(ABar: TTrackBar): TRect;
begin
  if (ABar = nil) or (ABar.Handle = 0) or not GetClientRect(ABar.Handle, Result) then Result := Rect(0, 0, 0, 0);
end;

{ A solid rectangle, one colour, no border. }
procedure FillBox(ADC: HDC; const ARect: TRect; AColor: TColor);
var
  Brush: HBRUSH;
begin
  Brush := CreateSolidBrush(ColorToRGB(AColor));
  try
    FillRect(ADC, ARect, Brush);
  finally
    DeleteObject(Brush);
  end;
end;

{ A rounded rectangle whose border is the colour of its fill, so that the knob
  carries no outline of its own. }
procedure FillRound(ADC: HDC; const ARect: TRect; AColor: TColor; ARadius: Integer);
var
  Brush           : HBRUSH;
  Pen             : HPEN;
  OldBrush, OldPen: HGDIOBJ;
begin
  Brush := CreateSolidBrush(ColorToRGB(AColor));
  Pen   := CreatePen(PS_SOLID, 1, ColorToRGB(AColor));
  try
    OldBrush := SelectObject(ADC, Brush);
    OldPen   := SelectObject(ADC, Pen);
    RoundRect(ADC, ARect.Left, ARect.Top, ARect.Right, ARect.Bottom, ARadius, ARadius);
    SelectObject(ADC, OldPen);
    SelectObject(ADC, OldBrush);
  finally
    DeleteObject(Pen);
    DeleteObject(Brush);
  end;
end;

{ The three colours of the bar, decided by the enabled state of the control. }
procedure SeekBarColors(ABar: TTrackBar; out ARail, APlayed, AKnob: TColor);
begin
  ARail := CLR_TRACK;
  if ABar.Enabled then
  begin
    APlayed := CLR_ACCENT;
    AKnob   := CLR_FOREGROUND;
  end
  else
  begin
    APlayed := CLR_MENU_DISABLED;
    AKnob   := CLR_MENU_DISABLED;
  end;
end;

{ Where the middle of the knob sits for the current position.  The knob runs
  between the two ends of the rail rather than over them, so its half width is
  the inset at both ends. }
function KnobCenterX(ABar: TTrackBar; AThumbW, AClientW: Integer): Integer;
var
  Span, Distance: Integer;
begin
  Span := AClientW - AThumbW;
  if Span < 1 then Span   := 1;
  Distance := ABar.Max - ABar.Min;
  if Distance < 1 then Distance := 1;
  Result     := AThumbW div 2 + MulDiv(Span, ABar.Position - ABar.Min, Distance);
end;

{ The rail and the knob in the physical pixels of the control. }
procedure SeekBarRects(ABar: TTrackBar; APPI: Integer; out ATrack, AKnob: TRect);
var
  Client                                   : TRect;
  W, H, Center, Top, TrackH, ThumbW, Margin: Integer;
begin
  Client := SeekBarClient(ABar);
  W      := Client.Right;
  H      := Client.Bottom;
  TrackH := Px(TRACK_H, APPI);
  ThumbW := Px(THUMB_W, APPI);
  Margin := Px(THUMB_MARGIN, APPI);

  Center := KnobCenterX(ABar, ThumbW, W);
  Top    := (H - TrackH) div 2;
  if Top < 0 then Top := 0;
  ATrack := Rect(ThumbW div 2, Top, W - ThumbW div 2, Top + TrackH);
  AKnob  := Rect(Center - ThumbW div 2, Margin, Center + ThumbW div 2, H - Margin);
  if AKnob.Bottom <= AKnob.Top then AKnob.Bottom := AKnob.Top + 1;
end;

{ The whole picture of the bar: the panel colour, the rail, the part that has
  been played and the knob.  It is composed in a bitmap first and then copied
  to the window in a single BitBlt, so that a paint arriving in the middle of a
  drag never shows the bar with a piece of the old picture still in it. }
procedure PaintSeekBar(ABar: TTrackBar; ADC: HDC; ABackColor: TColor);
var
  Client, Track, Played, Knob      : TRect;
  RailColor, PlayedColor, KnobColor: TColor;
  MemDC                            : HDC;
  MemBmp, OldBmp                   : HBITMAP;
  PPI                              : Integer;
begin
  Client := SeekBarClient(ABar);
  if (Client.Right <= 0) or (Client.Bottom <= 0) then Exit;

  MemDC := CreateCompatibleDC(ADC);
  if MemDC = 0 then Exit;
  MemBmp := CreateCompatibleBitmap(ADC, Client.Right, Client.Bottom);
  if MemBmp = 0 then
  begin
    DeleteDC(MemDC);
    Exit;
  end;

  OldBmp := SelectObject(MemDC, MemBmp);
  try
    FillBox(MemDC, Client, ABackColor);

    PPI := SeekBarDPI(ABar);
    SeekBarColors(ABar, RailColor, PlayedColor, KnobColor);
    SeekBarRects(ABar, PPI, Track, Knob);

    FillBox(MemDC, Track, RailColor);
    if Knob.Right > Knob.Left then
    begin
      Played       := Track;
      Played.Right := (Knob.Left + Knob.Right) div 2;
      if Played.Right > Track.Right then Played.Right := Track.Right;
      if Played.Right > Played.Left then FillBox(MemDC, Played, PlayedColor);
    end;
    if (Knob.Right > Knob.Left) and (Knob.Bottom > Knob.Top) then FillRound(MemDC, Knob, KnobColor, Px(THUMB_ROUND, PPI));

    BitBlt(ADC, 0, 0, Client.Right, Client.Bottom, MemDC, 0, 0, SRCCOPY);
  finally
    SelectObject(MemDC, OldBmp);
    DeleteObject(MemBmp);
    DeleteDC(MemDC);
  end;
end;

{ Moves the position to the place under the mouse.  AX is a physical client
  pixel, like the size returned by GetClientRect; both have to come from the
  same DPI or the knob ends up away from the pointer on a 200 % monitor.
  Setting the position raises OnChange inside TTrackBar, so the form reacts
  exactly as it did with the stock control and no notification is raised
  here. }
procedure SeekToX(ABar: TTrackBar; AX, APPI: Integer);
var
  Client                   : TRect;
  Span, Distance, ThumbW, P: Integer;
begin
  Client := SeekBarClient(ABar);
  ThumbW := Px(THUMB_W, APPI);
  Span   := Client.Right - ThumbW;
  if Span < 1 then Span   := 1;
  Distance := ABar.Max - ABar.Min;
  if Distance < 1 then Distance := 1;
  P          := ABar.Min + Round((AX - ThumbW / 2) * Distance / Span);
  if P < ABar.Min then P := ABar.Min;
  if P > ABar.Max then P := ABar.Max;
  ABar.Position := P;
end;

{ ------------------------------------------------------------------ }
{ The hook }
{ ------------------------------------------------------------------ }

constructor TDXVPSeekBarHook.Create(ABar: TTrackBar);
begin
  inherited Create(ABar);
  FBar            := ABar;
  FBackColor      := CLR_PANEL;
  FOldWindowProc  := ABar.WindowProc;
  ABar.WindowProc := WndProc;
end;

destructor TDXVPSeekBarHook.Destroy;
begin
  if GHooks <> nil then
    GHooks.Remove(Self);
  inherited Destroy;
end;

{ The form hears of a press and of a release once each: a release arrives both
  from WM_LBUTTONUP and from the WM_CAPTURECHANGED that follows it, and a
  second report would start a second seek. }
procedure TDXVPSeekBarHook.Notify(ADragging: Boolean);
begin
  if FDragging = ADragging then Exit;
  FDragging := ADragging;
  if Assigned(FOnUserSeek) then FOnUserSeek(FBar, ADragging);
end;

procedure TDXVPSeekBarHook.WndProc(var AMessage: TMessage);
var
  PaintStruct: TPaintStruct;
  PPI        : Integer;
  Done       : Boolean;

  procedure CallOld;
  begin
    if Assigned(FOldWindowProc) then FOldWindowProc(AMessage);
  end;

begin
  Done := False;
  if (FBar = nil) or (FBar.Handle = 0) then
  begin
    CallOld;
    Exit;
  end;

  case AMessage.Msg of
    WM_ERASEBKGND:
      begin
        { Everything is painted in WM_PAINT, so the background is not erased a
          second time and the bar does not flicker while the knob is dragged. }
        AMessage.Result := 1;
        Done            := True;
      end;
    WM_PAINT:
      begin
        FillChar(PaintStruct, SizeOf(PaintStruct), 0);
        BeginPaint(FBar.Handle, PaintStruct);
        try
          PaintSeekBar(FBar, PaintStruct.HDC, FBackColor);
        finally
          EndPaint(FBar.Handle, PaintStruct);
        end;
        AMessage.Result := 0;
        Done            := True;
      end;
    WM_PRINTCLIENT:
      begin
        { A PaintTo of the form - a screen shot into a bitmap, for one - asks
          the window for its picture instead of letting it paint on screen;
          the same picture is drawn there. }
        PaintSeekBar(FBar, HDC(AMessage.WParam), FBackColor);
        AMessage.Result := 0;
        Done            := True;
      end;
    { The control itself invalidates only the rectangle of the knob when the
      position changes, and a window is painted inside the invalid rectangle
      alone: the knob appeared at its new place, but the one it had before was
      never covered and stayed on the screen, so a drag left a row of knobs
      behind it.  The whole control is invalidated here instead, for every way
      the position can change - the mouse of this handler, the timer of the
      form, the code that seeks. }
    TBM_SETPOS, TBM_SETRANGE, TBM_SETRANGEMIN, TBM_SETRANGEMAX:
      begin
        InvalidateRect(FBar.Handle, nil, False);
        CallOld;
        InvalidateRect(FBar.Handle, nil, False);
        Done := True;
      end;
    { A move to another monitor sends these while the control is being scaled
      to the new DPI.  The picture is invalidated afterwards so the rail and
      the knob are drawn again at the size of the new monitor. }
    WM_SIZE, WM_DPICHANGED, WM_DPICHANGED_BEFOREPARENT, WM_DPICHANGED_AFTERPARENT, CM_RECREATEWND:
      begin
        CallOld;
        InvalidateRect(FBar.Handle, nil, False);
        Done := True;
      end;
    WM_LBUTTONDOWN:
      if FBar.Enabled then
      begin
        SetCapture(FBar.Handle);
        { The form is told before the knob moves, so that the change it is
          about to receive already knows that it comes from a hand and not
          from the clock. }
        Notify(True);
        PPI := SeekBarDPI(FBar);
        SeekToX(FBar, SmallInt(LOWORD(AMessage.LParam)), PPI);
        AMessage.Result := 0;
        Done            := True;
      end;
    WM_MOUSEMOVE:
      if FBar.Enabled and (GetCapture = FBar.Handle) then
      begin
        PPI := SeekBarDPI(FBar);
        SeekToX(FBar, SmallInt(LOWORD(AMessage.LParam)), PPI);
        AMessage.Result := 0;
        Done            := True;
      end;
    WM_LBUTTONUP:
      if GetCapture = FBar.Handle then
      begin
        { The release is reported before the capture is dropped, so that the
          seek it starts already knows the final place of the knob. }
        Notify(False);
        ReleaseCapture;
        AMessage.Result := 0;
        Done            := True;
      end;
    WM_CAPTURECHANGED:
      { The capture can also be lost without a WM_LBUTTONUP - another window
        grabs it, the mouse is let go outside, the bar is disabled in the
        middle of a drag.  The knob has to be given up then too, or the form
        would keep the slider away from the clock for good. }
      if FDragging then
        Notify(False);
  end;
  if not Done then
    CallOld;
end;

{ ------------------------------------------------------------------ }
{ Attaching }
{ ------------------------------------------------------------------ }

function FindHook(ABar: TTrackBar): TDXVPSeekBarHook;
begin
  Result := nil;
  if GHooks = nil then Exit;
  for var I := 0 to GHooks.Count - 1 do
    if GHooks[I].Bar = ABar then
    begin
      Result := GHooks[I];
      Exit;
    end;
end;

procedure DXVPAttachSeekBar(ABar: TTrackBar; AOnUserSeek: TDXVPSeekBarEvent;
  ABackColor: TColor);
var
  Hook: TDXVPSeekBarHook;
begin
  if ABar = nil then Exit;
  Hook := FindHook(ABar);
  if Hook = nil then
  begin
    Hook := TDXVPSeekBarHook.Create(ABar);
    GHooks.Add(Hook);
  end;
  Hook.OnUserSeek := AOnUserSeek;
  Hook.BackColor  := ABackColor;
  { The focus frame is not drawn any more, and keeping the bar out of the tab
    route keeps the focus where the user expects it: the bar is driven by the
    mouse, the keyboard is covered by the shortcuts of the form. }
  ABar.TabStop := False;
  ABar.HandleNeeded;
  if ABar.Handle <> 0 then InvalidateRect(ABar.Handle, nil, True);
end;

initialization
  GHooks := TList<TDXVPSeekBarHook>.Create;

finalization
  FreeAndNil(GHooks);

end.

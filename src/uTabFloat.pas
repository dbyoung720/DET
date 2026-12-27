unit uTabFloat;
{ 页签拖出后形成的独立浮动窗体：承载原页签内容容器，关闭时由宿主决定回嵌 }

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.DwmApi, System.SysUtils, System.Classes, System.Math, System.Types,
  Vcl.Controls, Vcl.Forms, Vcl.Graphics;

type
  { Chrome 深色风格的独立浮动窗体；本身不处理回嵌逻辑，关闭时由宿主在 OnClose 中处理 }
  TTabFloatForm = class(TForm)
  private
    FPage: TWinControl;
    FOnPageResize: TNotifyEvent;
    procedure SetPage(AValue: TWinControl);
    procedure ApplyDarkTitleBar;
  protected
    procedure CreateWnd; override;
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
    { 承载的页签内容容器 }
    property Page: TWinControl read FPage write SetPage;
    { 窗体尺寸变化时触发，宿主据此同步内嵌模块窗口大小 }
    property OnPageResize: TNotifyEvent read FOnPageResize write FOnPageResize;
  end;

implementation

const
  c_DWMWA_USE_IMMERSIVE_DARK_MODE     = 20;
  c_DWMWA_USE_IMMERSIVE_DARK_MODE_OLD = 19;
  c_FloatFormColor                    = $002B2B2B;   { 与 CH_TAB_ACTIVE 一致 }

constructor TTabFloatForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  BorderStyle   := bsSizeable;
  Position      := poDesigned;
  Color         := c_FloatFormColor;
  Constraints.MinWidth  := 320;
  Constraints.MinHeight := 240;
end;

procedure TTabFloatForm.CreateWnd;
begin
  inherited;
  ApplyDarkTitleBar;
end;

{ 系统标题栏使用深色模式，与主界面 Chrome 深色风格保持一致 }
procedure TTabFloatForm.ApplyDarkTitleBar;
var
  LValue: BOOL;
begin
  if not HandleAllocated then Exit;
  LValue := True;
  if DwmSetWindowAttribute(Handle, c_DWMWA_USE_IMMERSIVE_DARK_MODE, @LValue, SizeOf(LValue)) <> S_OK then
    DwmSetWindowAttribute(Handle, c_DWMWA_USE_IMMERSIVE_DARK_MODE_OLD, @LValue, SizeOf(LValue));
end;

procedure TTabFloatForm.SetPage(AValue: TWinControl);
begin
  if FPage = AValue then Exit;
  FPage := AValue;
  if FPage <> nil then
  begin
    FPage.Parent  := Self;
    FPage.Align   := alClient;
    FPage.Visible := True;
  end;
end;

procedure TTabFloatForm.Resize;
begin
  inherited;
  if Assigned(FOnPageResize) then FOnPageResize(Self);
end;

end.

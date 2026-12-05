unit uAddModuleExe;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.Mask, RzEdit, RzBtnEdt;

type
  TfrmAddModuleExe = class(TForm)
    lbl1: TLabel;
    lbl2: TLabel;
    lbl11: TLabel;
    lbl21: TLabel;
    edt2: TEdit;
    edt3: TEdit;
    edt4: TEdit;
    btnSave: TButton;
    btnCancel: TButton;
    btnSelectEXE: TRzButtonEdit;
    dlgOpen1: TOpenDialog;
    procedure btnSelectEXEButtonClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

implementation

{$R *.dfm}

procedure TfrmAddModuleExe.btnSelectEXEButtonClick(Sender: TObject);
begin
  if not dlgOpen1.Execute() then Exit;
  btnSelectEXE.Text := dlgOpen1.FileName;
end;

end.

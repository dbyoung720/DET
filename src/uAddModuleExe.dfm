object frmAddModuleExe: TfrmAddModuleExe
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  BorderStyle = bsSingle
  Caption = #28155#21152' EXE '#27169#22359#65306
  ClientHeight = 285
  ClientWidth = 755
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  DesignSize = (
    755
    285)
  TextHeight = 15
  object lbl1: TLabel
    Left = 32
    Top = 32
    Width = 75
    Height = 15
    Caption = #25991#20214#21517#31216#65306
    Font.Charset = GB2312_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #23435#20307
    Font.Style = []
    ParentFont = False
  end
  object lbl2: TLabel
    Left = 32
    Top = 82
    Width = 75
    Height = 15
    Caption = #27169#22359#21517#31216#65306
    Font.Charset = GB2312_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #23435#20307
    Font.Style = []
    ParentFont = False
  end
  object lbl11: TLabel
    Left = 32
    Top = 133
    Width = 90
    Height = 15
    Caption = #20027#31383#20307#31867#21517#65306
    Font.Charset = GB2312_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #23435#20307
    Font.Style = []
    ParentFont = False
  end
  object lbl21: TLabel
    Left = 32
    Top = 184
    Width = 105
    Height = 15
    Caption = #20027#31383#20307#26631#39064#21517#65306
    Font.Charset = GB2312_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #23435#20307
    Font.Style = []
    ParentFont = False
  end
  object edt2: TEdit
    Left = 200
    Top = 77
    Width = 504
    Height = 23
    Font.Charset = GB2312_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #23435#20307
    Font.Style = []
    ParentFont = False
    TabOrder = 2
    TextHint = #21253#25324#29238#27169#22359#21517#31216#65292#29992' / '#31526#21495#34920#31034#23618#32423#20851#31995
  end
  object edt3: TEdit
    Left = 200
    Top = 126
    Width = 504
    Height = 23
    Font.Charset = GB2312_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #23435#20307
    Font.Style = []
    ParentFont = False
    TabOrder = 3
    TextHint = #24517#39035#26159#20027#31383#20307
  end
  object edt4: TEdit
    Left = 200
    Top = 176
    Width = 504
    Height = 23
    Font.Charset = GB2312_CHARSET
    Font.Color = clWindowText
    Font.Height = -15
    Font.Name = #23435#20307
    Font.Style = []
    ParentFont = False
    TabOrder = 4
    TextHint = #24517#39035#26159#20027#31383#20307
  end
  object btnSave: TButton
    Left = 584
    Top = 224
    Width = 120
    Height = 41
    Caption = #9745#20445#23384
    ModalResult = 1
    TabOrder = 1
  end
  object btnCancel: TButton
    Left = 200
    Top = 224
    Width = 121
    Height = 41
    Caption = #10062#21462#28040
    ModalResult = 2
    TabOrder = 0
  end
  object btnSelectEXE: TRzButtonEdit
    Tag = 102
    Left = 200
    Top = 27
    Width = 504
    Height = 23
    Text = ''
    Anchors = [akLeft, akTop, akRight]
    Font.Charset = GB2312_CHARSET
    Font.Color = clBlack
    Font.Height = -15
    Font.Name = #23435#20307
    Font.Style = []
    ParentFont = False
    TabOrder = 5
    TextHint = 'EXE '#36335#24452
    AltBtnNumGlyphs = 1
    ButtonNumGlyphs = 1
    AltBtnKind = bkFolder
    ButtonKind = bkFolder
    ButtonWidth = 32
    FlatButtons = True
    OnButtonClick = btnSelectEXEButtonClick
  end
  object dlgOpen1: TOpenDialog
    Filter = 'EXE(*.EXE)|*.EXE'
    Left = 344
    Top = 16
  end
end

object frmPicView: TfrmPicView
  Left = 0
  Top = 0
  Caption = '看图软件 PicView 2.0'
  ClientHeight = 800
  ClientWidth = 1280
  Color = 1579032
  Font.Charset = GB2312_CHARSET
  Font.Color = clWhite
  Font.Height = -12
  Font.Name = '宋体'
  Font.Style = []
  KeyPreview = True
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  OnMouseWheel = FormMouseWheel
  OnShow = FormShow
  TextHeight = 12
  object MenuMain: TActionMainMenuBar
    Left = 0
    Top = 0
    Width = 1280
    Height = 26
    UseSystemFont = False
    ActionManager = ActionManager1
    Caption = 'MenuMain'
    ColorMap.HighlightColor = clBtnHighlight
    ColorMap.UnusedColor = clWhite
    ColorMap.MenuColor = clMenu
    Font.Charset = GB2312_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = '宋体'
    Font.Style = []
    ParentBiDiMode = False
    Spacing = 0
  end
  object PanelToolBarHost: TPanel
    Left = 0
    Top = 26
    Width = 1280
    Height = 34
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitTop = 25
    object ToolBarBrowse: TToolBar
      Left = 0
      Top = 0
      Width = 1280
      Height = 34
      Align = alClient
      ButtonHeight = 20
      ButtonWidth = 85
      Caption = 'ToolBarBrowse'
      ParentShowHint = False
      ShowCaptions = True
      ShowHint = True
      TabOrder = 0
      object tbBOpenFolder: TToolButton
        Left = 0
        Top = 0
        Action = actOpenFolder
      end
      object tbBOpenFile: TToolButton
        Left = 85
        Top = 0
        Action = actOpenFile
      end
      object tbBNewTab: TToolButton
        Left = 170
        Top = 0
        Action = actNewBrowseTab
      end
      object tbBSep1: TToolButton
        Left = 255
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbBComputer: TToolButton
        Left = 263
        Top = 0
        Action = actComputer
      end
      object tbBUp: TToolButton
        Left = 348
        Top = 0
        Action = actGoUp
      end
      object tbBRefresh: TToolButton
        Left = 433
        Top = 0
        Action = actRefresh
      end
      object tbBSep2: TToolButton
        Left = 518
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbBSmaller: TToolButton
        Left = 526
        Top = 0
        Action = actThumbSmaller
      end
      object tbBBigger: TToolButton
        Left = 611
        Top = 0
        Action = actThumbBigger
      end
      object tbBSep3: TToolButton
        Left = 696
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbBView: TToolButton
        Left = 704
        Top = 0
        Action = actViewSelected
      end
      object tbBSep4: TToolButton
        Left = 789
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbBClose: TToolButton
        Left = 797
        Top = 0
        Action = actCloseTab
      end
      object tbBSep5: TToolButton
        Left = 882
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbBAbout: TToolButton
        Left = 890
        Top = 0
        Action = actAbout
      end
    end
    object ToolBarView: TToolBar
      Left = 0
      Top = 0
      Width = 1280
      Height = 34
      Align = alClient
      ButtonHeight = 20
      ButtonWidth = 79
      Caption = 'ToolBarView'
      Color = 2105376
      ParentColor = False
      ParentShowHint = False
      ShowCaptions = True
      ShowHint = True
      TabOrder = 1
      Visible = False
      object tbVBack: TToolButton
        Left = 0
        Top = 0
        Action = actBackToBrowse
      end
      object tbVPrev: TToolButton
        Left = 79
        Top = 0
        Action = actPrev
      end
      object tbVNext: TToolButton
        Left = 158
        Top = 0
        Action = actNext
      end
      object tbVSep1: TToolButton
        Left = 237
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbVFit: TToolButton
        Left = 245
        Top = 0
        Action = actFit
      end
      object tbVActual: TToolButton
        Left = 324
        Top = 0
        Action = actActual
      end
      object tbVZoomIn: TToolButton
        Left = 403
        Top = 0
        Action = actZoomIn
      end
      object tbVZoomOut: TToolButton
        Left = 482
        Top = 0
        Action = actZoomOut
      end
      object tbVSep2: TToolButton
        Left = 561
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbVRotateCW: TToolButton
        Left = 569
        Top = 0
        Action = actRotateCW
      end
      object tbVRotateCCW: TToolButton
        Left = 648
        Top = 0
        Action = actRotateCCW
      end
      object tbVSep3: TToolButton
        Left = 727
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbVSlide: TToolButton
        Left = 735
        Top = 0
        Action = actSlideShow
      end
      object tbVFull: TToolButton
        Left = 814
        Top = 0
        Action = actFullScreen
        Visible = False
      end
      object tbVSep4: TToolButton
        Left = 893
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbVSaveAs: TToolButton
        Left = 901
        Top = 0
        Action = actSaveAs
      end
      object tbVDelete: TToolButton
        Left = 980
        Top = 0
        Action = actDelete
      end
      object tbVSep5: TToolButton
        Left = 1059
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbVClose: TToolButton
        Left = 1067
        Top = 0
        Action = actCloseTab
      end
      object tbVSep6: TToolButton
        Left = 1146
        Top = 0
        Width = 8
        Style = tbsSeparator
      end
      object tbVAbout: TToolButton
        Left = 1154
        Top = 0
        Action = actAbout
      end
    end
  end
  object PanelTabs: TPanel
    Left = 0
    Top = 60
    Width = 1280
    Height = 36
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    ExplicitTop = 59
    object PageControl1: TPageControl
      Left = 0
      Top = 0
      Width = 1280
      Height = 36
      Align = alClient
      OwnerDraw = True
      PopupMenu = PopupMenuTabs
      TabOrder = 0
      OnChange = PageControl1Change
      OnDrawTab = PageControl1DrawTab
      OnMouseDown = PageControl1MouseDown
    end
  end
  object PanelAddress: TPanel
    Left = 0
    Top = 96
    Width = 1280
    Height = 24
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 2
    ExplicitWidth = 624
    object btnGo: TButton
      Left = 1184
      Top = 0
      Width = 48
      Height = 24
      Action = actGo
      Align = alRight
      TabOrder = 0
    end
    object btnUp: TButton
      Left = 1232
      Top = 0
      Width = 48
      Height = 24
      Action = actGoUp
      Align = alRight
      Caption = '上级'
      TabOrder = 1
    end
    object cbPath: TComboBox
      Left = 0
      Top = 0
      Width = 1184
      Height = 24
      Align = alClient
      Font.Charset = GB2312_CHARSET
      Font.Color = clWhite
      Font.Height = -16
      Font.Name = '宋体'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      OnKeyPress = cbPathKeyPress
      ExplicitWidth = 528
    end
  end
  object PanelBody: TPanel
    Left = 0
    Top = 120
    Width = 1280
    Height = 657
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 3
    ExplicitTop = 119
    ExplicitHeight = 658
    object Splitter2: TSplitter
      Left = 1030
      Top = 0
      Width = 5
      Height = 657
      Align = alRight
      Beveled = True
      MinSize = 150
      ResizeStyle = rsUpdate
      ExplicitHeight = 681
    end
    object PanelRight: TPanel
      Left = 1035
      Top = 0
      Width = 245
      Height = 657
      Align = alRight
      BevelOuter = bvNone
      TabOrder = 1
      ExplicitHeight = 658
      object PanelRightHead: TPanel
        Left = 0
        Top = 0
        Width = 245
        Height = 24
        Align = alTop
        Alignment = taLeftJustify
        BevelOuter = bvNone
        Caption = ' 当前图像框'
        Font.Charset = GB2312_CHARSET
        Font.Color = clWhite
        Font.Height = -12
        Font.Name = '宋体'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 0
      end
      object vleInfo: TValueListEditor
        Left = 0
        Top = 24
        Width = 245
        Height = 634
        Align = alClient
        DisplayOptions = [doColumnTitles, doAutoColResize]
        Strings.Strings = (
          '文件名=格式=尺寸=大小=修改时间=旋转=帧数=文件夹=')
        TabOrder = 1
        TitleCaptions.Strings = (
          '项目值')
        Visible = False
        ColWidths = (
          119
          120)
      end
    end
    object PanelCenter: TPanel
      Left = 0
      Top = 0
      Width = 1030
      Height = 657
      Align = alClient
      BevelOuter = bvNone
      TabOrder = 0
      ExplicitHeight = 658
      object PanelBrowse: TPanel
        Left = 0
        Top = 0
        Width = 1030
        Height = 657
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 0
        ExplicitHeight = 658
        object PanelBrowseHead: TPanel
          Left = 0
          Top = 0
          Width = 1030
          Height = 30
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 0
          object LabelThumbs: TLabel
            Left = 8
            Top = 8
            Width = 36
            Height = 12
            Caption = '缩略图'
          end
          object LabelSort: TLabel
            Left = 150
            Top = 8
            Width = 30
            Height = 12
            Caption = '排序:'
          end
          object LabelCount: TLabel
            Left = 300
            Top = 8
            Width = 66
            Height = 12
            Caption = '共 0 张图像'
          end
          object LabelBrowseHint: TLabel
            Left = 460
            Top = 8
            Width = 246
            Height = 12
            Caption = '双击进入子目录, ''..返回上级, 双击图像查看'
            Font.Charset = GB2312_CHARSET
            Font.Color = clWhite
            Font.Height = -12
            Font.Name = '宋体'
            Font.Style = []
            ParentFont = False
          end
          object cbThumbSize: TComboBox
            Left = 62
            Top = 4
            Width = 72
            Height = 20
            Style = csDropDownList
            ItemIndex = 2
            TabOrder = 0
            Text = '128'
            OnChange = cbThumbSizeChange
            Items.Strings = (
              '64'
              '96'
              '128'
              '160'
              '192')
          end
          object cbSort: TComboBox
            Left = 190
            Top = 4
            Width = 96
            Height = 20
            Style = csDropDownList
            ItemIndex = 0
            TabOrder = 1
            Text = '文件名'
            OnChange = cbSortChange
            Items.Strings = (
              '文件名大小修改时间类型')
          end
        end
        object lvBrowse: TVirtualStringTree
          Left = 0
          Top = 30
          Width = 1030
          Height = 627
          Align = alClient
          Color = 2105636
          DefaultNodeHeight = 16
          Header.AutoSizeIndex = 0
          Header.Height = 12
          Header.MainColumn = -1
          ParentShowHint = False
          PopupMenu = PopupMenuBrowse
          ShowHint = True
          TabOrder = 1
          OnBeforeCellPaint = VTListPaintCell
          OnDblClick = lvBrowseDblClick
          OnGetHint = VTGetHint
          OnKeyDown = VTListKeyDown
          OnMouseDown = lvBrowseMouseDown
          OnResize = VTListResize
          Touch.InteractiveGestures = [igPan, igPressAndTap]
          Touch.InteractiveGestureOptions = [igoPanSingleFingerHorizontal, igoPanSingleFingerVertical, igoPanInertia, igoPanGutter, igoParentPassthrough]
          ExplicitHeight = 628
          Columns = <>
        end
      end
      object PanelView: TPanel
        Left = 0
        Top = 0
        Width = 1030
        Height = 657
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 1
        Visible = False
        ExplicitHeight = 658
        object Splitter3: TSplitter
          Left = 0
          Top = 492
          Width = 1030
          Height = 5
          Cursor = crVSplit
          Align = alBottom
          Beveled = True
          MinSize = 80
          ResizeStyle = rsUpdate
          ExplicitTop = 516
          ExplicitWidth = 795
        end
        object ScrollBoxViewer: TScrollBox
          Left = 0
          Top = 0
          Width = 1030
          Height = 492
          HorzScrollBar.Tracking = True
          VertScrollBar.Tracking = True
          Align = alClient
          BevelOuter = bvNone
          BorderStyle = bsNone
          DoubleBuffered = True
          Color = 2105376
          ParentColor = False
          ParentDoubleBuffered = False
          PopupMenu = PopupMenuView
          TabOrder = 0
          OnMouseDown = ImageMainMouseDown
          OnMouseMove = ImageMainMouseMove
          OnMouseUp = ImageMainMouseUp
          OnMouseWheel = FormMouseWheel
          OnResize = ScrollBoxViewerResize
          ExplicitHeight = 493
          object ImageMain: TImage
            Left = 0
            Top = 0
            Width = 1
            Height = 1
            Cursor = crHandPoint
            AutoSize = True
            PopupMenu = PopupMenuView
            OnDblClick = ImageMainDblClick
            OnMouseDown = ImageMainMouseDown
            OnMouseMove = ImageMainMouseMove
            OnMouseUp = ImageMainMouseUp
          end
        end
        object PanelThumbs: TPanel
          Left = 0
          Top = 497
          Width = 1030
          Height = 130
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 1
          ExplicitTop = 498
          object PanelThumbsHead: TPanel
            Left = 0
            Top = 0
            Width = 1030
            Height = 24
            Align = alTop
            BevelOuter = bvNone
            TabOrder = 0
            object LabelFilm: TLabel
              Left = 8
              Top = 5
              Width = 84
              Height = 12
              Caption = '同文件夹缩略图'
            end
            object LabelFilmCount: TLabel
              Left = 150
              Top = 5
              Width = 90
              Height = 12
              Caption = '同文件夹共 0 张'
            end
          end
          object lvThumbs: TVirtualStringTree
            Left = 0
            Top = 24
            Width = 1030
            Height = 106
            Align = alClient
            Color = 2105636
            DefaultNodeHeight = 16
            Header.AutoSizeIndex = 0
            Header.Height = 12
            Header.MainColumn = -1
            ParentShowHint = False
            PopupMenu = PopupMenuThumbs
            ShowHint = True
            TabOrder = 1
            OnBeforeCellPaint = VTListPaintCell
            OnGetHint = VTGetHint
            OnKeyDown = VTListKeyDown
            OnResize = VTListResize
            Touch.InteractiveGestures = [igPan, igPressAndTap]
            Touch.InteractiveGestureOptions = [igoPanSingleFingerHorizontal, igoPanSingleFingerVertical, igoPanInertia, igoPanGutter, igoParentPassthrough]
            Columns = <>
          end
        end
        object PanelHint: TPanel
          Left = 0
          Top = 627
          Width = 1030
          Height = 30
          Align = alBottom
          BevelOuter = bvNone
          Color = 1579032
          Font.Charset = GB2312_CHARSET
          Font.Color = clWhite
          Font.Height = -16
          Font.Name = '宋体'
          Font.Style = []
          ParentBackground = False
          ParentFont = False
          TabOrder = 2
          Visible = False
          ExplicitTop = 628
        end
      end
    end
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 777
    Width = 1280
    Height = 23
    Panels = <
      item
        Width = 160
      end
      item
        Width = 220
      end
      item
        Width = 120
      end
      item
        Width = 160
      end
      item
        Width = 50
      end>
  end
  object ImageCollection1: TImageCollection
    Images = <
      item
        Name = 'doc'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000020000000200806000000737A7A
              F40000008149444154789C63601805231D30E29278FDE1C77F6A5A242AC081D5
              2E267A588ECF4C465C0A4B97DCA3AA03BA6394B0860413C30003A611EF001642
              21303F5B93A2404A9C7A7D88874022011F500A98686AFA5070000B2105A38930
              713411D218B01052309A08134713E1702F8A19E9D528C5D532662256212D2C1F
              05A300140200D96425A1DAC2423C0000000049454E44AE426082}
          end>
      end
      item
        Name = 'flip'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000020000000200806000000737A7A
              F4000000B749444154789CED57DB0DC3200CB42DA6E8389924A36512C6C91AA9
              FA574532F6D9505A95FB75EE01E6118816FE1D1C21D5E3BCB4DAB63F204DEE65
              1C0DC2BD8DD1101C317F17D6C27967A020E6687F3D9051E62FBEA775E211CB8C
              DC0A512C52C6DCC32D51F1ACB11AA026461F99AD82127A19438BB085ECD6149A
              0C5901E8DB5AB0392E9AA1013E0DD60ABD8E634B475091A8B906D10AF7B46808
              EF75CEA8504B2CF23D5B0134512FACF5C33FF1573CF25DB040B3F104E00E60F1
              7F6ED9B70000000049454E44AE426082}
          end>
      end
      item
        Name = 'nav'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000020000000200806000000737A7A
              F40000009549444154789CEDD7B10D80300C445173CA64CC44C108299889D540
              29902863DF596E7235E13FA58BD9DADAC4CEFB7A2C69A846C0F3710602DE036A
              0422870642050173588100FB03160116C022A0003008A800510494800FE18140
              0DF8434A01B30858E2FA7E6C65803E111F6B55E1941BE8CEB8141089CB00D1B8
              04C0C469001B1F6B55E1F00D7461DC0D50C7A797F92E58B3EABD95E239F86346
              87C60000000049454E44AE426082}
          end>
      end
      item
        Name = 'panel'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000020000000200806000000737A7A
              F40000006549444154789C63601805231D30A20BEC3B71E73F2D2D74B25041B1
              93896180010BB12EA514E00A59268601064CA30E6018E951C048EF72003D8731
              318CB472C069B095844CA30E60188D8201064CA30E60188D82C15A17ECA343AD
              0802039E0646C12800006F76143536EC45320000000049454E44AE426082}
          end>
      end
      item
        Name = 'play'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000020000000200806000000737A7A
              F4000000BC49444154789CED97410EC2300C04E3553E060F6AAFE50570A50FA2
              4F03718D6A92756C2244F71A79679A544A9BD2917F8F5886A6C7F2D4D6D6F38D
              EA142FB05544BCC1AC0822E12DF38884B7F4201A5EEB83A5EC7EBA760B7D1498
              1A9EDE22B1D70BBAA590E8DD0D789C3D2351F6838579488408588F0429208C44
              F686CFDB65DC0ECC24FC9D3C0AACEEC04ADEE72CBCECCFD47407588B7CEB32D2
              76176970A02DB0EF422D5A1F2C435EF0AA8087446D5E7EE2AB38F2BFE0481A9D
              17D8E751DD3E27F18C0000000049454E44AE426082}
          end>
      end
      item
        Name = 'sort'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000020000000200806000000737A7A
              F40000005249444154789C63601805A360148C74C0884FF2F5898AFFC418226A
              D181D71C7C8089618001D3403B60148C02466A64434AB225D340C701D3403B60
              140CCF5C404AAE60621860C034D00E1805A360148C020065AB0C1095C1021900
              00000049454E44AE426082}
          end>
      end
      item
        Name = 'stop'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000020000000200806000000737A7A
              F4000000B449444154789CED964D1240300C852B37AA53B1E324EC381547623A
              63613A1149C47FDFD6EBFBDE94643897F477655B0F86AA982C4179DBA32CB802
              4E65C215702A1BDCCD825715F04D67E25115F04B3005E07854057C148801381E
              7581B12E492006C3CEA80B50258EC083441F212758021717D80348E1AA02D602
              E901CE187E7B11C5EF7C6F444F5944416BF09112C031C5000CC8F1A80BAC0339
              63F8ED45642D785C817CE3EFD5425836708D67C09392C20DCCD01C56300CC290
              4B0000000049454E44AE426082}
          end>
      end
      item
        Name = 'zoom'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D4948445200000020000000200806000000737A7A
              F4000000C649444154789CED964B0EC330084461EED0B5EF7F2CD63D44BA8D22
              DBFC13A9EDEC1299E141706CA2BF7E5DEC0D10791FB3F763BCB815401689B320
              5C95380AC2DEE42B63CF5A13805C0CAD1579E350FD5DBD3300AD8AC8749F63B4
              19023D2C5457EFED02A2093463AB904D9E854026F9EAB91D604C66230A814850
              250476C69AE10EC2BA9BE025F6405804CDD462B6ABB0E42C9024C463C7B1058E
              E986BFDD0E82BBAE64D6EEB1154003B1EE86EB3AA6666910E806D03A836E8019
              44E69E9152D58EA2AFD2074AFD8829F1923B880000000049454E44AE426082}
          end>
      end>
    Left = 808
    Top = 288
  end
  object VirtualImageList1: TVirtualImageList
    Images = <>
    ImageCollection = ImageCollection1
    Width = 32
    Height = 32
    Left = 808
    Top = 208
  end
  object ActionManager1: TActionManager
    ActionBars = <
      item
        Items = <
          item
            Items = <
              item
                Tag = 3
                Action = actOpenFolder
                Caption = '打开文件夹(&O)...'
                ImageName = 'doc'
                ShortCut = 16463
              end
              item
                Tag = 1
                Action = actComputer
                Caption = '计算机(&P)'
                ImageName = 'doc'
              end
              item
                Tag = 3
                Action = actOpenFile
                Caption = '打开图片(&Q)...'
                ImageName = 'doc'
                ShortCut = 24655
              end
              item
                Tag = 3
                Action = actNewBrowseTab
                Caption = '新建浏览页签(&R)'
                ImageName = 'doc'
                ShortCut = 16468
              end
              item
                Caption = '-'
              end
              item
                Tag = 2
                Action = actSaveAs
                Caption = '另存为(&S)...'
                ImageName = 'doc'
                ShortCut = 16467
              end
              item
                Tag = 2
                Action = actCopyImage
                Caption = '复制图像(&T)'
                ImageName = 'doc'
                ShortCut = 24643
              end
              item
                Tag = 3
                Action = actCopyPath
                Caption = '复制文件路径(&U)'
                ImageName = 'doc'
              end
              item
                Tag = 3
                Action = actExplore
                Caption = '在资源管理器中显示(&V)'
                ImageName = 'nav'
              end
              item
                Caption = '-'
              end
              item
                Tag = 3
                Action = actDelete
                Caption = '删除到回收站(&W)'
                ImageName = 'stop'
                ShortCut = 16430
              end
              item
                Tag = 2
                Action = actBackToBrowse
                Caption = '返回浏览模式(&X)'
                ImageName = 'nav'
              end
              item
                Caption = '-'
              end
              item
                Tag = 3
                Action = actExit
                Caption = '退出(&Z)'
                ImageName = 'stop'
              end>
            Tag = 3
            Caption = '文件(&F)'
          end
          item
            Items = <
              item
                Tag = 3
                Action = actRefresh
                Caption = '刷新(&K)'
                ImageName = 'zoom'
                ShortCut = 116
              end
              item
                Tag = 1
                Action = actGoUp
                Caption = '上级文件夹(&L)'
                ImageName = 'nav'
              end
              item
                Tag = 1
                Action = actViewSelected
                Caption = '在新页签查看(&M)'
                ImageName = 'nav'
              end
              item
                Caption = '-'
              end
              item
                Items = <
                  item
                    Tag = 1
                    Action = actSize64
                    Caption = '&64 x 64'
                    ImageName = 'zoom'
                  end
                  item
                    Tag = 1
                    Action = actSize96
                    Caption = '&96 x 96'
                    ImageName = 'zoom'
                  end
                  item
                    Tag = 1
                    Action = actSize128
                    Caption = '&128 x 128'
                    ImageName = 'zoom'
                  end
                  item
                    Tag = 1
                    Action = actSize160
                    Caption = '16&0 x 160'
                    ImageName = 'zoom'
                  end
                  item
                    Tag = 1
                    Action = actSize192
                    Caption = '19&2 x 192'
                    ImageName = 'zoom'
                  end>
                Tag = 1
                Caption = '缩略图大小(&Z)'
              end
              item
                Items = <
                  item
                    Tag = 1
                    Action = actSortName
                    Caption = '按名称(&W)'
                    ImageName = 'sort'
                  end
                  item
                    Tag = 1
                    Action = actSortSize
                    Caption = '按大小(&X)'
                    ImageName = 'sort'
                  end
                  item
                    Tag = 1
                    Action = actSortDate
                    Caption = '按修改时间(&Y)'
                    ImageName = 'sort'
                  end
                  item
                    Tag = 1
                    Action = actSortType
                    Caption = '按文件类型(&Z)'
                    ImageName = 'sort'
                  end>
                Tag = 1
                Caption = '排序方式(&Y)'
              end
              item
                Caption = '-'
              end
              item
                Tag = 2
                Action = actFit
                Caption = '适应窗口(&N)'
                ImageName = 'zoom'
                ShortCut = 16432
              end
              item
                Tag = 2
                Action = actActual
                Caption = '实际大小 1:1(&1)'
                ImageName = 'zoom'
                ShortCut = 16433
              end
              item
                Tag = 2
                Action = actZoomIn
                Caption = '放大(&O)'
                ImageName = 'zoom'
                ShortCut = 16571
              end
              item
                Tag = 2
                Action = actZoomOut
                Caption = '缩小(&P)'
                ImageName = 'zoom'
                ShortCut = 16573
              end
              item
                Caption = '-'
              end
              item
                Tag = 2
                Action = actRotateCW
                Caption = '顺时针旋转(&Q)'
                ImageName = 'flip'
                ShortCut = 16466
              end
              item
                Tag = 2
                Action = actRotateCCW
                Caption = '逆时针旋转(&R)'
                ImageName = 'flip'
                ShortCut = 16460
              end
              item
                Caption = '-'
              end
              item
                Tag = 2
                Action = actPrev
                Caption = '上一张(&S)'
                ImageName = 'nav'
              end
              item
                Tag = 2
                Action = actNext
                Caption = '下一张(&T)'
                ImageName = 'nav'
              end
              item
                Tag = 2
                Action = actFirst
                Caption = '第一张(&U)'
                ImageName = 'nav'
              end
              item
                Tag = 2
                Action = actLast
                Caption = '最后一张(&V)'
                ImageName = 'nav'
              end
              item
                Caption = '-'
              end
              item
                Tag = 2
                Action = actSlideShow
                Caption = '幻灯片播放(&W)'
                ImageName = 'play'
                ShortCut = 117
              end
              item
                Visible = False
                Tag = 2
                Action = actFullScreen
                Caption = '全屏浏览(&X)'
                ImageName = 'play'
                ShortCut = 122
              end>
            Tag = 3
            Caption = '查看(&V)'
          end
          item
            Items = <
              item
                Tag = 2
                Action = actShowThumbs
                Caption = '缩略图条(&X)'
                ImageName = 'panel'
              end
              item
                Tag = 2
                Action = actShowInfo
                Caption = '图像信息面板(&Y)'
                ImageName = 'panel'
              end
              item
                Tag = 3
                Action = actShowStatus
                Caption = '状态栏(&Z)'
                ImageName = 'panel'
              end>
            Tag = 3
            Caption = '面板(&P)'
          end
          item
            Items = <
              item
                Tag = 3
                Action = actNewBrowseTab
                Caption = '新建浏览页签(&W)'
                ImageName = 'doc'
                ShortCut = 16468
              end
              item
                Tag = 3
                Action = actCloseTab
                Caption = '关闭当前页签(&X)'
                ImageName = 'stop'
                ShortCut = 16471
              end
              item
                Tag = 3
                Action = actCloseOthers
                Caption = '关闭其他页签(&Y)'
                ImageName = 'stop'
              end
              item
                Tag = 3
                Action = actCloseAll
                Caption = '关闭所有页签(&Z)'
                ImageName = 'stop'
              end>
            Tag = 3
            Caption = '页签(&T)'
          end
          item
            Items = <
              item
                Tag = 3
                Action = actAbout
                Caption = '关于(&Z)...'
                ImageName = 'panel'
                ShortCut = 112
              end>
            Tag = 3
            Caption = '帮助(&H)'
          end>
        Tag = 3
        ActionBar = MenuMain
        AutoSize = False
      end>
    Images = VirtualImageList1
    Left = 320
    Top = 184
    StyleName = 'Standard'
    object actOpenFolder: TAction
      Category = '文件'
      Caption = '打开文件夹...'
      Hint = '打开文件夹 (Ctrl+O)'
      ImageName = 'doc'
      ShortCut = 16463
      OnExecute = actOpenFolderExecute
    end
    object actOpenFile: TAction
      Category = '文件'
      Caption = '打开图片...'
      Hint = '打开图片并新建查看页签'
      ImageName = 'doc'
      ShortCut = 24655
      OnExecute = actOpenFileExecute
    end
    object actNewBrowseTab: TAction
      Category = '页签'
      Caption = '新建浏览页签'
      Hint = '新建浏览页签 (Ctrl+T)'
      ImageName = 'doc'
      ShortCut = 16468
      OnExecute = actNewBrowseTabExecute
    end
    object actCloseTab: TAction
      Category = '页签'
      Caption = '关闭当前页签'
      Hint = '关闭当前页签 (Ctrl+W)'
      ImageName = 'stop'
      ShortCut = 16471
      OnExecute = actCloseTabExecute
    end
    object actCloseOthers: TAction
      Category = '页签'
      Caption = '关闭其他页签'
      ImageName = 'stop'
      OnExecute = actCloseOthersExecute
    end
    object actCloseAll: TAction
      Category = '页签'
      Caption = '关闭所有页签'
      ImageName = 'stop'
      OnExecute = actCloseAllExecute
    end
    object actExit: TAction
      Category = '文件'
      Caption = '退出'
      Hint = '退出程序'
      ImageName = 'stop'
      OnExecute = actExitExecute
    end
    object actRefresh: TAction
      Category = '浏览'
      Caption = '刷新'
      Hint = '刷新当前文件夹 (F5)'
      ImageName = 'zoom'
      ShortCut = 116
      OnExecute = actRefreshExecute
    end
    object actViewSelected: TAction
      Category = '浏览'
      Caption = '在新页签查看'
      Hint = '双击缩略图或按 Enter，在新页签中查看'
      ImageName = 'nav'
      OnExecute = actViewSelectedExecute
    end
    object actBackToBrowse: TAction
      Category = '查看'
      Caption = '返回浏览模式'
      Hint = '切回缩略图浏览页签'
      ImageName = 'nav'
      OnExecute = actBackToBrowseExecute
    end
    object actGo: TAction
      Category = '浏览'
      Caption = '转到'
      Hint = '转到地址栏中的文件夹'
      ImageName = 'nav'
      OnExecute = actGoExecute
    end
    object actGoUp: TAction
      Category = '浏览'
      Caption = '上级文件夹'
      Hint = '打开上级文件夹 (Backspace)'
      ImageName = 'nav'
      OnExecute = actGoUpExecute
    end
    object actComputer: TAction
      Category = '浏览'
      Caption = '计算机'
      Hint = '跳到本机磁盘 (根目录)'
      ImageName = 'doc'
      OnExecute = actComputerExecute
    end
    object actPrev: TAction
      Category = '查看'
      Caption = '上一张'
      Hint = '上一张 (左方向键 / 滚轮上)'
      ImageName = 'nav'
      OnExecute = actPrevExecute
    end
    object actNext: TAction
      Category = '查看'
      Caption = '下一张'
      Hint = '下一张 (右方向键 / 滚轮下)'
      ImageName = 'nav'
      OnExecute = actNextExecute
    end
    object actFirst: TAction
      Category = '查看'
      Caption = '第一张'
      Hint = '第一张 (Ctrl+Home)'
      ImageName = 'nav'
      OnExecute = actFirstExecute
    end
    object actLast: TAction
      Category = '查看'
      Caption = '最后一张'
      Hint = '最后一张 (Ctrl+End)'
      ImageName = 'nav'
      OnExecute = actLastExecute
    end
    object actFit: TAction
      Category = '显示'
      Caption = '适应窗口'
      Hint = '适应窗口 (Ctrl+0)'
      ImageName = 'zoom'
      ShortCut = 16432
      OnExecute = actFitExecute
    end
    object actActual: TAction
      Category = '显示'
      Caption = '实际大小 1:1'
      Hint = '实际大小 1:1 (Ctrl+1)'
      ImageName = 'zoom'
      ShortCut = 16433
      OnExecute = actActualExecute
    end
    object actZoomIn: TAction
      Category = '显示'
      Caption = '放大'
      Hint = '放大 (Ctrl++ / +)'
      ImageName = 'zoom'
      ShortCut = 16571
      OnExecute = actZoomInExecute
    end
    object actZoomOut: TAction
      Category = '显示'
      Caption = '缩小'
      Hint = '缩小 (Ctrl+- / -)'
      ImageName = 'zoom'
      ShortCut = 16573
      OnExecute = actZoomOutExecute
    end
    object actRotateCW: TAction
      Category = '显示'
      Caption = '顺时针旋转'
      Hint = '顺时针旋转 90 度 (Ctrl+R)'
      ImageName = 'flip'
      ShortCut = 16466
      OnExecute = actRotateCWExecute
    end
    object actRotateCCW: TAction
      Category = '显示'
      Caption = '逆时针旋转'
      Hint = '逆时针旋转 90 度 (Ctrl+L)'
      ImageName = 'flip'
      ShortCut = 16460
      OnExecute = actRotateCCWExecute
    end
    object actSlideShow: TAction
      Category = '显示'
      AutoCheck = True
      Caption = '幻灯片播放'
      Hint = '幻灯片播放 (F6)'
      ImageName = 'play'
      ShortCut = 117
      OnExecute = actSlideShowExecute
    end
    object actFullScreen: TAction
      Category = '显示'
      AutoCheck = True
      Caption = '全屏浏览'
      Hint = '全屏浏览 (F11)'
      ImageName = 'play'
      ShortCut = 122
      OnExecute = actFullScreenExecute
    end
    object actDelete: TAction
      Category = '文件'
      Caption = '删除到回收站'
      Hint = '删除到回收站 (Ctrl+Delete)'
      ImageName = 'stop'
      ShortCut = 16430
      OnExecute = actDeleteExecute
    end
    object actSaveAs: TAction
      Category = '文件'
      Caption = '另存为...'
      Hint = '另存为 PNG / JPEG / BMP (Ctrl+S)'
      ImageName = 'doc'
      ShortCut = 16467
      OnExecute = actSaveAsExecute
    end
    object actCopyImage: TAction
      Category = '文件'
      Caption = '复制图像'
      Hint = '复制图像到剪贴板 (Ctrl+Shift+C)'
      ImageName = 'doc'
      ShortCut = 24643
      OnExecute = actCopyImageExecute
    end
    object actCopyPath: TAction
      Category = '文件'
      Caption = '复制文件路径'
      Hint = '复制文件路径'
      ImageName = 'doc'
      OnExecute = actCopyPathExecute
    end
    object actExplore: TAction
      Category = '文件'
      Caption = '在资源管理器中显示'
      Hint = '在资源管理器中显示'
      ImageName = 'nav'
      OnExecute = actExploreExecute
    end
    object actShowThumbs: TAction
      Category = '面板'
      AutoCheck = True
      Caption = '缩略图条'
      Hint = '显示 / 隐藏底部缩略图条（查看模式）'
      ImageName = 'panel'
      OnExecute = actPanelsExecute
    end
    object actShowInfo: TAction
      Category = '面板'
      AutoCheck = True
      Caption = '图像信息面板'
      Hint = '显示 / 隐藏图像信息面板（查看模式）'
      ImageName = 'panel'
      OnExecute = actPanelsExecute
    end
    object actShowStatus: TAction
      Category = '面板'
      AutoCheck = True
      Caption = '状态栏'
      Checked = True
      Hint = '显示 / 隐藏状态栏'
      ImageName = 'panel'
      OnExecute = actPanelsExecute
    end
    object actSortName: TAction
      Category = '排序'
      AutoCheck = True
      Caption = '按名称'
      Checked = True
      GroupIndex = 1
      ImageName = 'sort'
      OnExecute = actSortExecute
    end
    object actSortSize: TAction
      Category = '排序'
      AutoCheck = True
      Caption = '按大小'
      GroupIndex = 1
      ImageName = 'sort'
      OnExecute = actSortExecute
    end
    object actSortDate: TAction
      Category = '排序'
      AutoCheck = True
      Caption = '按修改时间'
      GroupIndex = 1
      ImageName = 'sort'
      OnExecute = actSortExecute
    end
    object actSortType: TAction
      Category = '排序'
      AutoCheck = True
      Caption = '按文件类型'
      GroupIndex = 1
      ImageName = 'sort'
      OnExecute = actSortExecute
    end
    object actSize64: TAction
      Tag = 64
      Category = '缩略图'
      AutoCheck = True
      Caption = '64 x 64'
      GroupIndex = 2
      ImageName = 'zoom'
      OnExecute = actThumbSizeExecute
    end
    object actSize96: TAction
      Tag = 96
      Category = '缩略图'
      AutoCheck = True
      Caption = '96 x 96'
      GroupIndex = 2
      ImageName = 'zoom'
      OnExecute = actThumbSizeExecute
    end
    object actSize128: TAction
      Tag = 128
      Category = '缩略图'
      AutoCheck = True
      Caption = '128 x 128'
      Checked = True
      GroupIndex = 2
      ImageName = 'zoom'
      OnExecute = actThumbSizeExecute
    end
    object actSize160: TAction
      Tag = 160
      Category = '缩略图'
      AutoCheck = True
      Caption = '160 x 160'
      GroupIndex = 2
      ImageName = 'zoom'
      OnExecute = actThumbSizeExecute
    end
    object actSize192: TAction
      Tag = 192
      Category = '缩略图'
      AutoCheck = True
      Caption = '192 x 192'
      GroupIndex = 2
      ImageName = 'zoom'
      OnExecute = actThumbSizeExecute
    end
    object actThumbSmaller: TAction
      Category = '缩略图'
      Caption = '缩小缩略图'
      Hint = '缩小缩略图尺寸'
      ImageName = 'zoom'
      OnExecute = actThumbStepExecute
    end
    object actThumbBigger: TAction
      Category = '缩略图'
      Caption = '放大缩略图'
      Hint = '放大缩略图尺寸'
      ImageName = 'zoom'
      OnExecute = actThumbStepExecute
    end
    object actProperties: TAction
      Caption = '属性'
      Hint = '查看选中图像的属性'
      ImageName = 'doc'
      ShortCut = 32781
      OnExecute = actPropertiesExecute
    end
    object actAbout: TAction
      Category = '帮助'
      Caption = '关于...'
      Hint = '关于本程序 (F1)'
      ImageName = 'panel'
      ShortCut = 112
      OnExecute = actAboutExecute
    end
  end
  object ImageListBrowse: TImageList
    ColorDepth = cd32Bit
    Height = 128
    Width = 128
    Left = 640
    Top = 48
  end
  object ImageListThumbs: TImageList
    ColorDepth = cd32Bit
    Height = 128
    Width = 128
    Left = 680
    Top = 48
  end
  object TimerThumbs: TTimer
    Enabled = False
    Interval = 40
    OnTimer = TimerThumbsTimer
    Left = 720
    Top = 48
  end
  object TimerRepaint: TTimer
    Enabled = False
    Interval = 120
    OnTimer = TimerRepaintTimer
    Left = 760
    Top = 80
  end
  object TimerSlide: TTimer
    Enabled = False
    Interval = 3000
    OnTimer = TimerSlideTimer
    Left = 760
    Top = 48
  end
  object TimerHint: TTimer
    Enabled = False
    Interval = 2200
    OnTimer = TimerHintTimer
    Left = 800
    Top = 48
  end
  object OpenDialog1: TOpenDialog
    Filter = '图像文件|*.*'
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Title = '打开图片'
    Left = 840
    Top = 48
  end
  object FileOpenDialog1: TFileOpenDialog
    FavoriteLinks = <>
    FileTypes = <>
    Options = [fdoPickFolders, fdoForceFileSystem, fdoPathMustExist]
    Title = '选择文件夹'
    Left = 880
    Top = 48
  end
  object SaveDialog1: TSaveDialog
    DefaultExt = 'png'
    Filter = 'PNG 图像 (*.png)|*.png'
    Options = [ofOverwritePrompt, ofHideReadOnly, ofPathMustExist, ofEnableSizing]
    Title = '另存为'
    Left = 920
    Top = 48
  end
  object PopupMenuBrowse: TPopupMenu
    OwnerDraw = True
    OnPopup = PopupMenuBrowsePopup
    Left = 600
    Top = 170
    object miPbView: TMenuItem
      Action = actViewSelected
    end
    object miPbOpenFolder: TMenuItem
      Caption = '打开文件夹'
      OnClick = miPbOpenFolderClick
    end
    object miPbSep0: TMenuItem
      Caption = '-'
    end
    object miPbCopyPath: TMenuItem
      Action = actCopyPath
    end
    object miPbExplore: TMenuItem
      Action = actExplore
    end
    object miPbSep1: TMenuItem
      Caption = '-'
    end
    object miPbProperties: TMenuItem
      Action = actProperties
    end
    object miPbDelete: TMenuItem
      Action = actDelete
    end
  end
  object PopupMenuThumbs: TPopupMenu
    Left = 600
    Top = 210
    object miPtCopyPath: TMenuItem
      Action = actCopyPath
    end
    object miPtExplore: TMenuItem
      Action = actExplore
    end
    object miPtSep1: TMenuItem
      Caption = '-'
    end
    object miPtDelete: TMenuItem
      Action = actDelete
    end
    object miPtSaveAs: TMenuItem
      Action = actSaveAs
    end
    object miPtProperties: TMenuItem
      Action = actProperties
    end
  end
  object PopupMenuTabs: TPopupMenu
    OwnerDraw = True
    Left = 600
    Top = 250
    object miTabNew: TMenuItem
      Action = actNewBrowseTab
    end
    object miTabClose: TMenuItem
      Action = actCloseTab
    end
    object miTabCloseOthers: TMenuItem
      Action = actCloseOthers
    end
    object miTabCloseAll: TMenuItem
      Action = actCloseAll
    end
  end
  object PopupMenuView: TPopupMenu
    OwnerDraw = True
    Left = 600
    Top = 290
    object miPvBack: TMenuItem
      Action = actBackToBrowse
    end
    object miPvSep1: TMenuItem
      Caption = '-'
    end
    object miPvPrev: TMenuItem
      Action = actPrev
    end
    object miPvNext: TMenuItem
      Action = actNext
    end
    object miPvSep2: TMenuItem
      Caption = '-'
    end
    object miPvFit: TMenuItem
      Action = actFit
    end
    object miPvActual: TMenuItem
      Action = actActual
    end
    object miPvZoomIn: TMenuItem
      Action = actZoomIn
    end
    object miPvZoomOut: TMenuItem
      Action = actZoomOut
    end
    object miPvRotateCW: TMenuItem
      Action = actRotateCW
    end
    object miPvRotateCCW: TMenuItem
      Action = actRotateCCW
    end
    object miPvSep3: TMenuItem
      Caption = '-'
    end
    object miPvSlide: TMenuItem
      Action = actSlideShow
      AutoCheck = True
    end
    object miPvFull: TMenuItem
      Action = actFullScreen
      AutoCheck = True
      Visible = False
    end
    object miPvSep4: TMenuItem
      Caption = '-'
    end
    object miPvSaveAs: TMenuItem
      Action = actSaveAs
    end
    object miPvCopyImage: TMenuItem
      Action = actCopyImage
    end
    object miPvCopyPath: TMenuItem
      Action = actCopyPath
    end
    object miPvExplore: TMenuItem
      Action = actExplore
    end
    object miPvSep5: TMenuItem
      Caption = '-'
    end
    object miPvProperties: TMenuItem
      Action = actProperties
    end
    object miPvDelete: TMenuItem
      Action = actDelete
    end
    object miPvSep6: TMenuItem
      Caption = '-'
    end
    object miPvClose: TMenuItem
      Action = actCloseTab
    end
  end
end

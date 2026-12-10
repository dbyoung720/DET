object frmVideoPlayer: TfrmVideoPlayer
  Left = 0
  Top = 0
  Caption = '视频播放器 1.0'
  ClientHeight = 525
  ClientWidth = 884
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  PopupMenu = pmMain
  Position = poScreenCenter
  TextHeight = 13
  object barMain: TActionMainMenuBar
    Left = 0
    Top = 0
    Width = 884
    Height = 31
    UseSystemFont = False
    ActionManager = ActionManager1
    Caption = 'barMain'
    Color = clMenuBar
    ColorMap.DisabledFontColor = 7171437
    ColorMap.HighlightColor = clWhite
    ColorMap.BtnSelectedFont = clBlack
    ColorMap.UnusedColor = clWhite
    EdgeInner = esNone
    EdgeOuter = esNone
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clBlack
    Font.Height = -22
    Font.Name = 'Microsoft YaHei'
    Font.Style = [fsBold]
    HorzMargin = 8
    Spacing = 24
    VertMargin = 4
    ExplicitWidth = 878
  end
  object PnlVideo: TPanel
    Left = 0
    Top = 31
    Width = 884
    Height = 438
    Align = alClient
    BevelOuter = bvNone
    Caption = 'PnlVideo'
    Color = clBlack
    ParentBackground = False
    TabOrder = 1
    ExplicitWidth = 878
    ExplicitHeight = 421
  end
  object PnlBottom: TPanel
    Left = 0
    Top = 469
    Width = 884
    Height = 56
    Align = alBottom
    BevelOuter = bvNone
    Caption = 'PnlBottom'
    Color = 2829099
    ParentBackground = False
    ShowCaption = False
    TabOrder = 2
    ExplicitTop = 452
    ExplicitWidth = 878
    DesignSize = (
      884
      56)
    object LblTime: TLabel
      Left = 800
      Top = 14
      Width = 66
      Height = 13
      Anchors = [akTop, akRight]
      Caption = '00:00 / 00:00'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
    end
    object LblState: TLabel
      Left = 8
      Top = 34
      Width = 700
      Height = 18
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -11
      Font.Name = 'Tahoma'
      Font.Style = []
      ParentFont = False
    end
    object SeekBar: TTrackBar
      Left = 8
      Top = 6
      Width = 673
      Height = 24
      Anchors = [akLeft, akTop, akRight]
      Max = 1000
      TabOrder = 0
      ThumbLength = 12
    end
    object BtnPlay: TButton
      Left = 701
      Top = 7
      Width = 40
      Height = 26
      Anchors = [akTop, akRight]
      Caption = '◀'
      TabOrder = 1
    end
    object BtnStop: TButton
      Left = 745
      Top = 7
      Width = 40
      Height = 26
      Anchors = [akTop, akRight]
      Caption = '■'
      TabOrder = 2
    end
  end
  object ActionManager1: TActionManager
    ActionBars = <
      item
        Items = <
          item
            Items = <
              item
                Action = actOpenVideo
              end
              item
                Action = actOpenSubtitle
              end
              item
                Caption = '-'
              end
              item
                Action = actExit
              end>
            Caption = '&文件'
          end
          item
            Items = <
              item
                Action = actPlayPause
              end
              item
                Action = actStop
              end
              item
                Caption = '-'
              end
              item
                Action = actSeekBack5
              end
              item
                Action = actSeekFwd5
              end
              item
                Action = actSeekBack30
              end
              item
                Action = actSeekFwd30
              end
              item
                Caption = '-'
              end
              item
                Items = <
                  item
                    Action = actRate025
                    ImageIndex = 0
                    ImageName = 'blank'
                  end
                  item
                    Action = actRate050
                    ImageIndex = 0
                    ImageName = 'blank'
                  end
                  item
                    Action = actRate075
                    ImageIndex = 0
                    ImageName = 'blank'
                  end
                  item
                    Action = actRate100
                    ImageIndex = 1
                    ImageName = 'check'
                  end
                  item
                    Action = actRate125
                    ImageIndex = 0
                    ImageName = 'blank'
                  end
                  item
                    Action = actRate150
                    ImageIndex = 0
                    ImageName = 'blank'
                  end
                  item
                    Action = actRate200
                    ImageIndex = 0
                    ImageName = 'blank'
                  end
                  item
                    Action = actRate300
                    ImageIndex = 0
                    ImageName = 'blank'
                  end
                  item
                    Action = actRate400
                    ImageIndex = 0
                    ImageName = 'blank'
                  end>
                Caption = '&倍速'
              end
              item
                Action = actSpeedUp
              end
              item
                Action = actSpeedDown
              end
              item
                Action = actSpeedReset
                ShortCut = 16466
              end
              item
                Caption = '-'
              end
              item
                Action = actFullScreen
                ShortCut = 122
              end>
            Caption = '&播放'
          end
          item
            Items = <
              item
                Action = actVideoTrack
              end
              item
                Caption = '-'
              end
              item
                Items = <
                  item
                    Action = actRenderVMR9
                  end
                  item
                    Action = actRenderEVR
                  end>
                Caption = '&渲染器'
              end
              item
                Caption = '-'
              end
              item
                Action = actLavVideoCfg
              end>
            Caption = '&视频'
          end
          item
            Items = <
              item
                Action = actAudioTrack
              end
              item
                Caption = '-'
              end
              item
                Action = actVolumeUp
              end
              item
                Action = actVolumeDown
              end
              item
                Action = actMute
              end
              item
                Caption = '-'
              end
              item
                Action = actLavAudioCfg
              end>
            Caption = '&音频'
          end
          item
            Items = <
              item
                Action = actSubtitleTrack
              end
              item
                Caption = '-'
              end
              item
                Action = actSubCloseExt
              end
              item
                Caption = '-'
              end
              item
                Action = actSubDelayPlus
              end
              item
                Action = actSubDelayMinus
              end
              item
                Caption = '-'
              end
              item
                Action = actSubGrow
                ShortCut = 114
              end
              item
                Action = actSubShrink
                ShortCut = 113
              end>
            Caption = '&字幕'
          end>
        ActionBar = barMain
      end>
    Images = VirtualImageList1
    Left = 64
    Top = 160
    StyleName = 'Platform Default'
    object actPlayPause: TAction
      Tag = 101
      Category = '播放'
      Caption = '&播放/暂停(空格键)'
      OnExecute = FormMenuCommand
    end
    object actStop: TAction
      Tag = 102
      Category = '播放'
      Caption = '&停止'
      OnExecute = FormMenuCommand
    end
    object actSeekBack5: TAction
      Tag = 103
      Category = '播放'
      Caption = '&后退 5 秒'
      OnExecute = FormMenuCommand
    end
    object actSeekFwd5: TAction
      Tag = 104
      Category = '播放'
      Caption = '&快进 5 秒'
      OnExecute = FormMenuCommand
    end
    object actSeekBack30: TAction
      Tag = 105
      Category = '播放'
      Caption = '&后退 30 秒'
      OnExecute = FormMenuCommand
    end
    object actSeekFwd30: TAction
      Tag = 106
      Category = '播放'
      Caption = '&快进 30 秒'
      OnExecute = FormMenuCommand
    end
    object actRate025: TAction
      Tag = 107
      Category = '倍速'
      Caption = '&0.25x'
      ImageIndex = 0
      ImageName = 'blank'
      OnExecute = FormMenuCommand
    end
    object actRate050: TAction
      Tag = 108
      Category = '倍速'
      Caption = '0.&50x'
      ImageIndex = 0
      ImageName = 'blank'
      OnExecute = FormMenuCommand
    end
    object actRate075: TAction
      Tag = 109
      Category = '倍速'
      Caption = '0.&75x'
      ImageIndex = 0
      ImageName = 'blank'
      OnExecute = FormMenuCommand
    end
    object actRate100: TAction
      Tag = 110
      Category = '倍速'
      Caption = '&1.00x'
      ImageIndex = 1
      ImageName = 'check'
      OnExecute = FormMenuCommand
    end
    object actRate125: TAction
      Tag = 111
      Category = '倍速'
      Caption = '1.&25x'
      ImageIndex = 0
      ImageName = 'blank'
      OnExecute = FormMenuCommand
    end
    object actRate150: TAction
      Tag = 112
      Category = '倍速'
      Caption = '1.50&x'
      ImageIndex = 0
      ImageName = 'blank'
      OnExecute = FormMenuCommand
    end
    object actRate200: TAction
      Tag = 113
      Category = '倍速'
      Caption = '2.00x'
      ImageIndex = 0
      ImageName = 'blank'
      OnExecute = FormMenuCommand
    end
    object actRate300: TAction
      Tag = 114
      Category = '倍速'
      Caption = '&3.00x'
      ImageIndex = 0
      ImageName = 'blank'
      OnExecute = FormMenuCommand
    end
    object actRate400: TAction
      Tag = 115
      Category = '倍速'
      Caption = '&4.00x'
      ImageIndex = 0
      ImageName = 'blank'
      OnExecute = FormMenuCommand
    end
    object actSpeedUp: TAction
      Tag = 116
      Category = '播放'
      Caption = '&加速（+）'
      OnExecute = FormMenuCommand
    end
    object actSpeedDown: TAction
      Tag = 117
      Category = '播放'
      Caption = '&减速（-）'
      OnExecute = FormMenuCommand
    end
    object actSpeedReset: TAction
      Tag = 118
      Category = '播放'
      Caption = '&重置速度'
      ShortCut = 16466
      OnExecute = FormMenuCommand
    end
    object actFullScreen: TAction
      Tag = 119
      Category = '播放'
      Caption = '&全屏（F11 / 双击）'
      ShortCut = 122
      OnExecute = FormMenuCommand
    end
    object actVideoTrack: TAction
      Tag = 120
      Category = '视频'
      Caption = '&视频轨'
      OnExecute = FormMenuCommand
    end
    object actRenderVMR9: TAction
      Tag = 121
      Category = '渲染器'
      Caption = 'VMR9 窗口模式（兼容性好）(&V)'
      OnExecute = FormMenuCommand
    end
    object actRenderEVR: TAction
      Tag = 122
      Category = '渲染器'
      Caption = 'EVR（支持解码器原生输出）(&E)'
      OnExecute = FormMenuCommand
    end
    object actLavVideoCfg: TAction
      Tag = 123
      Category = '视频'
      Caption = 'LAV 视频解码器配置…(&L)'
      OnExecute = FormMenuCommand
    end
    object actAudioTrack: TAction
      Tag = 124
      Category = '音频'
      Caption = '&音频轨'
      OnExecute = FormMenuCommand
    end
    object actVolumeUp: TAction
      Tag = 125
      Category = '音频'
      Caption = '&音量 +（上）'
      OnExecute = FormMenuCommand
    end
    object actVolumeDown: TAction
      Tag = 126
      Category = '音频'
      Caption = '&音量 -（下）'
      OnExecute = FormMenuCommand
    end
    object actMute: TAction
      Tag = 127
      Category = '音频'
      Caption = '&静音'
      OnExecute = FormMenuCommand
    end
    object actLavAudioCfg: TAction
      Tag = 128
      Category = '音频'
      Caption = 'LAV 音频解码器配置…(&L)'
      OnExecute = FormMenuCommand
    end
    object actOpenVideo: TAction
      Tag = 129
      Category = '文件'
      Caption = '&打开视频文件...'
      OnExecute = FormMenuCommand
    end
    object actOpenSubtitle: TAction
      Tag = 130
      Category = '文件'
      Caption = '&打开字幕文件...'
      OnExecute = FormMenuCommand
    end
    object actExit: TAction
      Tag = 131
      Category = '文件'
      Caption = '&关闭'
      OnExecute = FormMenuCommand
    end
    object actSubtitleTrack: TAction
      Tag = 132
      Category = '字幕'
      Caption = '&字幕轨（内嵌）'
      OnExecute = FormMenuCommand
    end
    object actSubCloseExt: TAction
      Tag = 133
      Category = '字幕'
      Caption = '&关闭外挂字幕'
      OnExecute = FormMenuCommand
    end
    object actSubDelayPlus: TAction
      Tag = 134
      Category = '字幕'
      Caption = '&字幕延迟 +100ms'
      OnExecute = FormMenuCommand
    end
    object actSubDelayMinus: TAction
      Tag = 135
      Category = '字幕'
      Caption = '&字幕延迟 -100ms'
      OnExecute = FormMenuCommand
    end
    object actSubGrow: TAction
      Tag = 136
      Category = '字幕'
      Caption = '&字幕增大（F3）'
      ShortCut = 114
      OnExecute = FormMenuCommand
    end
    object actSubShrink: TAction
      Tag = 137
      Category = '字幕'
      Caption = '&字幕减小（F2）'
      ShortCut = 113
      OnExecute = FormMenuCommand
    end
  end
  object pmMain: TPopupMenu
    AutoHotkeys = maManual
    Left = 64
    Top = 232
  end
  object ImageCollection1: TImageCollection
    Images = <
      item
        Name = 'blank'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D49484452000000140000001408060000008D891D
              0D0000003049444154789CEDCCB11100300C0231CCFE43E752BAE63BA3013492
              462093D9D73067E0581AE60C1C4BC39C8143C7C3078B3400299189F328000000
              0049454E44AE426082}
          end>
      end
      item
        Name = 'check'
        SourceImages = <
          item
            Image.Data = {
              89504E470D0A1A0A0000000D49484452000000140000001408060000008D891D
              0D0000006F4944415478DACDD24D0E0031040650EEE7B873BF4E6633E90FFD50
              8BDAB4095E44301507DF073ED4FEBF109F813D760CCED85DA0817D4F1CDC6035
              A08C460C04D38DE0744F19CC06B562948760DFE49C6EDDA1D6A885D8BBF7EDCA
              89E9204253A0850A3EB37D013AA530988872F0059955261547F2C1C000000000
              49454E44AE426082}
          end>
      end>
    Left = 176
    Top = 168
  end
  object VirtualImageList1: TVirtualImageList
    AutoFill = True
    Images = <
      item
        CollectionIndex = 0
        CollectionName = 'blank'
        Name = 'blank'
      end
      item
        CollectionIndex = 1
        CollectionName = 'check'
        Name = 'check'
      end>
    ImageCollection = ImageCollection1
    Width = 20
    Height = 20
    Left = 176
    Top = 232
  end
  object FTimer: TTimer
    Enabled = False
    Interval = 100
    Left = 64
    Top = 319
  end
end

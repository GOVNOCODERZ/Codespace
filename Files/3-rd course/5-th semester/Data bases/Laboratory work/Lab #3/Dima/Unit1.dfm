object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Form1'
  ClientHeight = 441
  ClientWidth = 973
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = MainMenu1
  TextHeight = 15
  object Label1: TLabel
    Left = 0
    Top = 300
    Width = 973
    Height = 15
    Align = alBottom
    Alignment = taCenter
    Caption = #1057#1086#1089#1090#1072#1074' '#1086#1087#1077#1088#1072#1094#1080#1080
    ExplicitWidth = 95
  end
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 973
    Height = 300
    ActivePage = Операции
    Align = alClient
    TabOrder = 0
    ExplicitWidth = 971
    ExplicitHeight = 292
    object TabSheet1: TTabSheet
      Caption = #1057#1086#1089#1090#1086#1103#1085#1080#1077' '#1089#1082#1083#1072#1076#1072
      object DBGrid1: TDBGrid
        Left = 0
        Top = 0
        Width = 965
        Height = 270
        Align = alClient
        DataSource = DataModule2.DS_Q_v_storage
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
      end
    end
    object Операции: TTabSheet
      Caption = #1054#1087#1077#1088#1072#1094#1080#1080
      ImageIndex = 1
      object DBGrid2: TDBGrid
        Left = 0
        Top = 41
        Width = 965
        Height = 229
        Align = alClient
        DataSource = DataModule2.DS_Q_v_goods_operations
        PopupMenu = PopupMenu1
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
      end
      object Panel1: TPanel
        Left = 0
        Top = 0
        Width = 965
        Height = 41
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 1
        ExplicitWidth = 963
        object RadioGroup1: TRadioGroup
          Left = 0
          Top = 0
          Width = 385
          Height = 41
          Align = alLeft
          Caption = #1042#1099#1073#1086#1088' '#1086#1087#1077#1088#1072#1094#1080#1081
          Columns = 3
          ItemIndex = 0
          Items.Strings = (
            #1042#1089#1077' '#1086#1087#1077#1088#1072#1094#1080#1080
            #1055#1088#1086#1076#1072#1078#1080
            #1055#1086#1089#1090#1072#1074#1082#1080)
          TabOrder = 0
          OnClick = RadioGroup1Click
        end
      end
    end
  end
  object DBGrid3: TDBGrid
    AlignWithMargins = True
    Left = 3
    Top = 318
    Width = 967
    Height = 120
    Align = alBottom
    DataSource = DataModule2.DS_Q_v_operation_goods_list
    TabOrder = 1
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
    Columns = <
      item
        Expanded = False
        FieldName = 'tgName'
        Width = 74
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'gcName'
        Width = 246
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'ocCount'
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'gcCost'
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'ogcFCost'
        Visible = True
      end>
  end
  object MainMenu1: TMainMenu
    Left = 136
    Top = 256
    object N1: TMenuItem
      Caption = #1060#1072#1081#1083
      object N2: TMenuItem
        Caption = #1042#1099#1093#1086#1076
        OnClick = N2Click
      end
    end
    object N3: TMenuItem
      Caption = #1055#1086#1089#1090#1072#1074#1097#1080#1082#1080
      OnClick = N3Click
    end
    object N4: TMenuItem
      Caption = #1059#1087#1088#1072#1074#1083#1077#1085#1080#1077' '#1090#1086#1074#1072#1088#1072#1084#1080
      OnClick = N4Click
    end
  end
  object PopupMenu1: TPopupMenu
    Left = 480
    Top = 240
    object N5: TMenuItem
      Caption = #1054#1092#1086#1088#1084#1080#1090#1100' '#1087#1088#1086#1076#1072#1078#1091
      OnClick = N5Click
    end
    object N6: TMenuItem
      Caption = #1054#1092#1086#1088#1084#1080#1090#1100' '#1087#1086#1089#1090#1072#1074#1082#1091
      OnClick = N6Click
    end
    object N7: TMenuItem
      Caption = #1056#1077#1076#1072#1082#1090#1080#1088#1086#1074#1072#1090#1100' '#1086#1087#1077#1088#1072#1094#1080#1102
      OnClick = N7Click
    end
  end
end

object Form5: TForm5
  Left = 0
  Top = 0
  Caption = #1056#1077#1076#1072#1082#1090#1080#1088#1086#1074#1072#1085#1080#1077' '#1086#1087#1077#1088#1072#1094#1080#1081
  ClientHeight = 520
  ClientWidth = 624
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCloseQuery = FormCloseQuery
  TextHeight = 15
  object P_EditOperationInfo: TPanel
    Left = 0
    Top = 0
    Width = 624
    Height = 65
    Align = alTop
    TabOrder = 0
    object GB_DateTime: TGroupBox
      AlignWithMargins = True
      Left = 4
      Top = 4
      Width = 269
      Height = 57
      Align = alLeft
      Caption = #1044#1072#1090#1072' '#1080' '#1074#1088#1077#1084#1103' '#1086#1087#1077#1088#1072#1094#1080#1080
      TabOrder = 0
      ExplicitHeight = 49
      object DatePicker1: TDateTimePicker
        Left = 2
        Top = 17
        Width = 95
        Height = 38
        Align = alLeft
        Date = 46339.00000000000000000
        Time = 0.65425818286894350
        TabOrder = 0
        ExplicitHeight = 20
      end
      object TimePicker1: TTimePicker
        Left = 97
        Top = 17
        Height = 38
        Align = alLeft
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -20
        Font.Name = 'Segoe UI'
        Font.Style = []
        TabOrder = 1
        Time = 46339.65453642361000000
        TimeFormat = 'hh:mm:ss'
        ExplicitLeft = 16
        ExplicitTop = 40
        ExplicitHeight = 32
      end
    end
    object GB_Supplier: TGroupBox
      Left = 276
      Top = 1
      Width = 347
      Height = 63
      Align = alClient
      Caption = #1056#1077#1076#1072#1082#1090#1080#1088#1086#1074#1072#1085#1080#1077' '#1087#1086#1089#1090#1072#1074#1097#1080#1082#1072
      TabOrder = 1
      ExplicitLeft = 410
      ExplicitTop = 21
      ExplicitWidth = 185
      ExplicitHeight = 39
      object DBL_supplier: TDBLookupComboBox
        Left = 2
        Top = 17
        Width = 197
        Height = 23
        Align = alLeft
        DataField = 'IDsc'
        DataSource = DataModule2.DS_T_operations
        KeyField = 'IDsc'
        ListField = 'scName'
        ListSource = DataModule2.DS_T_suppliers_catalog
        TabOrder = 0
        ExplicitLeft = 232
        ExplicitTop = 20
      end
    end
    object B_ModifyOperationInfo: TButton
      Left = 481
      Top = 17
      Width = 115
      Height = 26
      Caption = #1048#1079#1084#1077#1085#1080#1090#1100' '#1076#1072#1085#1085#1099#1077
      TabOrder = 2
      OnClick = B_ModifyOperationInfoClick
    end
  end
  object DBGrid1: TDBGrid
    Left = 0
    Top = 65
    Width = 624
    Height = 319
    Align = alClient
    DataSource = DataModule2.DS_Q_v_operation_goods_list
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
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
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'gcName'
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
  object P_BaseControl: TPanel
    Left = 0
    Top = 384
    Width = 624
    Height = 65
    Align = alBottom
    TabOrder = 2
    ExplicitLeft = -12
    ExplicitTop = 417
    object DBText1: TDBText
      Left = 536
      Top = 6
      Width = 87
      Height = 19
      DataField = 'oFullCost'
      DataSource = DataModule2.DS_Q_v_operations_fullcost
    end
    object Label1: TLabel
      Left = 424
      Top = 6
      Width = 129
      Height = 41
      Caption = #1055#1086#1083#1085#1072#1103' '#1089#1090#1086#1080#1084#1086#1089#1090#1100
    end
    object B_ModifyGoods: TButton
      Left = 135
      Top = 6
      Width = 129
      Height = 35
      Caption = #1056#1077#1076#1072#1082#1090#1080#1088#1086#1074#1072#1090#1100' '#1079#1072#1087#1080#1089#1100
      TabOrder = 0
      OnClick = B_ModifyGoodsClick
    end
    object B_DeleteGoods: TButton
      Left = 270
      Top = 6
      Width = 99
      Height = 35
      Caption = #1059#1076#1072#1083#1080#1090#1100' '#1079#1072#1087#1080#1089#1100
      TabOrder = 1
      OnClick = B_DeleteGoodsClick
    end
    object B_AppendGoods: TButton
      Left = 0
      Top = 6
      Width = 129
      Height = 35
      Caption = #1044#1086#1073#1072#1074#1080#1090#1100' '#1090#1086#1074#1072#1088
      TabOrder = 2
      OnClick = B_AppendGoodsClick
    end
    object B_CompleteModifyOperation: TButton
      Left = 456
      Top = 24
      Width = 155
      Height = 32
      Caption = #1047#1072#1074#1077#1088#1096#1080#1090#1100' '#1086#1092#1086#1088#1084#1083#1077#1085#1080#1077
      TabOrder = 3
      OnClick = B_CompleteModifyOperationClick
    end
  end
  object P_ModifyData: TPanel
    Left = 0
    Top = 449
    Width = 624
    Height = 71
    Align = alBottom
    TabOrder = 3
    Visible = False
    ExplicitLeft = -1
    ExplicitTop = 446
    object Label2: TLabel
      Left = 7
      Top = 12
      Width = 122
      Height = 19
      Caption = #1053#1072#1079#1074#1072#1085#1080#1077' '#1090#1086#1074#1072#1088#1072
    end
    object Label3: TLabel
      Left = 392
      Top = 16
      Width = 65
      Height = 15
      Caption = #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086
    end
    object DBL_goods_selector: TDBLookupComboBox
      Left = 7
      Top = 37
      Width = 379
      Height = 23
      DataField = 'IDgc'
      DataSource = DataModule2.DS_T_op_goods_list
      KeyField = 'IDgc'
      ListField = 'sNameCost'
      ListSource = DataModule2.DS_Q_v_selector_goods
      TabOrder = 0
    end
    object DBEdit1: TDBEdit
      Left = 392
      Top = 38
      Width = 58
      Height = 23
      DataField = 'ocCount'
      DataSource = DataModule2.DS_T_op_goods_list
      TabOrder = 1
    end
    object B_SaveData: TButton
      Left = 456
      Top = 38
      Width = 75
      Height = 25
      Caption = #1057#1086#1093#1088#1072#1085#1080#1090#1100
      TabOrder = 2
      OnClick = B_SaveDataClick
    end
    object B_CancelModify: TButton
      Left = 537
      Top = 38
      Width = 75
      Height = 25
      Caption = #1054#1090#1084#1077#1085#1072
      TabOrder = 3
      OnClick = B_CancelModifyClick
    end
  end
end

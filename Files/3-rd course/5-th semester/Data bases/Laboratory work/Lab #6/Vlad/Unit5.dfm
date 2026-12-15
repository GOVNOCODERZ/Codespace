object Form5: TForm5
  Left = 0
  Top = 0
  Caption = 'Form5'
  ClientHeight = 441
  ClientWidth = 624
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  OnCloseQuery = FormCloseQuery
  OnShow = FormShow
  TextHeight = 15
  object P_EditOperationInfo: TPanel
    Left = 0
    Top = 0
    Width = 624
    Height = 49
    Align = alTop
    TabOrder = 0
    object GB_DateTime: TGroupBox
      Left = 0
      Top = -32
      Width = 417
      Height = 105
      Caption = #1044#1072#1090#1072' '#1080' '#1074#1088#1077#1084#1103' '#1086#1087#1077#1088#1072#1094#1080#1080
      TabOrder = 0
      object TimePicker1: TTimePicker
        Left = 3
        Top = 49
        Width = 129
        Height = 25
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        TabOrder = 0
        Time = 46352.723170266200000000
        TimeFormat = 'hh:mm:ss'
        OnChange = DatePicker1Change
      end
      object DatePicker1: TDatePicker
        Left = 138
        Top = 49
        Width = 125
        Height = 25
        Date = 46352.000000000000000000
        DateFormat = 'dd/mm/yyyy'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Segoe UI'
        Font.Style = []
        TabOrder = 1
        OnChange = DatePicker1Change
      end
    end
    object GB_Supplier: TGroupBox
      Left = 269
      Top = -24
      Width = 228
      Height = 105
      Caption = #1056#1077#1076#1072#1082#1090#1080#1088#1086#1074#1072#1085#1080#1077' '#1087#1086#1089#1090#1072#1074#1097#1080#1082#1072
      TabOrder = 1
      object DBL_supplier: TDBLookupComboBox
        Left = 6
        Top = 42
        Width = 211
        Height = 23
        DataField = 'IDsc'
        DataSource = DataModule2.DS_T_operations
        KeyField = 'IDsc'
        ListField = 'scName'
        ListSource = DataModule2.DS_T_suppliers_catalog
        TabOrder = 0
      end
    end
    object B_ModifyOperationInfo: TButton
      Left = 503
      Top = 2
      Width = 107
      Height = 40
      Caption = #1048#1079#1084#1077#1085#1080#1090#1100' '#1076#1072#1085#1085#1099#1077
      TabOrder = 2
      OnClick = B_ModifyOperationInfoClick
    end
  end
  object P_BaseControl: TPanel
    Left = 0
    Top = 311
    Width = 624
    Height = 73
    Align = alBottom
    TabOrder = 1
    object Label1: TLabel
      Left = 433
      Top = 7
      Width = 103
      Height = 15
      Caption = #1055#1086#1083#1085#1072#1103' '#1089#1090#1086#1080#1084#1086#1089#1090#1100
    end
    object DBText1: TDBText
      Left = 545
      Top = 7
      Width = 65
      Height = 17
      DataField = 'oFullCost'
      DataSource = DataModule2.DS_Q_v_operations_fullcost
    end
    object B_AppendGoods: TButton
      Left = 16
      Top = 8
      Width = 97
      Height = 25
      Caption = #1044#1086#1073#1072#1074#1080#1090#1100' '#1090#1086#1074#1072#1088
      TabOrder = 0
      OnClick = B_AppendGoodsClick
    end
    object B_ModifyGoods: TButton
      Left = 119
      Top = 8
      Width = 129
      Height = 25
      Caption = #1056#1077#1076#1072#1082#1090#1080#1088#1086#1074#1072#1090#1100' '#1079#1072#1087#1080#1089#1100
      TabOrder = 1
      OnClick = B_ModifyGoodsClick
    end
    object B_DeleteGoods: TButton
      Left = 254
      Top = 8
      Width = 123
      Height = 25
      Caption = #1059#1076#1072#1083#1080#1090#1100' '#1079#1072#1087#1080#1089#1100
      TabOrder = 2
      OnClick = B_DeleteGoodsClick
    end
    object B_CompleteModifyOperation: TButton
      Left = 433
      Top = 40
      Width = 162
      Height = 25
      Caption = #1047#1072#1074#1077#1088#1096#1080#1090#1100' '#1086#1092#1086#1088#1084#1083#1077#1085#1080#1077
      TabOrder = 3
      OnClick = B_CompleteModifyOperationClick
    end
  end
  object StaticText1: TStaticText
    Left = 8
    Top = 2
    Width = 133
    Height = 19
    Caption = #1044#1072#1090#1072' '#1080' '#1074#1088#1077#1084#1103' '#1086#1087#1077#1088#1072#1094#1080#1080
    TabOrder = 2
  end
  object StaticText2: TStaticText
    Left = 275
    Top = 2
    Width = 163
    Height = 19
    Caption = #1056#1077#1076#1072#1082#1090#1080#1088#1086#1074#1072#1085#1080#1077' '#1087#1086#1089#1090#1072#1074#1097#1080#1082#1072
    TabOrder = 3
  end
  object P_ModifyData: TPanel
    Left = 0
    Top = 384
    Width = 624
    Height = 57
    Align = alBottom
    TabOrder = 4
    Visible = False
    object Label2: TLabel
      Left = 404
      Top = 6
      Width = 65
      Height = 15
      Caption = #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086
    end
    object Label3: TLabel
      Left = 16
      Top = 6
      Width = 92
      Height = 15
      Caption = #1053#1072#1079#1074#1072#1085#1080#1077' '#1090#1086#1074#1072#1088#1072
    end
    object DBText2: TDBText
      Left = 481
      Top = 6
      Width = 151
      Height = 15
      AutoSize = True
      DataField = 'sCount'
      DataSource = DataModule2.DS_Q_v_selector_goods
    end
    object DBL_goods_selector: TDBLookupComboBox
      Left = 21
      Top = 27
      Width = 377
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
      Top = 27
      Width = 83
      Height = 23
      DataField = 'ocCount'
      DataSource = DataModule2.DS_T_op_goods_list
      TabOrder = 1
    end
    object B_SaveData: TButton
      Left = 481
      Top = 26
      Width = 60
      Height = 25
      Caption = #1057#1086#1093#1088#1072#1085#1080#1090#1100
      TabOrder = 2
      OnClick = B_SaveDataClick
    end
    object B_CancelModify: TButton
      Left = 553
      Top = 26
      Width = 58
      Height = 25
      Caption = #1054#1090#1084#1077#1085#1072
      TabOrder = 3
      OnClick = B_CancelModifyClick
    end
  end
  object DBGrid1: TDBGrid
    Left = 0
    Top = 49
    Width = 624
    Height = 262
    Align = alClient
    DataSource = DataModule2.DS_Q_v_operation_goods_list
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
    ReadOnly = True
    TabOrder = 5
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
    Columns = <
      item
        Expanded = False
        FieldName = 'ocCount'
        Title.Caption = #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'gcName'
        Title.Caption = #1053#1072#1079#1074#1072#1085#1080#1077
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'gcCost'
        Title.Caption = #1062#1077#1085#1072' '#1077#1076'.'
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'tgName'
        Title.Caption = #1058#1080#1087' '#1090#1086#1074#1072#1088#1072
        Visible = True
      end
      item
        Expanded = False
        FieldName = 'ogcFCost'
        Title.Caption = #1057#1090#1086#1080#1084#1086#1089#1090#1100
        Visible = True
      end>
  end
end

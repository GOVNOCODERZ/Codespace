object Form4: TForm4
  Left = 0
  Top = 0
  Caption = 'Form4'
  ClientHeight = 441
  ClientWidth = 824
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  TextHeight = 15
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 824
    Height = 441
    ActivePage = TabSheet1
    Align = alClient
    TabOrder = 0
    ExplicitWidth = 822
    ExplicitHeight = 433
    object TabSheet1: TTabSheet
      Caption = 'TabSheet1'
      object Label1: TLabel
        Left = 0
        Top = 283
        Width = 816
        Height = 15
        Align = alBottom
        Caption = #1054#1087#1080#1089#1072#1085#1080#1077': '
        ExplicitWidth = 61
      end
      object DBText1: TDBText
        AlignWithMargins = True
        Left = 3
        Top = 301
        Width = 810
        Height = 15
        Align = alBottom
        AutoSize = True
        DataField = 'gcDescription'
        DataSource = DataModule2.DS_T_goods_catalog
        WordWrap = True
        ExplicitWidth = 264
      end
      object DBGrid2: TDBGrid
        Left = 0
        Top = 0
        Width = 816
        Height = 242
        Align = alClient
        DataSource = DataModule2.DS_Q_v_goods_catalog
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        Columns = <
          item
            Expanded = False
            FieldName = 'gcName'
            Title.Caption = #1053#1072#1079#1074#1072#1085#1080#1077
            Width = 310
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
            FieldName = 'gcCost'
            Title.Caption = #1062#1077#1085#1072
            Visible = True
          end>
      end
      object InsertEditDeletePanel: TPanel
        Left = 0
        Top = 242
        Width = 816
        Height = 41
        Align = alBottom
        Caption = 'InsertEditDeletePanel'
        TabOrder = 1
        ExplicitTop = 234
        ExplicitWidth = 814
        object InsertButton: TButton
          Left = 270
          Top = 10
          Width = 75
          Height = 25
          Caption = #1042#1089#1090#1072#1074#1080#1090#1100
          TabOrder = 0
          OnClick = InsertButtonClick
        end
        object EditButton: TButton
          Left = 351
          Top = 10
          Width = 75
          Height = 25
          Caption = #1048#1079#1084#1077#1085#1080#1090#1100
          TabOrder = 1
          OnClick = EditButtonClick
        end
        object DeleteButton: TButton
          Left = 432
          Top = 10
          Width = 75
          Height = 25
          Caption = #1059#1076#1072#1083#1080#1090#1100
          TabOrder = 2
          OnClick = DeleteButtonClick
        end
      end
      object PanelToInputValues: TPanel
        Left = 0
        Top = 319
        Width = 816
        Height = 92
        Align = alBottom
        Caption = 'PanelToInputValues'
        ShowCaption = False
        TabOrder = 2
        Visible = False
        ExplicitTop = 311
        ExplicitWidth = 814
        object Label2: TLabel
          Left = 16
          Top = 3
          Width = 21
          Height = 15
          Caption = #1058#1080#1087
        end
        object Label3: TLabel
          Left = 207
          Top = 3
          Width = 52
          Height = 15
          Caption = #1053#1072#1079#1074#1072#1085#1080#1077
        end
        object Label4: TLabel
          Left = 682
          Top = 3
          Width = 28
          Height = 15
          Caption = #1062#1077#1085#1072
        end
        object Label5: TLabel
          Left = 16
          Top = 64
          Width = 55
          Height = 15
          Caption = #1054#1087#1080#1089#1072#1085#1080#1077
        end
        object DBLookupComboBox1: TDBLookupComboBox
          Left = 16
          Top = 24
          Width = 145
          Height = 23
          DataField = 'IDtg'
          DataSource = DataModule2.DS_T_goods_catalog
          KeyField = 'IDtg'
          ListField = 'tgName'
          ListSource = DataModule2.DS_T_type_goods
          TabOrder = 0
        end
        object DBEdit1: TDBEdit
          Left = 207
          Top = 24
          Width = 434
          Height = 23
          DataField = 'gcName'
          DataSource = DataModule2.DS_T_goods_catalog
          TabOrder = 1
        end
        object DBEdit2: TDBEdit
          Left = 682
          Top = 24
          Width = 121
          Height = 23
          DataField = 'gcCost'
          DataSource = DataModule2.DS_T_goods_catalog
          TabOrder = 2
        end
        object DBEdit3: TDBEdit
          Left = 77
          Top = 62
          Width = 532
          Height = 23
          DataField = 'gcDescription'
          DataSource = DataModule2.DS_T_goods_catalog
          TabOrder = 3
        end
        object PostButton: TButton
          Left = 647
          Top = 59
          Width = 75
          Height = 25
          Caption = #1047#1072#1087#1086#1084#1085#1080#1090#1100
          TabOrder = 4
          OnClick = PostButtonClick
        end
        object CancelButton: TButton
          Left = 728
          Top = 59
          Width = 75
          Height = 25
          Caption = #1054#1090#1084#1077#1085#1080#1090#1100
          TabOrder = 5
          OnClick = CancelButtonClick
        end
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'TabSheet2'
      ImageIndex = 1
      object DBGrid1: TDBGrid
        Left = 0
        Top = 0
        Width = 816
        Height = 411
        Align = alClient
        DataSource = DataModule2.DS_T_type_goods
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
      end
    end
  end
end

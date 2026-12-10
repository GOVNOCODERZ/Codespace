object Form4: TForm4
  Left = 0
  Top = 0
  Caption = 'Form4'
  ClientHeight = 552
  ClientWidth = 1234
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesigned
  TextHeight = 15
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 1234
    Height = 552
    ActivePage = TabSheet1
    Align = alClient
    TabOrder = 0
    ExplicitWidth = 985
    object TabSheet1: TTabSheet
      Caption = 'TabSheet1'
      object Panel1: TPanel
        Left = 984
        Top = 0
        Width = 242
        Height = 522
        Align = alRight
        TabOrder = 0
        ExplicitLeft = 885
        object Goods_Image: TDBImage
          AlignWithMargins = True
          Left = 4
          Top = 4
          Width = 234
          Height = 220
          Align = alTop
          DataField = 'gcPhoto'
          DataSource = DataModule2.DS_T_goods_catalog
          Proportional = True
          Stretch = True
          TabOrder = 0
          ExplicitWidth = 232
        end
      end
      object PanelLeft: TPanel
        Left = 0
        Top = 0
        Width = 984
        Height = 522
        Align = alClient
        BevelOuter = bvNone
        TabOrder = 1
        object DBGrid1: TDBGrid
          Left = 0
          Top = 0
          Width = 984
          Height = 219
          Align = alClient
          DataSource = DataModule2.DS_Q_v_goods_catalog
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
          ReadOnly = True
          TabOrder = 0
          TitleFont.Charset = DEFAULT_CHARSET
          TitleFont.Color = clWindowText
          TitleFont.Height = -12
          TitleFont.Name = 'Segoe UI'
          TitleFont.Style = []
          Columns = <
            item
              Expanded = False
              FieldName = 'tgName'
              Title.Caption = #1058#1080#1087' '#1090#1086#1074#1072#1088#1072
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'gcName'
              Title.Caption = #1053#1072#1079#1074#1072#1085#1080#1077
              Width = 562
              Visible = True
            end
            item
              Expanded = False
              FieldName = 'gcCost'
              Title.Caption = #1062#1077#1085#1072
              Width = 73
              Visible = True
            end>
        end
        object InsertEditDeletePanel: TPanel
          Left = 0
          Top = 360
          Width = 984
          Height = 162
          Align = alBottom
          TabOrder = 1
          ExplicitTop = 256
          ExplicitWidth = 1226
          object DBText1: TDBText
            AlignWithMargins = True
            Left = 4
            Top = 128
            Width = 976
            Height = 15
            Align = alBottom
            AutoSize = True
            DataField = 'gcDescription'
            DataSource = DataModule2.DS_T_goods_catalog
            WordWrap = True
            ExplicitWidth = 45
          end
          object Label1: TLabel
            Left = 1
            Top = 146
            Width = 982
            Height = 15
            Align = alBottom
            Caption = #1054#1087#1080#1089#1072#1085#1080#1077
            ExplicitWidth = 55
          end
          object InsertButton: TButton
            Left = 4
            Top = 8
            Width = 152
            Height = 38
            Caption = #1042#1089#1090#1072#1074#1080#1090#1100
            TabOrder = 0
            OnClick = InsertButtonClick
          end
          object EditButton: TButton
            Left = 162
            Top = 8
            Width = 151
            Height = 38
            Caption = #1048#1079#1084#1077#1085#1080#1090#1100
            TabOrder = 1
            OnClick = EditButtonClick
          end
          object DeleteButton: TButton
            Left = 319
            Top = 8
            Width = 150
            Height = 38
            Caption = #1059#1076#1072#1083#1080#1090#1100
            TabOrder = 2
            OnClick = DeleteButtonClick
          end
          object E_dFormat: TEdit
            Left = 696
            Top = 14
            Width = 121
            Height = 23
            TabOrder = 3
            Text = '#.00 '#8381
          end
          object B_setFormat: TButton
            Left = 837
            Top = 12
            Width = 115
            Height = 25
            Caption = #1055#1088#1080#1084#1077#1085#1080#1090#1100' '#1092#1086#1088#1084#1072#1090
            TabOrder = 4
            OnClick = B_setFormatClick
          end
          object GroupBox1: TGroupBox
            Left = 467
            Top = 70
            Width = 485
            Height = 70
            Caption = #1060#1080#1083#1100#1090#1088' '#1087#1086' '#1094#1077#1085#1077
            TabOrder = 5
            object Label6: TLabel
              Left = 16
              Top = 32
              Width = 46
              Height = 15
              Caption = #1059#1089#1083#1086#1074#1080#1077
            end
            object Label7: TLabel
              Left = 160
              Top = 32
              Width = 53
              Height = 15
              Caption = #1047#1085#1072#1095#1077#1085#1080#1077
            end
            object ComboCostCondition: TComboBox
              Left = 74
              Top = 29
              Width = 71
              Height = 23
              Style = csDropDownList
              ItemIndex = 0
              TabOrder = 0
              Text = '>'
              OnChange = ComboCostConditionChange
              Items.Strings = (
                '>'
                '>='
                '='
                '<>'
                '<'
                '<=')
            end
            object SpinCostValue: TSpinEdit
              Left = 235
              Top = 30
              Width = 121
              Height = 24
              MaxValue = 0
              MinValue = 0
              TabOrder = 1
              Value = 0
              OnChange = SpinCostValueChange
            end
            object ChkCostFilter: TCheckBox
              Left = 368
              Top = 32
              Width = 97
              Height = 17
              Caption = #1042#1082#1083#1102#1095#1080#1090#1100
              TabOrder = 2
              OnClick = ChkCostFilterClick
            end
          end
        end
        object PanelToInputValues: TPanel
          Left = 0
          Top = 219
          Width = 984
          Height = 141
          Align = alBottom
          TabOrder = 2
          Visible = False
          ExplicitTop = 256
          object Label2: TLabel
            Left = 24
            Top = 14
            Width = 60
            Height = 15
            Caption = #1058#1080#1087' '#1090#1086#1074#1072#1088#1072
          end
          object Label3: TLabel
            Left = 185
            Top = 14
            Width = 52
            Height = 15
            Caption = #1053#1072#1079#1074#1072#1085#1080#1077
          end
          object Label4: TLabel
            Left = 773
            Top = 14
            Width = 28
            Height = 15
            Caption = #1062#1077#1085#1072
          end
          object Label5: TLabel
            Left = 24
            Top = 64
            Width = 58
            Height = 15
            Caption = #1054#1087#1080#1089#1072#1085#1080#1077':'
          end
          object DBLookupComboBox1: TDBLookupComboBox
            Left = 24
            Top = 35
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
            Left = 185
            Top = 35
            Width = 568
            Height = 23
            DataField = 'gcName'
            DataSource = DataModule2.DS_T_goods_catalog
            TabOrder = 1
          end
          object DBEdit2: TDBEdit
            Left = 773
            Top = 35
            Width = 197
            Height = 23
            DataField = 'gcCost'
            DataSource = DataModule2.DS_T_goods_catalog
            TabOrder = 2
          end
          object DBEdit3: TDBEdit
            Left = 185
            Top = 64
            Width = 568
            Height = 23
            DataField = 'gcDescription'
            DataSource = DataModule2.DS_T_goods_catalog
            TabOrder = 3
          end
          object PostButton: TButton
            Left = 773
            Top = 86
            Width = 101
            Height = 43
            Caption = #1047#1072#1087#1086#1084#1085#1080#1090#1100
            TabOrder = 4
            OnClick = PostButtonClick
          end
          object CancelButton: TButton
            Left = 880
            Top = 86
            Width = 98
            Height = 43
            Caption = #1054#1090#1084#1077#1085#1080#1090#1100
            TabOrder = 5
            OnClick = CancelButtonClick
          end
          object B_SetImage: TButton
            Left = 185
            Top = 93
            Width = 128
            Height = 42
            Caption = #1053#1072#1079#1085#1072#1095#1080#1090#1100' '#1082#1072#1088#1090#1080#1085#1082#1091
            TabOrder = 6
            OnClick = B_SetImageClick
          end
          object B_ClearImage: TButton
            Left = 335
            Top = 93
            Width = 117
            Height = 42
            Caption = #1054#1095#1080#1089#1090#1080#1090#1100' '#1082#1072#1088#1090#1080#1085#1082#1091
            TabOrder = 7
            OnClick = B_ClearImageClick
          end
        end
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'TabSheet2'
      ImageIndex = 1
      object DBGrid2: TDBGrid
        Left = 0
        Top = 0
        Width = 1226
        Height = 522
        Align = alClient
        DataSource = DataModule2.DS_T_type_goods
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        Columns = <
          item
            Expanded = False
            FieldName = 'IDtg'
            Title.Caption = 'ID '#1082#1072#1090#1077#1075#1086#1088#1080#1080
            Visible = True
          end
          item
            Expanded = False
            FieldName = 'tgName'
            Title.Caption = #1053#1072#1079#1074#1072#1085#1080#1077' '#1082#1072#1090#1077#1075#1086#1088#1080#1080
            Visible = True
          end>
      end
    end
  end
  object OpenPictureDialog1: TOpenPictureDialog
    Left = 472
    Top = 344
  end
end

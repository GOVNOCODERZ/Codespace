object Form6: TForm6
  Left = 0
  Top = 0
  Caption = 'Form6'
  ClientHeight = 441
  ClientWidth = 624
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
    Width = 624
    Height = 441
    ActivePage = TabSheet3
    Align = alClient
    TabOrder = 0
    object TabSheet1: TTabSheet
      Caption = #1057#1088#1077#1076#1085#1103#1103' '#1094#1077#1085#1072
      object DBChart1: TDBChart
        Left = 0
        Top = 0
        Width = 616
        Height = 411
        Title.Text.Strings = (
          'TDBChart')
        Legend.Visible = False
        Align = alClient
        TabOrder = 0
        ExplicitLeft = 112
        ExplicitTop = 80
        ExplicitWidth = 400
        ExplicitHeight = 250
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object Series1: TBarSeries
          Marks.Style = smsValue
          Marks.OnTop = True
          DataSource = DataModule2.Q_avg_cost_by_type
          XLabelsSource = 'tgName'
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Bar'
          YValues.Order = loNone
          YValues.ValueSource = 'avgCost'
        end
      end
    end
    object TabSheet2: TTabSheet
      Caption = #1055#1088#1086#1076#1072#1078#1080' '#1087#1086' '#1076#1085#1103#1084
      ImageIndex = 1
      object DBChart2: TDBChart
        Left = 0
        Top = 0
        Width = 616
        Height = 411
        Title.Text.Strings = (
          'TDBChart')
        LeftAxis.Automatic = False
        LeftAxis.AutomaticMinimum = False
        Align = alClient
        TabOrder = 0
        ExplicitLeft = 112
        ExplicitTop = 80
        ExplicitWidth = 400
        ExplicitHeight = 250
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object Series2: TLineSeries
          DataSource = DataModule2.Q_sales_by_days
          Brush.BackColor = clDefault
          Pointer.InflateMargins = True
          Pointer.Style = psRectangle
          XValues.DateTime = True
          XValues.Name = 'X'
          XValues.Order = loAscending
          XValues.ValueSource = 'oSaleDate'
          YValues.Name = 'Y'
          YValues.Order = loNone
          YValues.ValueSource = 'oDayCost'
        end
      end
    end
    object TabSheet3: TTabSheet
      Caption = #1057#1082#1083#1072#1076
      ImageIndex = 2
      object DBChart3: TDBChart
        Left = 0
        Top = 0
        Width = 616
        Height = 411
        Title.Text.Strings = (
          #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086' '#1090#1086#1074#1072#1088#1072' '#1085#1072' '#1089#1082#1083#1072#1076#1077)
        BottomAxis.Title.Caption = #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086', '#1096#1090'.'
        LeftAxis.Title.Caption = #1053#1072#1080#1084#1077#1085#1086#1074#1072#1085#1080#1077' '#1090#1077#1082#1089#1090#1072
        Legend.Visible = False
        Align = alClient
        TabOrder = 0
        ExplicitLeft = 112
        ExplicitTop = 80
        ExplicitWidth = 400
        ExplicitHeight = 250
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object Panel1: TPanel
          Left = 1
          Top = 1
          Width = 614
          Height = 41
          Align = alTop
          TabOrder = 0
          ExplicitLeft = 216
          ExplicitTop = 184
          ExplicitWidth = 185
          object Label1: TLabel
            Left = 47
            Top = 10
            Width = 137
            Height = 15
            Caption = #1059#1082#1072#1078#1080#1090#1077' '#1090#1080#1087' '#1090#1086#1074#1072#1088#1072
          end
          object DBLookupComboBox1: TDBLookupComboBox
            Left = 201
            Top = 10
            Width = 232
            Height = 23
            KeyField = 'IDtg'
            ListField = 'tgName'
            ListSource = DataModule2.DS_T_type_goods
            TabOrder = 0
            OnCloseUp = DBLookupComboBox1CloseUp
          end
          object Button1: TButton
            Left = 474
            Top = 10
            Width = 111
            Height = 25
            Caption = #1057#1073#1088#1086#1089#1080#1090#1100' '#1092#1080#1083#1100#1090#1088
            TabOrder = 1
            OnClick = Button1Click
          end
        end
        object Series3: THorizBarSeries
          BarBrush.Gradient.Direction = gdLeftRight
          Marks.Style = smsValue
          Marks.OnTop = True
          DataSource = DataModule2.Q_storage_count
          XLabelsSource = 'gcName'
          Gradient.Direction = gdLeftRight
          XValues.Name = 'Bar'
          XValues.Order = loNone
          XValues.ValueSource = 'sCount'
          YValues.Name = 'Y'
          YValues.Order = loAscending
        end
      end
    end
  end
end

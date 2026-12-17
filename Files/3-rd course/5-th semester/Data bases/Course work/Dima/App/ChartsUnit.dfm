object ChartsForm: TChartsForm
  Left = 0
  Top = 0
  Caption = 'Charts'
  ClientHeight = 560
  ClientWidth = 920
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnShow = FormShow
  TextHeight = 15
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 920
    Height = 560
    ActivePage = TS_ByType
    Align = alClient
    TabOrder = 0
    object TS_ByType: TTabSheet
      Caption = 'ByType'
      object DBChart1: TDBChart
        Left = 0
        Top = 0
        Width = 912
        Height = 530
        Title.Text.Strings = (
          'ByType')
        Legend.Visible = False
        Align = alClient
        TabOrder = 0
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object Series1: TBarSeries
          Marks.Style = smsValue
          Marks.OnTop = True
          DataSource = DM.Q_ChartByType
          XLabelsSource = 'wtName'
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Bar'
          YValues.Order = loNone
          YValues.ValueSource = 'weaponCount'
        end
      end
    end
    object TS_ByCountry: TTabSheet
      Caption = 'ByCountry'
      object P_CountryFilter: TPanel
        Left = 0
        Top = 0
        Width = 912
        Height = 44
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object Lbl_TypeFilter: TLabel
          Left = 12
          Top = 14
          Width = 80
          Height = 15
          Caption = 'WeaponType:'
        end
        object CB_ChartTypeFilter: TComboBox
          Left = 130
          Top = 10
          Width = 260
          Height = 23
          Style = csDropDownList
          TabOrder = 0
          OnChange = CB_ChartTypeFilterChange
        end
        object Btn_ResetChartFilter: TButton
          Left = 404
          Top = 9
          Width = 140
          Height = 26
          Caption = 'Reset'
          TabOrder = 1
          OnClick = Btn_ResetChartFilterClick
        end
      end
      object DBChart2: TDBChart
        Left = 0
        Top = 44
        Width = 912
        Height = 486
        Title.Text.Strings = (
          'ByCountry')
        Legend.Visible = False
        Align = alClient
        TabOrder = 1
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object Series2: THorizBarSeries
          BarBrush.Gradient.Direction = gdLeftRight
          Marks.Style = smsValue
          Marks.OnTop = True
          DataSource = DM.Q_ChartByCountry
          XLabelsSource = 'cName'
          Gradient.Direction = gdLeftRight
          XValues.Name = 'Bar'
          XValues.Order = loNone
          XValues.ValueSource = 'weaponCount'
          YValues.Name = 'Y'
          YValues.Order = loAscending
        end
      end
    end
    object TS_ByDecade: TTabSheet
      Caption = 'ByDecade'
      object DBChart3: TDBChart
        Left = 0
        Top = 0
        Width = 912
        Height = 530
        Title.Text.Strings = (
          'ByDecade')
        Legend.Visible = False
        Align = alClient
        TabOrder = 0
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object Series3: TLineSeries
          Marks.Visible = True
          Marks.Style = smsValue
          DataSource = DM.Q_ChartByDecade
          XLabelsSource = 'decadeLabel'
          Brush.BackColor = clDefault
          Pointer.InflateMargins = True
          Pointer.Style = psRectangle
          Pointer.Visible = True
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
          YValues.ValueSource = 'weaponCount'
        end
      end
    end
    object TS_AvgRange: TTabSheet
      Caption = 'AvgRange'
      object DBChart4: TDBChart
        Left = 0
        Top = 0
        Width = 912
        Height = 530
        Title.Text.Strings = (
          'AvgRange')
        Legend.Visible = False
        Align = alClient
        TabOrder = 0
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object Series4: TBarSeries
          Marks.Style = smsValue
          Marks.OnTop = True
          DataSource = DM.Q_ChartRangeByType
          XLabelsSource = 'wtName'
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Bar'
          YValues.Order = loNone
          YValues.ValueSource = 'avgRangeM'
        end
      end
    end
  end
end

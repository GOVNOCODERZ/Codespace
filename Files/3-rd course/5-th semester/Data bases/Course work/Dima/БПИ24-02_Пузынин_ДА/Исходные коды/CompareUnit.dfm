object CompareForm: TCompareForm
  Left = 0
  Top = 0
  Caption = 'Compare'
  ClientHeight = 560
  ClientWidth = 860
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object P_Top: TPanel
    Left = 0
    Top = 0
    Width = 860
    Height = 76
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object Lbl_Weapon1: TLabel
      Left = 16
      Top = 12
      Width = 60
      Height = 15
      Caption = 'Weapon1:'
    end
    object CB_Weapon1: TComboBox
      Left = 16
      Top = 32
      Width = 320
      Height = 23
      Style = csDropDownList
      TabOrder = 0
      OnChange = CB_WeaponChange
    end
    object Lbl_Weapon2: TLabel
      Left = 356
      Top = 12
      Width = 60
      Height = 15
      Caption = 'Weapon2:'
    end
    object CB_Weapon2: TComboBox
      Left = 356
      Top = 32
      Width = 320
      Height = 23
      Style = csDropDownList
      TabOrder = 1
      OnChange = CB_WeaponChange
    end
    object Btn_Report: TButton
      Left = 692
      Top = 29
      Width = 152
      Height = 28
      Caption = 'Report'
      TabOrder = 2
      OnClick = Btn_ReportClick
    end
  end
  object SG_Compare: TStringGrid
    Left = 0
    Top = 76
    Width = 860
    Height = 442
    Align = alClient
    ColCount = 3
    DefaultRowHeight = 28
    FixedCols = 1
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goColSizing]
    RowCount = 14
    TabOrder = 1
    OnDrawCell = SG_CompareDrawCell
  end
  object P_Bottom: TPanel
    Left = 0
    Top = 518
    Width = 860
    Height = 42
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    object Lbl_Legend: TLabel
      Left = 16
      Top = 13
      Width = 420
      Height = 15
      Caption = 'Legend'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGreen
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object Btn_Close: TButton
      Left = 740
      Top = 8
      Width = 104
      Height = 28
      Cancel = True
      Caption = 'Close'
      ModalResult = 1
      TabOrder = 0
    end
  end
end

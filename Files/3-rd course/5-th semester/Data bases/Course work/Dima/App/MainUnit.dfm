object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'WeaponsHandbook'
  ClientHeight = 720
  ClientWidth = 1280
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = MainMenu1
  Position = poScreenCenter
  WindowState = wsMaximized
  OnCreate = FormCreate
  OnShow = FormShow
  TextHeight = 15
  object P_Filter: TPanel
    Left = 0
    Top = 0
    Width = 1280
    Height = 96
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object Lbl_Search: TLabel
      Left = 12
      Top = 12
      Width = 42
      Height = 15
      Caption = 'Search:'
    end
    object E_Search: TEdit
      Left = 12
      Top = 31
      Width = 260
      Height = 23
      TabOrder = 0
      OnChange = FilterControlChange
    end
    object Lbl_Type: TLabel
      Left = 284
      Top = 12
      Width = 30
      Height = 15
      Caption = 'Type:'
    end
    object CB_Type: TComboBox
      Left = 284
      Top = 31
      Width = 190
      Height = 23
      Style = csDropDownList
      TabOrder = 1
      OnChange = FilterControlChange
    end
    object Lbl_Country: TLabel
      Left = 486
      Top = 12
      Width = 45
      Height = 15
      Caption = 'Country:'
    end
    object CB_Country: TComboBox
      Left = 486
      Top = 31
      Width = 150
      Height = 23
      Style = csDropDownList
      TabOrder = 2
      OnChange = FilterControlChange
    end
    object Lbl_Caliber: TLabel
      Left = 648
      Top = 12
      Width = 40
      Height = 15
      Caption = 'Caliber:'
    end
    object CB_Caliber: TComboBox
      Left = 648
      Top = 31
      Width = 175
      Height = 23
      Style = csDropDownList
      TabOrder = 3
      OnChange = FilterControlChange
    end
    object Lbl_Action: TLabel
      Left = 835
      Top = 12
      Width = 40
      Height = 15
      Caption = 'Action:'
    end
    object CB_Action: TComboBox
      Left = 835
      Top = 31
      Width = 225
      Height = 23
      Style = csDropDownList
      TabOrder = 4
      OnChange = FilterControlChange
    end
    object Lbl_Service: TLabel
      Left = 1072
      Top = 12
      Width = 40
      Height = 15
      Caption = 'Status:'
    end
    object CB_Service: TComboBox
      Left = 1072
      Top = 31
      Width = 185
      Height = 23
      Style = csDropDownList
      TabOrder = 5
      OnChange = FilterControlChange
    end
    object Chk_YearFilter: TCheckBox
      Left = 12
      Top = 64
      Width = 135
      Height = 21
      Caption = 'YearFilter'
      TabOrder = 6
      OnClick = FilterControlChange
    end
    object SE_YearFrom: TSpinEdit
      Left = 154
      Top = 62
      Width = 75
      Height = 24
      MaxValue = 2030
      MinValue = 1850
      TabOrder = 7
      Value = 1890
      OnChange = FilterControlChange
    end
    object Lbl_YearDash: TLabel
      Left = 236
      Top = 66
      Width = 8
      Height = 15
      Caption = '-'
    end
    object SE_YearTo: TSpinEdit
      Left = 250
      Top = 62
      Width = 75
      Height = 24
      MaxValue = 2030
      MinValue = 1850
      TabOrder = 8
      Value = 2025
      OnChange = FilterControlChange
    end
    object Btn_ResetFilters: TButton
      Left = 342
      Top = 61
      Width = 145
      Height = 26
      Caption = 'Reset'
      TabOrder = 9
      OnClick = Btn_ResetFiltersClick
    end
  end
  object P_Actions: TPanel
    Left = 0
    Top = 96
    Width = 1280
    Height = 42
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    object Btn_AddWeapon: TButton
      Left = 12
      Top = 7
      Width = 125
      Height = 28
      Caption = 'Add'
      TabOrder = 0
      OnClick = Btn_AddWeaponClick
    end
    object Btn_EditWeapon: TButton
      Left = 145
      Top = 7
      Width = 125
      Height = 28
      Caption = 'Edit'
      TabOrder = 1
      OnClick = Btn_EditWeaponClick
    end
    object Btn_DeleteWeapon: TButton
      Left = 278
      Top = 7
      Width = 110
      Height = 28
      Caption = 'Delete'
      TabOrder = 2
      OnClick = Btn_DeleteWeaponClick
    end
    object Btn_Passport: TButton
      Left = 404
      Top = 7
      Width = 155
      Height = 28
      Caption = 'Passport'
      TabOrder = 3
      OnClick = Btn_PassportClick
    end
    object Btn_Compare: TButton
      Left = 567
      Top = 7
      Width = 150
      Height = 28
      Caption = 'Compare'
      TabOrder = 4
      OnClick = Btn_CompareClick
    end
    object Btn_Charts: TButton
      Left = 725
      Top = 7
      Width = 115
      Height = 28
      Caption = 'Charts'
      TabOrder = 5
      OnClick = Btn_ChartsClick
    end
    object Btn_Dicts: TButton
      Left = 848
      Top = 7
      Width = 125
      Height = 28
      Caption = 'Dicts'
      TabOrder = 6
      OnClick = Btn_DictsClick
    end
  end
  object P_Center: TPanel
    Left = 0
    Top = 138
    Width = 1280
    Height = 559
    Align = alClient
    BevelOuter = bvNone
    TabOrder = 2
    object Splitter1: TSplitter
      Left = 855
      Top = 0
      Width = 5
      Height = 559
      Align = alRight
    end
    object DBGrid_Weapons: TDBGrid
      Left = 0
      Top = 0
      Width = 855
      Height = 559
      Align = alClient
      DataSource = DM.DS_Q_Catalog
      Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgConfirmDelete, dgCancelOnExit, dgTitleClick, dgTitleHotTrack]
      PopupMenu = PopupMenu1
      ReadOnly = True
      TabOrder = 0
      TitleFont.Charset = DEFAULT_CHARSET
      TitleFont.Color = clWindowText
      TitleFont.Height = -12
      TitleFont.Name = 'Segoe UI'
      TitleFont.Style = [fsBold]
      OnDrawColumnCell = DBGrid_WeaponsDrawColumnCell
      OnDblClick = DBGrid_WeaponsDblClick
      OnTitleClick = DBGrid_WeaponsTitleClick
    end
    object PageControl_Details: TPageControl
      Left = 860
      Top = 0
      Width = 420
      Height = 559
      ActivePage = TS_Card
      Align = alRight
      TabOrder = 1
      object TS_Card: TTabSheet
        Caption = 'Card'
        object P_PhotoBox: TPanel
          Left = 0
          Top = 0
          Width = 412
          Height = 200
          Align = alTop
          BevelOuter = bvLowered
          Color = clWindow
          ParentBackground = False
          TabOrder = 0
          object Img_Weapon: TImage
            Left = 4
            Top = 4
            Width = 404
            Height = 192
            Align = alClient
            Center = True
            Proportional = True
          end
        end
        object Memo_Card: TMemo
          Left = 0
          Top = 200
          Width = 412
          Height = 329
          Align = alClient
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWindowText
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = []
          ParentFont = False
          ReadOnly = True
          ScrollBars = ssVertical
          TabOrder = 1
        end
      end
      object TS_Mods: TTabSheet
        Caption = 'Mods'
        object DBGrid_Mods: TDBGrid
          Left = 0
          Top = 0
          Width = 412
          Height = 395
          Align = alClient
          DataSource = DM.DS_Q_Modifications
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgTitleClick]
          ReadOnly = True
          TabOrder = 0
        end
        object P_ModEdit: TPanel
          Left = 0
          Top = 395
          Width = 412
          Height = 134
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 1
          object Lbl_ModName: TLabel
            Left = 8
            Top = 8
            Width = 50
            Height = 15
            Caption = 'Name:'
          end
          object E_ModName: TEdit
            Left = 8
            Top = 26
            Width = 290
            Height = 23
            TabOrder = 0
          end
          object Lbl_ModYear: TLabel
            Left = 308
            Top = 8
            Width = 35
            Height = 15
            Caption = 'Year:'
          end
          object SE_ModYear: TSpinEdit
            Left = 308
            Top = 26
            Width = 92
            Height = 24
            MaxValue = 2030
            MinValue = 1850
            TabOrder = 1
            Value = 2020
          end
          object Lbl_ModChanges: TLabel
            Left = 8
            Top = 54
            Width = 60
            Height = 15
            Caption = 'Changes:'
          end
          object E_ModChanges: TEdit
            Left = 8
            Top = 72
            Width = 392
            Height = 23
            TabOrder = 2
          end
          object Btn_AddMod: TButton
            Left = 8
            Top = 101
            Width = 140
            Height = 26
            Caption = 'AddMod'
            TabOrder = 3
            OnClick = Btn_AddModClick
          end
          object Btn_DelMod: TButton
            Left = 158
            Top = 101
            Width = 140
            Height = 26
            Caption = 'DelMod'
            TabOrder = 4
            OnClick = Btn_DelModClick
          end
        end
      end
      object TS_Operators: TTabSheet
        Caption = 'Operators'
        object DBGrid_Ops: TDBGrid
          Left = 0
          Top = 0
          Width = 412
          Height = 395
          Align = alClient
          DataSource = DM.DS_Q_Operators
          Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgTitleClick]
          ReadOnly = True
          TabOrder = 0
        end
        object P_OpEdit: TPanel
          Left = 0
          Top = 395
          Width = 412
          Height = 134
          Align = alBottom
          BevelOuter = bvNone
          TabOrder = 1
          object Lbl_OpCountry: TLabel
            Left = 8
            Top = 8
            Width = 50
            Height = 15
            Caption = 'Country:'
          end
          object CB_OpCountry: TComboBox
            Left = 8
            Top = 26
            Width = 392
            Height = 23
            Style = csDropDownList
            TabOrder = 0
          end
          object Lbl_OpStart: TLabel
            Left = 8
            Top = 55
            Width = 50
            Height = 15
            Caption = 'Start:'
          end
          object SE_OpStart: TSpinEdit
            Left = 8
            Top = 73
            Width = 90
            Height = 24
            MaxValue = 2030
            MinValue = 1850
            TabOrder = 1
            Value = 2000
          end
          object Chk_OpEnd: TCheckBox
            Left = 114
            Top = 76
            Width = 115
            Height = 19
            Caption = 'EndYear'
            TabOrder = 2
            OnClick = Chk_OpEndClick
          end
          object SE_OpEnd: TSpinEdit
            Left = 235
            Top = 73
            Width = 90
            Height = 24
            Enabled = False
            MaxValue = 2030
            MinValue = 1850
            TabOrder = 3
            Value = 2020
          end
          object Btn_AddOp: TButton
            Left = 8
            Top = 102
            Width = 140
            Height = 26
            Caption = 'AddOp'
            TabOrder = 4
            OnClick = Btn_AddOpClick
          end
          object Btn_DelOp: TButton
            Left = 158
            Top = 102
            Width = 140
            Height = 26
            Caption = 'DelOp'
            TabOrder = 5
            OnClick = Btn_DelOpClick
          end
        end
      end
    end
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 697
    Width = 1280
    Height = 23
    Panels = <
      item
        Width = 360
      end
      item
        Width = 240
      end
      item
        Width = 300
      end>
  end
  object MainMenu1: TMainMenu
    Left = 40
    Top = 160
    object MI_File: TMenuItem
      Caption = 'File'
      object MI_SwitchUser: TMenuItem
        Caption = 'SwitchUser'
        OnClick = MI_SwitchUserClick
      end
      object MI_Refresh: TMenuItem
        Caption = 'Refresh'
        ShortCut = 116
        OnClick = MI_RefreshClick
      end
      object MI_Sep1: TMenuItem
        Caption = '-'
      end
      object MI_About: TMenuItem
        Caption = 'About'
        OnClick = MI_AboutClick
      end
      object MI_Exit: TMenuItem
        Caption = 'Exit'
        OnClick = MI_ExitClick
      end
    end
    object MI_Dicts: TMenuItem
      Caption = 'Dictionaries'
      object MI_OpenDicts: TMenuItem
        Caption = 'OpenDicts'
        OnClick = Btn_DictsClick
      end
    end
    object MI_Analytics: TMenuItem
      Caption = 'Analytics'
      object MI_Charts: TMenuItem
        Caption = 'Charts'
        OnClick = Btn_ChartsClick
      end
      object MI_Compare: TMenuItem
        Caption = 'Compare'
        OnClick = Btn_CompareClick
      end
    end
    object MI_Reports: TMenuItem
      Caption = 'Reports'
      object MI_RepCatalog: TMenuItem
        Caption = 'RepCatalog'
        OnClick = MI_RepCatalogClick
      end
      object MI_RepPassport: TMenuItem
        Caption = 'RepPassport'
        OnClick = Btn_PassportClick
      end
      object MI_RepMfg: TMenuItem
        Caption = 'RepMfg'
        OnClick = MI_RepMfgClick
      end
      object MI_RepCompare: TMenuItem
        Caption = 'RepCompare'
        OnClick = Btn_CompareClick
      end
    end
    object MI_Admin: TMenuItem
      Caption = 'Admin'
      object MI_Users: TMenuItem
        Caption = 'Users'
        OnClick = MI_UsersClick
      end
    end
  end
  object PopupMenu1: TPopupMenu
    Left = 104
    Top = 160
    object PM_Passport: TMenuItem
      Caption = 'Passport'
      OnClick = Btn_PassportClick
    end
    object PM_Edit: TMenuItem
      Caption = 'Edit'
      OnClick = Btn_EditWeaponClick
    end
    object PM_Delete: TMenuItem
      Caption = 'Delete'
      OnClick = Btn_DeleteWeaponClick
    end
    object PM_Compare: TMenuItem
      Caption = 'Compare'
      OnClick = Btn_CompareClick
    end
  end
end

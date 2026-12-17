object DictForm: TDictForm
  Left = 0
  Top = 0
  Caption = 'Dictionaries'
  ClientHeight = 520
  ClientWidth = 900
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
    Width = 900
    Height = 478
    ActivePage = TS_Types
    Align = alClient
    TabOrder = 0
    ExplicitWidth = 898
    ExplicitHeight = 470
    object TS_Types: TTabSheet
      Caption = 'Types'
      object DBNav_Types: TDBNavigator
        Left = 0
        Top = 0
        Width = 892
        Height = 32
        DataSource = DM.DS_T_weapon_types
        Align = alTop
        TabOrder = 0
        ExplicitWidth = 890
      end
      object DBGrid_Types: TDBGrid
        Left = 0
        Top = 32
        Width = 892
        Height = 416
        Align = alClient
        DataSource = DM.DS_T_weapon_types
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
      end
    end
    object TS_Countries: TTabSheet
      Caption = 'Countries'
      object DBNav_Countries: TDBNavigator
        Left = 0
        Top = 0
        Width = 892
        Height = 32
        DataSource = DM.DS_T_countries
        Align = alTop
        TabOrder = 0
      end
      object DBGrid_Countries: TDBGrid
        Left = 0
        Top = 32
        Width = 892
        Height = 416
        Align = alClient
        DataSource = DM.DS_T_countries
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
      end
    end
    object TS_Manufacturers: TTabSheet
      Caption = 'Manufacturers'
      object DBGrid_Mfg: TDBGrid
        Left = 0
        Top = 0
        Width = 892
        Height = 298
        Align = alClient
        DataSource = DM.DS_Q_Manufacturers
        Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgTitleClick]
        ReadOnly = True
        TabOrder = 0
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
      end
      object P_MfgControl: TPanel
        Left = 0
        Top = 298
        Width = 892
        Height = 150
        Align = alBottom
        BevelOuter = bvNone
        TabOrder = 1
        object P_MfgButtons: TPanel
          Left = 0
          Top = 0
          Width = 892
          Height = 38
          Align = alTop
          BevelOuter = bvNone
          TabOrder = 0
          object Btn_MfgAdd: TButton
            Left = 8
            Top = 6
            Width = 105
            Height = 26
            Caption = 'Add'
            TabOrder = 0
            OnClick = Btn_MfgAddClick
          end
          object Btn_MfgEdit: TButton
            Left = 120
            Top = 6
            Width = 105
            Height = 26
            Caption = 'Edit'
            TabOrder = 1
            OnClick = Btn_MfgEditClick
          end
          object Btn_MfgDel: TButton
            Left = 232
            Top = 6
            Width = 105
            Height = 26
            Caption = 'Delete'
            TabOrder = 2
            OnClick = Btn_MfgDelClick
          end
        end
        object P_MfgEdit: TPanel
          Left = 0
          Top = 38
          Width = 892
          Height = 112
          Align = alClient
          BevelOuter = bvNone
          TabOrder = 1
          Visible = False
          object Lbl_MfgName: TLabel
            Left = 8
            Top = 6
            Width = 35
            Height = 15
            Caption = 'Name:'
          end
          object Lbl_MfgCountry: TLabel
            Left = 248
            Top = 6
            Width = 46
            Height = 15
            Caption = 'Country:'
          end
          object Lbl_MfgYear: TLabel
            Left = 428
            Top = 6
            Width = 50
            Height = 15
            Caption = 'Founded:'
          end
          object Lbl_MfgSite: TLabel
            Left = 513
            Top = 6
            Width = 45
            Height = 15
            Caption = 'Website:'
          end
          object Lbl_MfgDesc: TLabel
            Left = 8
            Top = 52
            Width = 63
            Height = 15
            Caption = 'Description:'
          end
          object DBEdit_MfgName: TDBEdit
            Left = 8
            Top = 24
            Width = 230
            Height = 23
            DataField = 'mName'
            DataSource = DM.DS_T_manufacturers
            TabOrder = 0
          end
          object DBL_MfgCountry: TDBLookupComboBox
            Left = 248
            Top = 24
            Width = 170
            Height = 23
            DataField = 'IDcountry'
            DataSource = DM.DS_T_manufacturers
            KeyField = 'IDcountry'
            ListField = 'cName'
            ListSource = DM.DS_T_countries
            TabOrder = 1
          end
          object DBEdit_MfgYear: TDBEdit
            Left = 428
            Top = 24
            Width = 75
            Height = 23
            DataField = 'mFoundedYear'
            DataSource = DM.DS_T_manufacturers
            TabOrder = 2
          end
          object DBEdit_MfgSite: TDBEdit
            Left = 513
            Top = 24
            Width = 175
            Height = 23
            DataField = 'mWebsite'
            DataSource = DM.DS_T_manufacturers
            TabOrder = 3
          end
          object DBEdit_MfgDesc: TDBEdit
            Left = 8
            Top = 70
            Width = 680
            Height = 23
            DataField = 'mDescription'
            DataSource = DM.DS_T_manufacturers
            TabOrder = 4
          end
          object Btn_MfgSave: TButton
            Left = 700
            Top = 22
            Width = 170
            Height = 28
            Caption = 'Save'
            TabOrder = 5
            OnClick = Btn_MfgSaveClick
          end
          object Btn_MfgCancel: TButton
            Left = 700
            Top = 65
            Width = 170
            Height = 28
            Caption = 'Cancel'
            TabOrder = 6
            OnClick = Btn_MfgCancelClick
          end
        end
      end
    end
    object TS_Calibers: TTabSheet
      Caption = 'Calibers'
      object DBNav_Calibers: TDBNavigator
        Left = 0
        Top = 0
        Width = 892
        Height = 32
        DataSource = DM.DS_T_calibers
        Align = alTop
        TabOrder = 0
      end
      object DBGrid_Calibers: TDBGrid
        Left = 0
        Top = 32
        Width = 892
        Height = 416
        Align = alClient
        DataSource = DM.DS_T_calibers
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
      end
    end
    object TS_Actions: TTabSheet
      Caption = 'Actions'
      object DBNav_Actions: TDBNavigator
        Left = 0
        Top = 0
        Width = 892
        Height = 32
        DataSource = DM.DS_T_action_types
        Align = alTop
        TabOrder = 0
      end
      object DBGrid_Actions: TDBGrid
        Left = 0
        Top = 32
        Width = 892
        Height = 416
        Align = alClient
        DataSource = DM.DS_T_action_types
        TabOrder = 1
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
      end
    end
  end
  object P_Bottom: TPanel
    Left = 0
    Top = 478
    Width = 900
    Height = 42
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    ExplicitTop = 470
    ExplicitWidth = 898
    object Lbl_RoleNotice: TLabel
      Left = 12
      Top = 14
      Width = 35
      Height = 15
      Caption = 'Notice'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGrayText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object Btn_Close: TButton
      Left = 780
      Top = 8
      Width = 108
      Height = 28
      Cancel = True
      Caption = 'Close'
      ModalResult = 1
      TabOrder = 0
    end
  end
end

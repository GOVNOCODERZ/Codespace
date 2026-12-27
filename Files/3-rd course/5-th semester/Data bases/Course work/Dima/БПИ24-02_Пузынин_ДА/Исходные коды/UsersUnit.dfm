object UsersForm: TUsersForm
  Left = 0
  Top = 0
  Caption = 'Users'
  ClientHeight = 480
  ClientWidth = 760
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
  object DBGrid_Users: TDBGrid
    Left = 0
    Top = 0
    Width = 760
    Height = 310
    Align = alClient
    DataSource = DM.DS_Q_Users
    Options = [dgTitles, dgIndicator, dgColumnResize, dgColLines, dgRowLines, dgTabs, dgRowSelect, dgAlwaysShowSelection, dgTitleClick]
    ReadOnly = True
    TabOrder = 0
  end
  object P_Add: TPanel
    Left = 0
    Top = 310
    Width = 760
    Height = 170
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object Lbl_Login: TLabel
      Left = 12
      Top = 10
      Width = 40
      Height = 15
      Caption = 'Login:'
    end
    object E_Login: TEdit
      Left = 12
      Top = 28
      Width = 150
      Height = 23
      TabOrder = 0
    end
    object Lbl_FullName: TLabel
      Left = 174
      Top = 10
      Width = 60
      Height = 15
      Caption = 'FullName:'
    end
    object E_FullName: TEdit
      Left = 174
      Top = 28
      Width = 220
      Height = 23
      TabOrder = 1
    end
    object Lbl_Password: TLabel
      Left = 406
      Top = 10
      Width = 60
      Height = 15
      Caption = 'Password:'
    end
    object E_Password: TEdit
      Left = 406
      Top = 28
      Width = 150
      Height = 23
      PasswordChar = '*'
      TabOrder = 2
    end
    object Lbl_Role: TLabel
      Left = 568
      Top = 10
      Width = 35
      Height = 15
      Caption = 'Role:'
    end
    object CB_Role: TComboBox
      Left = 568
      Top = 28
      Width = 176
      Height = 23
      Style = csDropDownList
      TabOrder = 3
    end
    object Chk_Active: TCheckBox
      Left = 12
      Top = 64
      Width = 150
      Height = 19
      Caption = 'Active'
      Checked = True
      State = cbChecked
      TabOrder = 4
    end
    object Btn_AddUser: TButton
      Left = 12
      Top = 94
      Width = 165
      Height = 28
      Caption = 'AddUser'
      TabOrder = 5
      OnClick = Btn_AddUserClick
    end
    object Btn_ToggleActive: TButton
      Left = 188
      Top = 94
      Width = 185
      Height = 28
      Caption = 'ToggleActive'
      TabOrder = 6
      OnClick = Btn_ToggleActiveClick
    end
    object Btn_ResetPwd: TButton
      Left = 384
      Top = 94
      Width = 155
      Height = 28
      Caption = 'ResetPwd'
      TabOrder = 7
      OnClick = Btn_ResetPwdClick
    end
    object Btn_DeleteUser: TButton
      Left = 550
      Top = 94
      Width = 194
      Height = 28
      Caption = 'DeleteUser'
      TabOrder = 8
      OnClick = Btn_DeleteUserClick
    end
    object Btn_Close: TButton
      Left = 634
      Top = 132
      Width = 110
      Height = 28
      Cancel = True
      Caption = 'Close'
      ModalResult = 1
      TabOrder = 9
    end
  end
end

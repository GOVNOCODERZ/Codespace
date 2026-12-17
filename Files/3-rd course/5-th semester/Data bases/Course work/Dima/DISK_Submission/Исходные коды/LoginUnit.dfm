object LoginForm: TLoginForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Login'
  ClientHeight = 275
  ClientWidth = 400
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  TextHeight = 15
  object Lbl_Title: TLabel
    Left = 24
    Top = 16
    Width = 352
    Height = 25
    Alignment = taCenter
    AutoSize = False
    Caption = 'Title'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clNavy
    Font.Height = -16
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object Lbl_Login: TLabel
    Left = 24
    Top = 64
    Width = 40
    Height = 15
    Caption = 'Login'
  end
  object Lbl_Password: TLabel
    Left = 24
    Top = 112
    Width = 55
    Height = 15
    Caption = 'Password'
  end
  object E_Login: TEdit
    Left = 112
    Top = 61
    Width = 264
    Height = 23
    TabOrder = 0
  end
  object E_Password: TEdit
    Left = 112
    Top = 109
    Width = 264
    Height = 23
    PasswordChar = '*'
    TabOrder = 1
  end
  object Btn_Login: TButton
    Left = 24
    Top = 160
    Width = 110
    Height = 32
    Caption = 'Login'
    Default = True
    TabOrder = 2
    OnClick = Btn_LoginClick
  end
  object Btn_Guest: TButton
    Left = 145
    Top = 160
    Width = 115
    Height = 32
    Caption = 'Guest'
    TabOrder = 3
    OnClick = Btn_GuestClick
  end
  object Btn_Cancel: TButton
    Left = 271
    Top = 160
    Width = 105
    Height = 32
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 4
  end
  object Lbl_Hint: TLabel
    Left = 24
    Top = 208
    Width = 352
    Height = 52
    AutoSize = False
    Caption = 'Hint'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clGrayText
    Font.Height = -11
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    WordWrap = True
  end
end

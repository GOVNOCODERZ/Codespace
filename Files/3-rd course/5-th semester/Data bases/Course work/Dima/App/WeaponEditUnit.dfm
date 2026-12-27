object WeaponEditForm: TWeaponEditForm
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'WeaponEdit'
  ClientHeight = 600
  ClientWidth = 820
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object Lbl_Name: TLabel
    Left = 16
    Top = 16
    Width = 60
    Height = 15
    Caption = 'Name:'
  end
  object E_Name: TEdit
    Left = 16
    Top = 34
    Width = 340
    Height = 23
    TabOrder = 0
  end
  object Lbl_Index: TLabel
    Left = 368
    Top = 16
    Width = 60
    Height = 15
    Caption = 'Index:'
  end
  object E_Index: TEdit
    Left = 368
    Top = 34
    Width = 140
    Height = 23
    TabOrder = 1
  end
  object Lbl_Type: TLabel
    Left = 16
    Top = 66
    Width = 60
    Height = 15
    Caption = 'Type:'
  end
  object CB_Type: TComboBox
    Left = 16
    Top = 84
    Width = 240
    Height = 23
    Style = csDropDownList
    TabOrder = 2
  end
  object Lbl_Mfg: TLabel
    Left = 268
    Top = 66
    Width = 80
    Height = 15
    Caption = 'Manufacturer:'
  end
  object CB_Mfg: TComboBox
    Left = 268
    Top = 84
    Width = 240
    Height = 23
    Style = csDropDownList
    TabOrder = 3
  end
  object Lbl_Caliber: TLabel
    Left = 16
    Top = 116
    Width = 60
    Height = 15
    Caption = 'Caliber:'
  end
  object CB_Caliber: TComboBox
    Left = 16
    Top = 134
    Width = 240
    Height = 23
    Style = csDropDownList
    TabOrder = 4
  end
  object Lbl_Action: TLabel
    Left = 268
    Top = 116
    Width = 60
    Height = 15
    Caption = 'Action:'
  end
  object CB_Action: TComboBox
    Left = 268
    Top = 134
    Width = 240
    Height = 23
    Style = csDropDownList
    TabOrder = 5
  end
  object Lbl_Year: TLabel
    Left = 16
    Top = 168
    Width = 40
    Height = 15
    Caption = 'Year:'
  end
  object SE_Year: TSpinEdit
    Left = 16
    Top = 186
    Width = 110
    Height = 24
    MaxValue = 2030
    MinValue = 1850
    TabOrder = 6
    Value = 2000
  end
  object Lbl_Weight: TLabel
    Left = 140
    Top = 168
    Width = 50
    Height = 15
    Caption = 'Weight:'
  end
  object E_Weight: TEdit
    Left = 140
    Top = 186
    Width = 110
    Height = 23
    TabOrder = 7
    Text = '3.5'
  end
  object Lbl_Length: TLabel
    Left = 268
    Top = 168
    Width = 50
    Height = 15
    Caption = 'Length:'
  end
  object SE_Length: TSpinEdit
    Left = 268
    Top = 186
    Width = 110
    Height = 24
    MaxValue = 5000
    MinValue = 50
    TabOrder = 8
    Value = 900
  end
  object Lbl_Barrel: TLabel
    Left = 398
    Top = 168
    Width = 50
    Height = 15
    Caption = 'Barrel:'
  end
  object SE_Barrel: TSpinEdit
    Left = 398
    Top = 186
    Width = 110
    Height = 24
    MaxValue = 3000
    MinValue = 20
    TabOrder = 9
    Value = 415
  end
  object Lbl_Range: TLabel
    Left = 16
    Top = 222
    Width = 50
    Height = 15
    Caption = 'Range:'
  end
  object SE_Range: TSpinEdit
    Left = 16
    Top = 240
    Width = 110
    Height = 24
    MaxValue = 5000
    MinValue = 5
    TabOrder = 10
    Value = 500
  end
  object Lbl_FireRate: TLabel
    Left = 140
    Top = 222
    Width = 60
    Height = 15
    Caption = 'FireRate:'
  end
  object SE_FireRate: TSpinEdit
    Left = 140
    Top = 240
    Width = 110
    Height = 24
    MaxValue = 5000
    MinValue = 0
    TabOrder = 11
    Value = 600
  end
  object Lbl_MagCap: TLabel
    Left = 268
    Top = 222
    Width = 60
    Height = 15
    Caption = 'MagCap:'
  end
  object SE_MagCap: TSpinEdit
    Left = 268
    Top = 240
    Width = 110
    Height = 24
    MaxValue = 1000
    MinValue = 0
    TabOrder = 12
    Value = 30
  end
  object Chk_InService: TCheckBox
    Left = 398
    Top = 243
    Width = 120
    Height = 19
    Caption = 'InService'
    Checked = True
    State = cbChecked
    TabOrder = 13
  end
  object Lbl_Desc: TLabel
    Left = 16
    Top = 276
    Width = 70
    Height = 15
    Caption = 'Description:'
  end
  object Memo_Desc: TMemo
    Left = 16
    Top = 294
    Width = 492
    Height = 242
    ScrollBars = ssVertical
    TabOrder = 14
  end
  object P_Photo: TPanel
    Left = 524
    Top = 34
    Width = 280
    Height = 180
    BevelOuter = bvLowered
    Color = clWindow
    ParentBackground = False
    TabOrder = 15
    object Img_Photo: TImage
      Left = 4
      Top = 4
      Width = 272
      Height = 172
      Align = alClient
      Center = True
      Proportional = True
    end
  end
  object Lbl_ImgList: TLabel
    Left = 524
    Top = 222
    Width = 90
    Height = 15
    Caption = 'Gallery:'
  end
  object LB_Images: TListBox
    Left = 524
    Top = 240
    Width = 280
    Height = 135
    ItemHeight = 15
    TabOrder = 16
    OnClick = LB_ImagesClick
  end
  object Lbl_ImgCaption: TLabel
    Left = 524
    Top = 383
    Width = 90
    Height = 15
    Caption = 'Caption:'
  end
  object E_ImgCaption: TEdit
    Left = 524
    Top = 401
    Width = 280
    Height = 23
    TabOrder = 17
    OnChange = E_ImgCaptionChange
  end
  object Btn_LoadPhoto: TButton
    Left = 524
    Top = 434
    Width = 280
    Height = 28
    Caption = 'AddPhotos'
    TabOrder = 18
    OnClick = Btn_LoadPhotoClick
  end
  object Btn_SetPrimary: TButton
    Left = 524
    Top = 468
    Width = 136
    Height = 28
    Caption = 'SetPrimary'
    TabOrder = 19
    OnClick = Btn_SetPrimaryClick
  end
  object Btn_ClearPhoto: TButton
    Left = 668
    Top = 468
    Width = 136
    Height = 28
    Caption = 'DeletePhoto'
    TabOrder = 20
    OnClick = Btn_ClearPhotoClick
  end
  object Lbl_ImgHint: TLabel
    Left = 524
    Top = 504
    Width = 280
    Height = 28
    AutoSize = False
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clGrayText
    Font.Height = -11
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    WordWrap = True
    Caption = 'Hint'
  end
  object Btn_Save: TButton
    Left = 556
    Top = 552
    Width = 120
    Height = 32
    Caption = 'Save'
    Default = True
    TabOrder = 21
    OnClick = Btn_SaveClick
  end
  object Btn_Cancel: TButton
    Left = 684
    Top = 552
    Width = 120
    Height = 32
    Cancel = True
    Caption = 'Cancel'
    ModalResult = 2
    TabOrder = 22
  end
  object OpenPictureDialog1: TOpenPictureDialog
    Options = [ofHideReadOnly, ofAllowMultiSelect, ofFileMustExist, ofEnableSizing]
    Left = 608
    Top = 100
  end
end

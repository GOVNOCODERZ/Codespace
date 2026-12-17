unit WeaponEditUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Samples.Spin, Vcl.ExtDlgs, Vcl.Imaging.jpeg, Vcl.Imaging.pngimage;

type
  TWeaponEditForm = class(TForm)
    Lbl_Name: TLabel;
    E_Name: TEdit;
    Lbl_Index: TLabel;
    E_Index: TEdit;
    Lbl_Type: TLabel;
    CB_Type: TComboBox;
    Lbl_Mfg: TLabel;
    CB_Mfg: TComboBox;
    Lbl_Caliber: TLabel;
    CB_Caliber: TComboBox;
    Lbl_Action: TLabel;
    CB_Action: TComboBox;
    Lbl_Year: TLabel;
    SE_Year: TSpinEdit;
    Lbl_Weight: TLabel;
    E_Weight: TEdit;
    Lbl_Length: TLabel;
    SE_Length: TSpinEdit;
    Lbl_Barrel: TLabel;
    SE_Barrel: TSpinEdit;
    Lbl_Range: TLabel;
    SE_Range: TSpinEdit;
    Lbl_FireRate: TLabel;
    SE_FireRate: TSpinEdit;
    Lbl_MagCap: TLabel;
    SE_MagCap: TSpinEdit;
    Chk_InService: TCheckBox;
    Lbl_Desc: TLabel;
    Memo_Desc: TMemo;
    P_Photo: TPanel;
    Img_Photo: TImage;
    Btn_LoadPhoto: TButton;
    Btn_ClearPhoto: TButton;
    Btn_Save: TButton;
    Btn_Cancel: TButton;
    OpenPictureDialog1: TOpenPictureDialog;
    procedure FormCreate(Sender: TObject);
    procedure Btn_LoadPhotoClick(Sender: TObject);
    procedure Btn_ClearPhotoClick(Sender: TObject);
    procedure Btn_SaveClick(Sender: TObject);
  private
    FWeaponID: Integer;
    FPhotoFile: string;
    FPhotoCleared: Boolean;
    procedure FillCombos(TypeID, MfgID, CalID, ActID: Integer);
    function SelectedID(CB: TComboBox): Integer;
  public
    function OpenForAdd: Boolean;
    function OpenForEdit(WeaponID: Integer): Boolean;
  end;

var
  WeaponEditForm: TWeaponEditForm;

implementation

{$R *.dfm}

uses DMUnit;

procedure TWeaponEditForm.FormCreate(Sender: TObject);
begin
  Lbl_Name.Caption := 'Наименование образца *:';
  Lbl_Index.Caption := 'Индекс / код:';
  Lbl_Type.Caption := 'Тип оружия *:';
  Lbl_Mfg.Caption := 'Производитель *:';
  Lbl_Caliber.Caption := 'Калибр *:';
  Lbl_Action.Caption := 'Принцип автоматики *:';
  Lbl_Year.Caption := 'Год (1850–2030):';
  Lbl_Weight.Caption := 'Масса (кг):';
  Lbl_Length.Caption := 'Длина (мм):';
  Lbl_Barrel.Caption := 'Ствол (мм):';
  Lbl_Range.Caption := 'Дальность (м):';
  Lbl_FireRate.Caption := 'Темп (в/мин):';
  Lbl_MagCap.Caption := 'Магазин (патр.):';
  Chk_InService.Caption := 'На вооружении';
  Lbl_Desc.Caption := 'Описание и особенности конструкции:';
  Btn_LoadPhoto.Caption := 'Загрузить фото...';
  Btn_ClearPhoto.Caption := 'Очистить фото';
  Btn_Save.Caption := 'Сохранить';
  Btn_Cancel.Caption := 'Отмена';
end;

procedure TWeaponEditForm.FillCombos(TypeID, MfgID, CalID, ActID: Integer);

  procedure LoadCombo(CB: TComboBox; DS: TDataSet; const IdField, NameField: string; SelID: Integer);
  var
    Idx, TargetIdx: Integer;
  begin
    CB.Items.BeginUpdate;
    try
      CB.Items.Clear;
      TargetIdx := 0;
      DS.First;
      while not DS.Eof do
      begin
        Idx := CB.Items.AddObject(DS.FieldByName(NameField).AsString,
          TObject(NativeInt(DS.FieldByName(IdField).AsInteger)));
        if DS.FieldByName(IdField).AsInteger = SelID then
          TargetIdx := Idx;
        DS.Next;
      end;
      if CB.Items.Count > 0 then
        CB.ItemIndex := TargetIdx;
    finally
      CB.Items.EndUpdate;
    end;
  end;

begin
  LoadCombo(CB_Type, DM.T_weapon_types, 'IDwt', 'wtName', TypeID);
  LoadCombo(CB_Mfg, DM.T_manufacturers, 'IDmfg', 'mName', MfgID);
  LoadCombo(CB_Caliber, DM.T_calibers, 'IDcaliber', 'calName', CalID);
  LoadCombo(CB_Action, DM.T_action_types, 'IDaction', 'aName', ActID);
end;

function TWeaponEditForm.SelectedID(CB: TComboBox): Integer;
begin
  if (CB.ItemIndex >= 0) and (CB.ItemIndex < CB.Items.Count) then
    Result := Integer(NativeInt(CB.Items.Objects[CB.ItemIndex]))
  else
    Result := 0;
end;

function TWeaponEditForm.OpenForAdd: Boolean;
begin
  FWeaponID := 0;
  FPhotoFile := '';
  FPhotoCleared := False;
  Caption := 'Добавление образца оружия';

  E_Name.Text := '';
  E_Index.Text := '';
  SE_Year.Value := 2000;
  E_Weight.Text := '3.50';
  SE_Length.Value := 900;
  SE_Barrel.Value := 415;
  SE_Range.Value := 500;
  SE_FireRate.Value := 600;
  SE_MagCap.Value := 30;
  Chk_InService.Checked := True;
  Memo_Desc.Text := '';
  Img_Photo.Picture.Assign(nil);

  FillCombos(0, 0, 0, 0);
  Result := ShowModal = mrOk;
end;

function TWeaponEditForm.OpenForEdit(WeaponID: Integer): Boolean;
begin
  Result := False;
  if not DM.T_weapons.Locate('IDweapon', WeaponID, []) then
  begin
    MessageDlg('Образец не найден в таблице weapons.', mtError, [mbOK], 0);
    Exit;
  end;

  FWeaponID := WeaponID;
  FPhotoFile := '';
  FPhotoCleared := False;
  Caption := 'Редактирование образца: ' + DM.T_weapons.FieldByName('wName').AsString;

  E_Name.Text := DM.T_weapons.FieldByName('wName').AsString;
  E_Index.Text := DM.T_weapons.FieldByName('wIndex').AsString;
  SE_Year.Value := DM.T_weapons.FieldByName('wYear').AsInteger;
  E_Weight.Text := FormatFloat('0.##', DM.T_weapons.FieldByName('wWeightKg').AsFloat);
  SE_Length.Value := DM.T_weapons.FieldByName('wLengthMm').AsInteger;
  SE_Barrel.Value := DM.T_weapons.FieldByName('wBarrelMm').AsInteger;
  SE_Range.Value := DM.T_weapons.FieldByName('wRangeM').AsInteger;
  SE_FireRate.Value := DM.T_weapons.FieldByName('wFireRate').AsInteger;
  SE_MagCap.Value := DM.T_weapons.FieldByName('wMagCapacity').AsInteger;
  Chk_InService.Checked := DM.T_weapons.FieldByName('wInService').AsInteger = 1;
  Memo_Desc.Text := DM.T_weapons.FieldByName('wDescription').AsString;
  TDM.LoadBlobToImage(DM.T_weapons.FieldByName('wPhoto'), Img_Photo);

  FillCombos(
    DM.T_weapons.FieldByName('IDwt').AsInteger,
    DM.T_weapons.FieldByName('IDmfg').AsInteger,
    DM.T_weapons.FieldByName('IDcaliber').AsInteger,
    DM.T_weapons.FieldByName('IDaction').AsInteger
  );

  Result := ShowModal = mrOk;
end;

procedure TWeaponEditForm.Btn_LoadPhotoClick(Sender: TObject);
begin
  if OpenPictureDialog1.Execute then
  begin
    FPhotoFile := OpenPictureDialog1.FileName;
    FPhotoCleared := False;
    Img_Photo.Picture.LoadFromFile(FPhotoFile);
  end;
end;

procedure TWeaponEditForm.Btn_ClearPhotoClick(Sender: TObject);
begin
  FPhotoFile := '';
  FPhotoCleared := True;
  Img_Photo.Picture.Assign(nil);
end;

procedure TWeaponEditForm.Btn_SaveClick(Sender: TObject);
var
  WeightVal: Double;
  WeightStr: string;
begin
  if Trim(E_Name.Text) = '' then
  begin
    MessageDlg('Введите наименование образца оружия.', mtWarning, [mbOK], 0);
    E_Name.SetFocus;
    Exit;
  end;

  WeightStr := StringReplace(Trim(E_Weight.Text), '.', FormatSettings.DecimalSeparator, [rfReplaceAll]);
  WeightStr := StringReplace(WeightStr, ',', FormatSettings.DecimalSeparator, [rfReplaceAll]);
  if (not TryStrToFloat(WeightStr, WeightVal)) or (WeightVal <= 0) then
  begin
    MessageDlg('Масса должна быть положительным числом (например, 3.5).', mtWarning, [mbOK], 0);
    E_Weight.SetFocus;
    Exit;
  end;

  if SE_Barrel.Value >= SE_Length.Value then
  begin
    MessageDlg('Длина ствола должна быть меньше общей длины оружия.', mtWarning, [mbOK], 0);
    SE_Barrel.SetFocus;
    Exit;
  end;

  try
    if FWeaponID = 0 then
      DM.T_weapons.Append
    else
    begin
      if not DM.T_weapons.Locate('IDweapon', FWeaponID, []) then
        raise Exception.Create('Запись не найдена для редактирования.');
      DM.T_weapons.Edit;
    end;

    DM.T_weapons.FieldByName('wName').AsString := Trim(E_Name.Text);
    if Trim(E_Index.Text) <> '' then
      DM.T_weapons.FieldByName('wIndex').AsString := Trim(E_Index.Text)
    else
      DM.T_weapons.FieldByName('wIndex').Clear;
    DM.T_weapons.FieldByName('IDwt').AsInteger := SelectedID(CB_Type);
    DM.T_weapons.FieldByName('IDmfg').AsInteger := SelectedID(CB_Mfg);
    DM.T_weapons.FieldByName('IDcaliber').AsInteger := SelectedID(CB_Caliber);
    DM.T_weapons.FieldByName('IDaction').AsInteger := SelectedID(CB_Action);
    DM.T_weapons.FieldByName('wYear').AsInteger := SE_Year.Value;
    DM.T_weapons.FieldByName('wWeightKg').AsFloat := WeightVal;
    DM.T_weapons.FieldByName('wLengthMm').AsInteger := SE_Length.Value;
    DM.T_weapons.FieldByName('wBarrelMm').AsInteger := SE_Barrel.Value;
    DM.T_weapons.FieldByName('wRangeM').AsInteger := SE_Range.Value;
    DM.T_weapons.FieldByName('wFireRate').AsInteger := SE_FireRate.Value;
    DM.T_weapons.FieldByName('wMagCapacity').AsInteger := SE_MagCap.Value;
    if Chk_InService.Checked then
      DM.T_weapons.FieldByName('wInService').AsInteger := 1
    else
      DM.T_weapons.FieldByName('wInService').AsInteger := 0;
    DM.T_weapons.FieldByName('wDescription').AsString := Memo_Desc.Text;

    if FPhotoCleared then
      DM.T_weapons.FieldByName('wPhoto').Clear
    else if (FPhotoFile <> '') and FileExists(FPhotoFile) then
      TBlobField(DM.T_weapons.FieldByName('wPhoto')).LoadFromFile(FPhotoFile);

    DM.T_weapons.Post;
    ModalResult := mrOk;
  except
    on E: Exception do
    begin
      if DM.T_weapons.State in [dsInsert, dsEdit] then
        DM.T_weapons.Cancel;
      MessageDlg('Ошибка сохранения в базе данных: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

end.

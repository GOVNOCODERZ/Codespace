unit WeaponEditUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  System.Generics.Collections, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Data.DB, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Samples.Spin, Vcl.ExtDlgs,
  Vcl.Imaging.jpeg, Vcl.Imaging.pngimage;

type
  TEditImageItem = record
    RelPath: string;
    SourceFile: string;
    Caption: string;
    IsPrimary: Boolean;
  end;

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
    Lbl_ImgList: TLabel;
    LB_Images: TListBox;
    Lbl_ImgCaption: TLabel;
    E_ImgCaption: TEdit;
    Btn_LoadPhoto: TButton;
    Btn_SetPrimary: TButton;
    Btn_ClearPhoto: TButton;
    Lbl_ImgHint: TLabel;
    Btn_Save: TButton;
    Btn_Cancel: TButton;
    OpenPictureDialog1: TOpenPictureDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure LB_ImagesClick(Sender: TObject);
    procedure E_ImgCaptionChange(Sender: TObject);
    procedure Btn_LoadPhotoClick(Sender: TObject);
    procedure Btn_SetPrimaryClick(Sender: TObject);
    procedure Btn_ClearPhotoClick(Sender: TObject);
    procedure Btn_SaveClick(Sender: TObject);
  private
    FWeaponID: Integer;
    FEditImages: TList<TEditImageItem>;
    FUpdatingCaption: Boolean;
    procedure FillCombos(TypeID, MfgID, CalID, ActID: Integer);
    function SelectedID(CB: TComboBox): Integer;
    procedure RefreshImageList(SelectIdx: Integer);
    procedure UpdateImagePreview;
    procedure EnsurePrimaryFlag;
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
  FEditImages := TList<TEditImageItem>.Create;
  FUpdatingCaption := False;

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

  Lbl_ImgList.Caption := 'Изображения образца (★ — главное):';
  Lbl_ImgCaption.Caption := 'Подпись к выбранному фото:';
  Btn_LoadPhoto.Caption := 'Добавить фото...';
  Btn_SetPrimary.Caption := 'Сделать главным';
  Btn_ClearPhoto.Caption := 'Удалить фото';
  Lbl_ImgHint.Caption := 'Файлы копируются в папку Images\ вне БД. Можно выбрать несколько файлов.';

  Btn_Save.Caption := 'Сохранить';
  Btn_Cancel.Caption := 'Отмена';
end;

procedure TWeaponEditForm.FormDestroy(Sender: TObject);
begin
  FEditImages.Free;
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

procedure TWeaponEditForm.EnsurePrimaryFlag;
var
  I: Integer;
  HasPrimary: Boolean;
  Item: TEditImageItem;
begin
  if FEditImages.Count = 0 then Exit;
  HasPrimary := False;
  for I := 0 to FEditImages.Count - 1 do
    if FEditImages[I].IsPrimary then
    begin
      HasPrimary := True;
      Break;
    end;
  if not HasPrimary then
  begin
    Item := FEditImages[0];
    Item.IsPrimary := True;
    FEditImages[0] := Item;
  end;
end;

procedure TWeaponEditForm.RefreshImageList(SelectIdx: Integer);
var
  I: Integer;
  Disp, Prefix: string;
begin
  EnsurePrimaryFlag;
  LB_Images.Items.BeginUpdate;
  try
    LB_Images.Items.Clear;
    for I := 0 to FEditImages.Count - 1 do
    begin
      if FEditImages[I].IsPrimary then
        Prefix := '★ '
      else
        Prefix := Format('%d. ', [I + 1]);

      Disp := Trim(FEditImages[I].Caption);
      if Disp = '' then
      begin
        if FEditImages[I].SourceFile <> '' then
          Disp := ExtractFileName(FEditImages[I].SourceFile)
        else
          Disp := ExtractFileName(StringReplace(FEditImages[I].RelPath, '/', '\', [rfReplaceAll]));
      end;
      LB_Images.Items.Add(Prefix + Disp);
    end;
  finally
    LB_Images.Items.EndUpdate;
  end;

  if LB_Images.Items.Count > 0 then
  begin
    if SelectIdx < 0 then SelectIdx := 0;
    if SelectIdx >= LB_Images.Items.Count then SelectIdx := LB_Images.Items.Count - 1;
    LB_Images.ItemIndex := SelectIdx;
  end
  else
    LB_Images.ItemIndex := -1;

  UpdateImagePreview;
end;

procedure TWeaponEditForm.UpdateImagePreview;
var
  Idx: Integer;
  Item: TEditImageItem;
  PathToShow: string;
begin
  Idx := LB_Images.ItemIndex;
  FUpdatingCaption := True;
  try
    if (Idx < 0) or (Idx >= FEditImages.Count) then
    begin
      Img_Photo.Picture.Assign(nil);
      E_ImgCaption.Text := '';
      E_ImgCaption.Enabled := False;
      Btn_SetPrimary.Enabled := False;
      Btn_ClearPhoto.Enabled := False;
      Exit;
    end;

    Item := FEditImages[Idx];
    E_ImgCaption.Enabled := True;
    E_ImgCaption.Text := Item.Caption;
    Btn_SetPrimary.Enabled := not Item.IsPrimary;
    Btn_ClearPhoto.Enabled := True;

    if Item.SourceFile <> '' then
      PathToShow := Item.SourceFile
    else
      PathToShow := DM.ResolveImageFullPath(Item.RelPath);

    TDM.LoadFileToImage(PathToShow, Img_Photo);
  finally
    FUpdatingCaption := False;
  end;
end;

procedure TWeaponEditForm.LB_ImagesClick(Sender: TObject);
begin
  UpdateImagePreview;
end;

procedure TWeaponEditForm.E_ImgCaptionChange(Sender: TObject);
var
  Idx: Integer;
  Item: TEditImageItem;
  Prefix, Disp: string;
begin
  if FUpdatingCaption then Exit;
  Idx := LB_Images.ItemIndex;
  if (Idx < 0) or (Idx >= FEditImages.Count) then Exit;

  Item := FEditImages[Idx];
  Item.Caption := E_ImgCaption.Text;
  FEditImages[Idx] := Item;

  if Item.IsPrimary then
    Prefix := '★ '
  else
    Prefix := Format('%d. ', [Idx + 1]);
  Disp := Trim(Item.Caption);
  if Disp = '' then
  begin
    if Item.SourceFile <> '' then
      Disp := ExtractFileName(Item.SourceFile)
    else
      Disp := ExtractFileName(StringReplace(Item.RelPath, '/', '\', [rfReplaceAll]));
  end;
  LB_Images.Items[Idx] := Prefix + Disp;
end;

function TWeaponEditForm.OpenForAdd: Boolean;
begin
  FWeaponID := 0;
  FEditImages.Clear;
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

  RefreshImageList(-1);
  FillCombos(0, 0, 0, 0);
  Result := ShowModal = mrOk;
end;

function TWeaponEditForm.OpenForEdit(WeaponID: Integer): Boolean;
var
  Item: TEditImageItem;
begin
  Result := False;
  if not DM.T_weapons.Locate('IDweapon', WeaponID, []) then
  begin
    MessageDlg('Образец не найден в таблице weapons.', mtError, [mbOK], 0);
    Exit;
  end;

  FWeaponID := WeaponID;
  FEditImages.Clear;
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

  DM.Q_Exec.Close;
  DM.Q_Exec.SQL.Text :=
    'SELECT imgFilePath, imgCaption, imgIsPrimary FROM weapon_images ' +
    'WHERE IDweapon = ' + IntToStr(WeaponID) +
    ' ORDER BY imgIsPrimary DESC, imgSortOrder ASC, IDimg ASC';
  DM.Q_Exec.Open;
  try
    while not DM.Q_Exec.Eof do
    begin
      Item.RelPath := DM.Q_Exec.FieldByName('imgFilePath').AsString;
      Item.SourceFile := '';
      Item.Caption := DM.Q_Exec.FieldByName('imgCaption').AsString;
      Item.IsPrimary := DM.Q_Exec.FieldByName('imgIsPrimary').AsInteger = 1;
      FEditImages.Add(Item);
      DM.Q_Exec.Next;
    end;
  finally
    DM.Q_Exec.Close;
  end;

  RefreshImageList(0);
  FillCombos(
    DM.T_weapons.FieldByName('IDwt').AsInteger,
    DM.T_weapons.FieldByName('IDmfg').AsInteger,
    DM.T_weapons.FieldByName('IDcaliber').AsInteger,
    DM.T_weapons.FieldByName('IDaction').AsInteger
  );

  Result := ShowModal = mrOk;
end;

procedure TWeaponEditForm.Btn_LoadPhotoClick(Sender: TObject);
var
  I, FirstNew: Integer;
  Item: TEditImageItem;
begin
  OpenPictureDialog1.FileName := '';
  if OpenPictureDialog1.Execute then
  begin
    FirstNew := FEditImages.Count;
    for I := 0 to OpenPictureDialog1.Files.Count - 1 do
    begin
      Item.RelPath := '';
      Item.SourceFile := OpenPictureDialog1.Files[I];
      Item.Caption := ChangeFileExt(ExtractFileName(Item.SourceFile), '');
      Item.IsPrimary := FEditImages.Count = 0;
      FEditImages.Add(Item);
    end;
    RefreshImageList(FirstNew);
  end;
end;

procedure TWeaponEditForm.Btn_SetPrimaryClick(Sender: TObject);
var
  Idx, I: Integer;
  Item: TEditImageItem;
begin
  Idx := LB_Images.ItemIndex;
  if (Idx < 0) or (Idx >= FEditImages.Count) then Exit;

  for I := 0 to FEditImages.Count - 1 do
  begin
    Item := FEditImages[I];
    Item.IsPrimary := (I = Idx);
    FEditImages[I] := Item;
  end;
  RefreshImageList(Idx);
end;

procedure TWeaponEditForm.Btn_ClearPhotoClick(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := LB_Images.ItemIndex;
  if (Idx < 0) or (Idx >= FEditImages.Count) then Exit;

  FEditImages.Delete(Idx);
  RefreshImageList(Idx);
end;

procedure TWeaponEditForm.Btn_SaveClick(Sender: TObject);
var
  WeightVal: Double;
  WeightStr, SavedName, FinalRelPath: string;
  SavedID, I: Integer;
  Item: TEditImageItem;
begin
  SavedName := Trim(E_Name.Text);
  if SavedName = '' then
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

    DM.T_weapons.FieldByName('wName').AsString := SavedName;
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
    DM.T_weapons.Post;

    if FWeaponID > 0 then
      SavedID := FWeaponID
    else
    begin
      DM.Q_Exec.Close;
      DM.Q_Exec.SQL.Text := 'SELECT IDweapon FROM weapons WHERE wName = :pName LIMIT 1';
      DM.Q_Exec.Parameters.ParamByName('pName').Value := SavedName;
      DM.Q_Exec.Open;
      try
        if DM.Q_Exec.IsEmpty then
          raise Exception.Create('Не удалось определить код нового образца.');
        SavedID := DM.Q_Exec.FieldByName('IDweapon').AsInteger;
      finally
        DM.Q_Exec.Close;
      end;
    end;

    EnsurePrimaryFlag;
    DM.ADOConnection1.Execute('DELETE FROM weapon_images WHERE IDweapon = ' + IntToStr(SavedID));
    for I := 0 to FEditImages.Count - 1 do
    begin
      Item := FEditImages[I];
      if Item.SourceFile <> '' then
        FinalRelPath := DM.CopyImageToStorage(Item.SourceFile, SavedID)
      else
        FinalRelPath := Item.RelPath;

      if Trim(FinalRelPath) = '' then
        Continue;

      DM.Q_Exec.Close;
      DM.Q_Exec.SQL.Text :=
        'INSERT INTO weapon_images (IDweapon, imgFilePath, imgCaption, imgSortOrder, imgIsPrimary) ' +
        'VALUES (:pWID, :pPath, :pCap, :pOrder, :pPrim)';
      DM.Q_Exec.Parameters.ParamByName('pWID').Value := SavedID;
      DM.Q_Exec.Parameters.ParamByName('pPath').Value := FinalRelPath;
      DM.Q_Exec.Parameters.ParamByName('pCap').Value := Trim(Item.Caption);
      DM.Q_Exec.Parameters.ParamByName('pOrder').Value := I + 1;
      if Item.IsPrimary then
        DM.Q_Exec.Parameters.ParamByName('pPrim').Value := 1
      else
        DM.Q_Exec.Parameters.ParamByName('pPrim').Value := 0;
      DM.Q_Exec.ExecSQL;
    end;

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

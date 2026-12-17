unit MainUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.Grids,
  Vcl.DBGrids, Vcl.Menus, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Vcl.Samples.Spin, DMUnit;

type
  TMainForm = class(TForm)
    P_Filter: TPanel;
    Lbl_Search: TLabel;
    E_Search: TEdit;
    Lbl_Type: TLabel;
    CB_Type: TComboBox;
    Lbl_Country: TLabel;
    CB_Country: TComboBox;
    Lbl_Caliber: TLabel;
    CB_Caliber: TComboBox;
    Lbl_Action: TLabel;
    CB_Action: TComboBox;
    Lbl_Service: TLabel;
    CB_Service: TComboBox;
    Chk_YearFilter: TCheckBox;
    SE_YearFrom: TSpinEdit;
    Lbl_YearDash: TLabel;
    SE_YearTo: TSpinEdit;
    Btn_ResetFilters: TButton;
    P_Actions: TPanel;
    Btn_AddWeapon: TButton;
    Btn_EditWeapon: TButton;
    Btn_DeleteWeapon: TButton;
    Btn_Passport: TButton;
    Btn_Compare: TButton;
    Btn_Charts: TButton;
    Btn_Dicts: TButton;
    P_Center: TPanel;
    Splitter1: TSplitter;
    DBGrid_Weapons: TDBGrid;
    PageControl_Details: TPageControl;
    TS_Card: TTabSheet;
    P_PhotoBox: TPanel;
    Img_Weapon: TImage;
    Memo_Card: TMemo;
    TS_Mods: TTabSheet;
    DBGrid_Mods: TDBGrid;
    P_ModEdit: TPanel;
    Lbl_ModName: TLabel;
    E_ModName: TEdit;
    Lbl_ModYear: TLabel;
    SE_ModYear: TSpinEdit;
    Lbl_ModChanges: TLabel;
    E_ModChanges: TEdit;
    Btn_AddMod: TButton;
    Btn_DelMod: TButton;
    TS_Operators: TTabSheet;
    DBGrid_Ops: TDBGrid;
    P_OpEdit: TPanel;
    Lbl_OpCountry: TLabel;
    CB_OpCountry: TComboBox;
    Lbl_OpStart: TLabel;
    SE_OpStart: TSpinEdit;
    Chk_OpEnd: TCheckBox;
    SE_OpEnd: TSpinEdit;
    Btn_AddOp: TButton;
    Btn_DelOp: TButton;
    StatusBar1: TStatusBar;
    MainMenu1: TMainMenu;
    MI_File: TMenuItem;
    MI_SwitchUser: TMenuItem;
    MI_Refresh: TMenuItem;
    MI_Sep1: TMenuItem;
    MI_About: TMenuItem;
    MI_Exit: TMenuItem;
    MI_Dicts: TMenuItem;
    MI_OpenDicts: TMenuItem;
    MI_Analytics: TMenuItem;
    MI_Charts: TMenuItem;
    MI_Compare: TMenuItem;
    MI_Reports: TMenuItem;
    MI_RepCatalog: TMenuItem;
    MI_RepPassport: TMenuItem;
    MI_RepMfg: TMenuItem;
    MI_RepCompare: TMenuItem;
    MI_Admin: TMenuItem;
    MI_Users: TMenuItem;
    PopupMenu1: TPopupMenu;
    PM_Passport: TMenuItem;
    PM_Edit: TMenuItem;
    PM_Delete: TMenuItem;
    PM_Compare: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FilterControlChange(Sender: TObject);
    procedure Btn_ResetFiltersClick(Sender: TObject);
    procedure Btn_AddWeaponClick(Sender: TObject);
    procedure Btn_EditWeaponClick(Sender: TObject);
    procedure Btn_DeleteWeaponClick(Sender: TObject);
    procedure Btn_PassportClick(Sender: TObject);
    procedure Btn_CompareClick(Sender: TObject);
    procedure Btn_ChartsClick(Sender: TObject);
    procedure Btn_DictsClick(Sender: TObject);
    procedure DBGrid_WeaponsTitleClick(Column: TColumn);
    procedure DBGrid_WeaponsDrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure DBGrid_WeaponsDblClick(Sender: TObject);
    procedure Btn_AddModClick(Sender: TObject);
    procedure Btn_DelModClick(Sender: TObject);
    procedure Chk_OpEndClick(Sender: TObject);
    procedure Btn_AddOpClick(Sender: TObject);
    procedure Btn_DelOpClick(Sender: TObject);
    procedure MI_SwitchUserClick(Sender: TObject);
    procedure MI_RefreshClick(Sender: TObject);
    procedure MI_AboutClick(Sender: TObject);
    procedure MI_ExitClick(Sender: TObject);
    procedure MI_RepCatalogClick(Sender: TObject);
    procedure MI_RepMfgClick(Sender: TObject);
    procedure MI_UsersClick(Sender: TObject);
  private
    FSortField: string;
    FSortAsc: Boolean;
    FIsUpdatingFilters: Boolean;
    procedure WeaponChangedHandler(Sender: TObject);
    procedure SetupRussianCaptions;
    procedure SetupGridColumns;
    procedure PopulateFilterCombos;
    procedure ApplyFilters;
    procedure UpdateCardView;
    procedure UpdateStatusBar;
    procedure ApplyRolePolicy;
    function SelectedComboID(CB: TComboBox): Integer;
  public
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses
  LoginUnit, WeaponEditUnit, DictUnit, ChartsUnit, CompareUnit, UsersUnit, ReportUnit;

procedure TMainForm.FormCreate(Sender: TObject);
begin
  FSortField := 'wName';
  FSortAsc := True;
  FIsUpdatingFilters := False;
  SetupRussianCaptions;
  DM.OnWeaponChanged := WeaponChangedHandler;
end;

procedure TMainForm.SetupRussianCaptions;
begin
  Caption := 'Справочник по стрелковому оружию';

  MI_File.Caption := 'Файл';
  MI_SwitchUser.Caption := 'Сменить пользователя...';
  MI_Refresh.Caption := 'Обновить данные';
  MI_About.Caption := 'О программе';
  MI_Exit.Caption := 'Выход';
  MI_Dicts.Caption := 'Справочники';
  MI_OpenDicts.Caption := 'Открыть справочники...';
  MI_Analytics.Caption := 'Аналитика';
  MI_Charts.Caption := 'Графики и статистика';
  MI_Compare.Caption := 'Сравнение образцов';
  MI_Reports.Caption := 'Отчёты';
  MI_RepCatalog.Caption := 'Каталог оружия (с учётом фильтров)';
  MI_RepPassport.Caption := 'Паспорт выбранного образца';
  MI_RepMfg.Caption := 'Сводка по производителям и странам';
  MI_RepCompare.Caption := 'Сравнительная ведомость образцов';
  MI_Admin.Caption := 'Администрирование';
  MI_Users.Caption := 'Управление пользователями';

  PM_Passport.Caption := 'Открыть паспорт (HTML)';
  PM_Edit.Caption := 'Изменить образец';
  PM_Delete.Caption := 'Удалить образец';
  PM_Compare.Caption := 'Сравнить с другим образцом';

  Lbl_Search.Caption := 'Поиск (название, индекс, завод, калибр):';
  Lbl_Type.Caption := 'Тип оружия:';
  Lbl_Country.Caption := 'Страна:';
  Lbl_Caliber.Caption := 'Калибр:';
  Lbl_Action.Caption := 'Автоматика:';
  Lbl_Service.Caption := 'Статус:';
  Chk_YearFilter.Caption := 'Период (год):';
  Lbl_YearDash.Caption := '—';
  Btn_ResetFilters.Caption := 'Сбросить фильтры';

  Btn_AddWeapon.Caption := 'Добавить образец';
  Btn_EditWeapon.Caption := 'Изменить';
  Btn_DeleteWeapon.Caption := 'Удалить';
  Btn_Passport.Caption := 'Паспорт (HTML)';
  Btn_Compare.Caption := 'Сравнение ТТХ';
  Btn_Charts.Caption := 'Графики';
  Btn_Dicts.Caption := 'Справочники';

  TS_Card.Caption := 'Карточка ТТХ';
  TS_Mods.Caption := 'Модификации';
  TS_Operators.Caption := 'Эксплуатанты';

  Lbl_ModName.Caption := 'Модификация:';
  Lbl_ModYear.Caption := 'Год:';
  Lbl_ModChanges.Caption := 'Основные отличия:';
  Btn_AddMod.Caption := 'Добавить мод.';
  Btn_DelMod.Caption := 'Удалить выбранную';

  Lbl_OpCountry.Caption := 'Страна-эксплуатант:';
  Lbl_OpStart.Caption := 'Принято с:';
  Chk_OpEnd.Caption := 'Снято в году:';
  Btn_AddOp.Caption := 'Добавить страну';
  Btn_DelOp.Caption := 'Удалить страну';
end;

procedure TMainForm.FormShow(Sender: TObject);
begin
  DM.OpenAllDataSets;
  PopulateFilterCombos;
  SetupGridColumns;
  ApplyRolePolicy;
  ApplyFilters;
end;

procedure TMainForm.PopulateFilterCombos;
var
  PrevType, PrevCountry, PrevCal, PrevAct, PrevSvc: Integer;

  procedure FillFromTable(CB: TComboBox; DS: TDataSet; const IdField, NameField: string;
    AddAllItem: Boolean; KeepID: Integer);
  var
    Idx, SelIdx: Integer;
  begin
    CB.Items.BeginUpdate;
    try
      CB.Items.Clear;
      SelIdx := 0;
      if AddAllItem then
        CB.Items.AddObject('Все', TObject(0));
      DS.First;
      while not DS.Eof do
      begin
        Idx := CB.Items.AddObject(DS.FieldByName(NameField).AsString,
          TObject(NativeInt(DS.FieldByName(IdField).AsInteger)));
        if DS.FieldByName(IdField).AsInteger = KeepID then
          SelIdx := Idx;
        DS.Next;
      end;
      if CB.Items.Count > 0 then
        CB.ItemIndex := SelIdx;
    finally
      CB.Items.EndUpdate;
    end;
  end;

begin
  FIsUpdatingFilters := True;
  try
    PrevType := SelectedComboID(CB_Type);
    PrevCountry := SelectedComboID(CB_Country);
    PrevCal := SelectedComboID(CB_Caliber);
    PrevAct := SelectedComboID(CB_Action);
    PrevSvc := CB_Service.ItemIndex;

    FillFromTable(CB_Type, DM.T_weapon_types, 'IDwt', 'wtName', True, PrevType);
    FillFromTable(CB_Country, DM.T_countries, 'IDcountry', 'cName', True, PrevCountry);
    FillFromTable(CB_Caliber, DM.T_calibers, 'IDcaliber', 'calName', True, PrevCal);
    FillFromTable(CB_Action, DM.T_action_types, 'IDaction', 'aName', True, PrevAct);
    FillFromTable(CB_OpCountry, DM.T_countries, 'IDcountry', 'cName', False, 0);

    CB_Service.Items.BeginUpdate;
    try
      CB_Service.Items.Clear;
      CB_Service.Items.Add('Все статусы');
      CB_Service.Items.Add('На вооружении');
      CB_Service.Items.Add('Снято с вооружения');
      if (PrevSvc >= 0) and (PrevSvc < CB_Service.Items.Count) then
        CB_Service.ItemIndex := PrevSvc
      else
        CB_Service.ItemIndex := 0;
    finally
      CB_Service.Items.EndUpdate;
    end;
  finally
    FIsUpdatingFilters := False;
  end;
end;

procedure TMainForm.SetupGridColumns;

  procedure AddCol(Grid: TDBGrid; const FieldName, Title: string; Width: Integer);
  var
    Col: TColumn;
  begin
    Col := Grid.Columns.Add;
    Col.FieldName := FieldName;
    Col.Title.Caption := Title;
    Col.Width := Width;
  end;

begin
  DBGrid_Weapons.Columns.Clear;
  AddCol(DBGrid_Weapons, 'wName', 'Наименование ▲', 210);
  AddCol(DBGrid_Weapons, 'wIndex', 'Индекс', 90);
  AddCol(DBGrid_Weapons, 'wtName', 'Тип оружия', 150);
  AddCol(DBGrid_Weapons, 'mName', 'Производитель', 165);
  AddCol(DBGrid_Weapons, 'cName', 'Страна', 100);
  AddCol(DBGrid_Weapons, 'calName', 'Калибр', 135);
  AddCol(DBGrid_Weapons, 'wYear', 'Год', 55);
  AddCol(DBGrid_Weapons, 'wWeightKg', 'Масса, кг', 75);
  AddCol(DBGrid_Weapons, 'wRangeM', 'Дальность, м', 90);
  AddCol(DBGrid_Weapons, 'wFireRate', 'Темп, в/м', 75);
  AddCol(DBGrid_Weapons, 'wMagCapacity', 'Магазин', 65);
  AddCol(DBGrid_Weapons, 'wServiceText', 'Статус', 135);

  DBGrid_Mods.Columns.Clear;
  AddCol(DBGrid_Mods, 'modName', 'Модификация', 130);
  AddCol(DBGrid_Mods, 'modYear', 'Год', 50);
  AddCol(DBGrid_Mods, 'modChanges', 'Отличия', 200);

  DBGrid_Ops.Columns.Clear;
  AddCol(DBGrid_Ops, 'cName', 'Страна', 145);
  AddCol(DBGrid_Ops, 'opStartYear', 'С года', 60);
  AddCol(DBGrid_Ops, 'opEndYear', 'По год', 60);
  AddCol(DBGrid_Ops, 'opStatus', 'Статус', 120);
end;

function TMainForm.SelectedComboID(CB: TComboBox): Integer;
begin
  if (CB.ItemIndex >= 0) and (CB.ItemIndex < CB.Items.Count) then
    Result := Integer(NativeInt(CB.Items.Objects[CB.ItemIndex]))
  else
    Result := 0;
end;

procedure TMainForm.ApplyFilters;
begin
  if FIsUpdatingFilters then
    Exit;

  DM.ApplyCatalogFilter(
    E_Search.Text,
    SelectedComboID(CB_Type),
    SelectedComboID(CB_Country),
    SelectedComboID(CB_Caliber),
    SelectedComboID(CB_Action),
    CB_Service.ItemIndex,
    SE_YearFrom.Value,
    SE_YearTo.Value,
    Chk_YearFilter.Checked,
    FSortField,
    FSortAsc
  );
  UpdateStatusBar;
end;

procedure TMainForm.FilterControlChange(Sender: TObject);
begin
  ApplyFilters;
end;

procedure TMainForm.Btn_ResetFiltersClick(Sender: TObject);
begin
  FIsUpdatingFilters := True;
  try
    E_Search.Text := '';
    if CB_Type.Items.Count > 0 then CB_Type.ItemIndex := 0;
    if CB_Country.Items.Count > 0 then CB_Country.ItemIndex := 0;
    if CB_Caliber.Items.Count > 0 then CB_Caliber.ItemIndex := 0;
    if CB_Action.Items.Count > 0 then CB_Action.ItemIndex := 0;
    if CB_Service.Items.Count > 0 then CB_Service.ItemIndex := 0;
    Chk_YearFilter.Checked := False;
    SE_YearFrom.Value := 1890;
    SE_YearTo.Value := 2025;
  finally
    FIsUpdatingFilters := False;
  end;
  ApplyFilters;
end;

procedure TMainForm.WeaponChangedHandler(Sender: TObject);
begin
  UpdateCardView;
  UpdateStatusBar;
end;

procedure TMainForm.UpdateCardView;
var
  DS: TDataSet;
begin
  DS := DM.Q_Catalog;
  if (not DS.Active) or DS.IsEmpty then
  begin
    Img_Weapon.Picture.Assign(nil);
    Memo_Card.Lines.Text := 'Нет выбранного образца оружия.';
    Exit;
  end;

  TDM.LoadBlobToImage(DS.FieldByName('wPhoto'), Img_Weapon);

  Memo_Card.Lines.BeginUpdate;
  try
    Memo_Card.Lines.Clear;
    Memo_Card.Lines.Add(DS.FieldByName('wName').AsString);
    Memo_Card.Lines.Add('----------------------------------------');
    Memo_Card.Lines.Add('Индекс: ' + DS.FieldByName('wIndex').AsString);
    Memo_Card.Lines.Add('Тип: ' + DS.FieldByName('wtName').AsString);
    Memo_Card.Lines.Add('Производитель: ' + DS.FieldByName('mName').AsString +
      ' (' + DS.FieldByName('cName').AsString + ')');
    Memo_Card.Lines.Add('Калибр: ' + DS.FieldByName('calName').AsString);
    Memo_Card.Lines.Add('Автоматика: ' + DS.FieldByName('aName').AsString);
    Memo_Card.Lines.Add('Год разработки/принятия: ' + DS.FieldByName('wYear').AsString);
    Memo_Card.Lines.Add('Масса: ' + FormatFloat('0.##', DS.FieldByName('wWeightKg').AsFloat) + ' кг');
    Memo_Card.Lines.Add('Длина / ствол: ' + DS.FieldByName('wLengthMm').AsString + ' / ' +
      DS.FieldByName('wBarrelMm').AsString + ' мм');
    Memo_Card.Lines.Add('Прицельная дальность: ' + DS.FieldByName('wRangeM').AsString + ' м');
    Memo_Card.Lines.Add('Темп стрельбы: ' + DS.FieldByName('wFireRate').AsString + ' выстр/мин');
    Memo_Card.Lines.Add('Ёмкость магазина: ' + DS.FieldByName('wMagCapacity').AsString + ' патр.');
    Memo_Card.Lines.Add('Статус: ' + DS.FieldByName('wServiceText').AsString);
    Memo_Card.Lines.Add('');
    Memo_Card.Lines.Add('Описание:');
    Memo_Card.Lines.Add(DS.FieldByName('wDescription').AsString);
  finally
    Memo_Card.Lines.EndUpdate;
  end;
end;

procedure TMainForm.UpdateStatusBar;
var
  Cnt: Integer;
begin
  if DM.Q_Catalog.Active then
    Cnt := DM.Q_Catalog.RecordCount
  else
    Cnt := 0;
  StatusBar1.Panels[0].Text :=
    Format('Пользователь: %s (%s)', [DM.CurrentFullName, DM.CurrentRoleName]);
  StatusBar1.Panels[1].Text := Format('Найдено образцов: %d', [Cnt]);
  StatusBar1.Panels[2].Text := 'БД: ' + DM.LastServerInfo;
end;

procedure TMainForm.ApplyRolePolicy;
begin
  Btn_AddWeapon.Visible := DM.CanEdit;
  Btn_EditWeapon.Visible := DM.CanEdit;
  Btn_DeleteWeapon.Visible := DM.CanEdit;

  PM_Edit.Visible := DM.CanEdit;
  PM_Delete.Visible := DM.CanEdit;

  P_ModEdit.Visible := DM.CanEdit;
  P_OpEdit.Visible := DM.CanEdit;

  MI_Admin.Visible := DM.IsAdmin;
  UpdateStatusBar;
end;

procedure TMainForm.DBGrid_WeaponsTitleClick(Column: TColumn);
var
  I: Integer;
  BaseTitle: string;
begin
  if Column.FieldName = '' then
    Exit;

  if SameText(FSortField, Column.FieldName) then
    FSortAsc := not FSortAsc
  else
  begin
    FSortField := Column.FieldName;
    FSortAsc := True;
  end;

  for I := 0 to DBGrid_Weapons.Columns.Count - 1 do
  begin
    BaseTitle := DBGrid_Weapons.Columns[I].Title.Caption;
    BaseTitle := StringReplace(BaseTitle, ' ▲', '', [rfReplaceAll]);
    BaseTitle := StringReplace(BaseTitle, ' ▼', '', [rfReplaceAll]);
    if DBGrid_Weapons.Columns[I] = Column then
    begin
      if FSortAsc then
        BaseTitle := BaseTitle + ' ▲'
      else
        BaseTitle := BaseTitle + ' ▼';
    end;
    DBGrid_Weapons.Columns[I].Title.Caption := BaseTitle;
  end;

  ApplyFilters;
end;

procedure TMainForm.DBGrid_WeaponsDrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn; State: TGridDrawState);
var
  Grid: TDBGrid;
begin
  Grid := TDBGrid(Sender);
  if (not (gdSelected in State)) and DM.Q_Catalog.Active and (not DM.Q_Catalog.IsEmpty) then
  begin
    if DM.Q_Catalog.FieldByName('wInService').AsInteger = 0 then
    begin
      Grid.Canvas.Brush.Color := $00F2F2F2;
      Grid.Canvas.Font.Color := $00606060;
    end
    else
    begin
      Grid.Canvas.Brush.Color := clWindow;
      Grid.Canvas.Font.Color := clWindowText;
    end;
  end;
  Grid.DefaultDrawColumnCell(Rect, DataCol, Column, State);
end;

procedure TMainForm.DBGrid_WeaponsDblClick(Sender: TObject);
begin
  if DM.CanEdit then
    Btn_EditWeaponClick(Sender)
  else
    Btn_PassportClick(Sender);
end;

procedure TMainForm.Btn_AddWeaponClick(Sender: TObject);
begin
  if not DM.CanEdit then Exit;
  if WeaponEditForm.OpenForAdd then
  begin
    DM.T_weapons.Requery;
    ApplyFilters;
  end;
end;

procedure TMainForm.Btn_EditWeaponClick(Sender: TObject);
var
  WID: Integer;
begin
  if not DM.CanEdit then Exit;
  WID := DM.GetCurrentWeaponID;
  if WID <= 0 then
  begin
    MessageDlg('Выберите образец оружия в таблице.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if WeaponEditForm.OpenForEdit(WID) then
  begin
    DM.T_weapons.Requery;
    ApplyFilters;
    DM.Q_Catalog.Locate('IDweapon', WID, []);
  end;
end;

procedure TMainForm.Btn_DeleteWeaponClick(Sender: TObject);
var
  WID: Integer;
  WName: string;
begin
  if not DM.CanEdit then Exit;
  WID := DM.GetCurrentWeaponID;
  if WID <= 0 then
  begin
    MessageDlg('Выберите образец оружия для удаления.', mtInformation, [mbOK], 0);
    Exit;
  end;
  WName := DM.Q_Catalog.FieldByName('wName').AsString;
  if MessageDlg('Удалить образец "' + WName + '" и связанные модификации/эксплуатантов?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      DM.ADOConnection1.Execute('DELETE FROM weapons WHERE IDweapon = ' + IntToStr(WID));
      DM.T_weapons.Requery;
      ApplyFilters;
    except
      on E: Exception do
        MessageDlg('Не удалось удалить образец: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TMainForm.Btn_AddModClick(Sender: TObject);
var
  WID: Integer;
begin
  if not DM.CanEdit then Exit;
  WID := DM.GetCurrentWeaponID;
  if WID <= 0 then Exit;
  if (Trim(E_ModName.Text) = '') or (Trim(E_ModChanges.Text) = '') then
  begin
    MessageDlg('Укажите название модификации и описание отличий.', mtWarning, [mbOK], 0);
    Exit;
  end;
  try
    DM.Q_Exec.Close;
    DM.Q_Exec.SQL.Text :=
      'INSERT INTO modifications (IDweapon, modName, modYear, modChanges) ' +
      'VALUES (:pWID, :pName, :pYear, :pChanges)';
    DM.Q_Exec.Parameters.ParamByName('pWID').Value := WID;
    DM.Q_Exec.Parameters.ParamByName('pName').Value := Trim(E_ModName.Text);
    DM.Q_Exec.Parameters.ParamByName('pYear').Value := SE_ModYear.Value;
    DM.Q_Exec.Parameters.ParamByName('pChanges').Value := Trim(E_ModChanges.Text);
    DM.Q_Exec.ExecSQL;

    E_ModName.Text := '';
    E_ModChanges.Text := '';
    DM.LoadWeaponDetails(WID);
  except
    on E: Exception do
      MessageDlg('Ошибка добавления модификации: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TMainForm.Btn_DelModClick(Sender: TObject);
var
  ModID, WID: Integer;
begin
  if not DM.CanEdit then Exit;
  WID := DM.GetCurrentWeaponID;
  if (WID <= 0) or DM.Q_Modifications.IsEmpty then Exit;
  ModID := DM.Q_Modifications.FieldByName('IDmod').AsInteger;
  if MessageDlg('Удалить выбранную модификацию?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DM.ADOConnection1.Execute('DELETE FROM modifications WHERE IDmod = ' + IntToStr(ModID));
    DM.LoadWeaponDetails(WID);
  end;
end;

procedure TMainForm.Chk_OpEndClick(Sender: TObject);
begin
  SE_OpEnd.Enabled := Chk_OpEnd.Checked;
end;

procedure TMainForm.Btn_AddOpClick(Sender: TObject);
var
  WID, CountryID: Integer;
begin
  if not DM.CanEdit then Exit;
  WID := DM.GetCurrentWeaponID;
  CountryID := SelectedComboID(CB_OpCountry);
  if (WID <= 0) or (CountryID <= 0) then Exit;
  try
    DM.Q_Exec.Close;
    if Chk_OpEnd.Checked then
    begin
      DM.Q_Exec.SQL.Text :=
        'INSERT INTO weapon_operators (IDweapon, IDcountry, opStartYear, opEndYear, opStatus) ' +
        'VALUES (:pWID, :pCID, :pStart, :pEnd, ''Снято с вооружения'')';
      DM.Q_Exec.Parameters.ParamByName('pEnd').Value := SE_OpEnd.Value;
    end
    else
      DM.Q_Exec.SQL.Text :=
        'INSERT INTO weapon_operators (IDweapon, IDcountry, opStartYear, opEndYear, opStatus) ' +
        'VALUES (:pWID, :pCID, :pStart, NULL, ''На вооружении'')';

    DM.Q_Exec.Parameters.ParamByName('pWID').Value := WID;
    DM.Q_Exec.Parameters.ParamByName('pCID').Value := CountryID;
    DM.Q_Exec.Parameters.ParamByName('pStart').Value := SE_OpStart.Value;
    DM.Q_Exec.ExecSQL;

    DM.LoadWeaponDetails(WID);
  except
    on E: Exception do
      MessageDlg('Ошибка добавления эксплуатанта: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TMainForm.Btn_DelOpClick(Sender: TObject);
var
  WID, CountryID: Integer;
begin
  if not DM.CanEdit then Exit;
  WID := DM.GetCurrentWeaponID;
  if (WID <= 0) or DM.Q_Operators.IsEmpty then Exit;
  CountryID := DM.Q_Operators.FieldByName('IDcountry').AsInteger;
  if MessageDlg('Удалить выбранную страну-эксплуатанта?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    DM.ADOConnection1.Execute(
      Format('DELETE FROM weapon_operators WHERE IDweapon = %d AND IDcountry = %d', [WID, CountryID]));
    DM.LoadWeaponDetails(WID);
  end;
end;

procedure TMainForm.Btn_PassportClick(Sender: TObject);
var
  WID: Integer;
begin
  WID := DM.GetCurrentWeaponID;
  if WID <= 0 then
  begin
    MessageDlg('Выберите образец оружия для формирования паспорта.', mtInformation, [mbOK], 0);
    Exit;
  end;
  ShowWeaponPassportReport(WID);
end;

procedure TMainForm.Btn_CompareClick(Sender: TObject);
begin
  CompareForm.PrepareAndShow(DM.GetCurrentWeaponID);
end;

procedure TMainForm.Btn_ChartsClick(Sender: TObject);
begin
  ChartsForm.ShowModal;
end;

procedure TMainForm.Btn_DictsClick(Sender: TObject);
begin
  DictForm.ShowModal;
  DM.OpenAllDataSets;
  PopulateFilterCombos;
  ApplyFilters;
end;

procedure TMainForm.MI_RepCatalogClick(Sender: TObject);
begin
  ShowCatalogReport;
end;

procedure TMainForm.MI_RepMfgClick(Sender: TObject);
begin
  ShowManufacturersReport;
end;

procedure TMainForm.MI_UsersClick(Sender: TObject);
begin
  if DM.IsAdmin then
    UsersForm.ShowModal;
end;

procedure TMainForm.MI_SwitchUserClick(Sender: TObject);
var
  LF: TLoginForm;
begin
  LF := TLoginForm.Create(Self);
  try
    if LF.ShowModal = mrOk then
      ApplyRolePolicy;
  finally
    LF.Free;
  end;
end;

procedure TMainForm.MI_RefreshClick(Sender: TObject);
begin
  DM.OpenAllDataSets;
  PopulateFilterCombos;
  ApplyFilters;
end;

procedure TMainForm.MI_AboutClick(Sender: TObject);
begin
  MessageDlg(
    'Информационная система «Справочник по стрелковому оружию»' + sLineBreak +
    'Курсовая работа по дисциплине «Базы данных»' + sLineBreak +
    'СУБД: MySQL / MariaDB (ODBC Win64)' + sLineBreak +
    'Клиент: Delphi VCL x64',
    mtInformation, [mbOK], 0);
end;

procedure TMainForm.MI_ExitClick(Sender: TObject);
begin
  Close;
end;

end.

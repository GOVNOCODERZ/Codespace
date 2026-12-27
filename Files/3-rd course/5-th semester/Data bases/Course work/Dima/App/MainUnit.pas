unit MainUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.CommCtrl, System.SysUtils,
  System.Classes, System.UITypes, System.Generics.Collections,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.Grids,
  Vcl.DBGrids, Vcl.Menus, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  Vcl.Samples.Spin, Vcl.Buttons, Vcl.ImgList, DMUnit;

type
  TCardImageRec = record
    FullPath: string;
    Caption: string;
    IsPrimary: Boolean;
  end;

  TLightboxForm = class(TForm)
  private
    FImages: TList<TCardImageRec>;
    FIdx: Integer;
    FImg: TImage;
    FLbl: TLabel;
    FBtnPrev: TButton;
    FBtnNext: TButton;
    procedure ShowCurrent;
    procedure PrevClick(Sender: TObject);
    procedure NextClick(Sender: TObject);
    procedure FormKeyDownHandler(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor CreatePreview(AOwner: TComponent; const ATitle: string;
      AImages: TList<TCardImageRec>; AStartIdx: Integer);
  end;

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
    Lbl_Photo: TLabel;
    CB_Photo: TComboBox;
    Lbl_Service: TLabel;
    CB_Service: TComboBox;
    Chk_YearFilter: TCheckBox;
    SE_YearFrom: TSpinEdit;
    Lbl_YearDash: TLabel;
    SE_YearTo: TSpinEdit;
    Btn_ResetFilters: TButton;
    SB_ViewTable: TSpeedButton;
    SB_ViewTiles: TSpeedButton;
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
    LV_Weapons: TListView;
    PageControl_Details: TPageControl;
    TS_Card: TTabSheet;
    P_PhotoBox: TPanel;
    Img_Weapon: TImage;
    P_PhotoNav: TPanel;
    Btn_PrevImg: TButton;
    Lbl_ImgCounter: TLabel;
    Btn_NextImg: TButton;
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
    MI_View: TMenuItem;
    MI_ViewTable: TMenuItem;
    MI_ViewTiles: TMenuItem;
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
    IL_Thumbs: TImageList;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FilterControlChange(Sender: TObject);
    procedure Btn_ResetFiltersClick(Sender: TObject);
    procedure ViewModeClick(Sender: TObject);
    procedure MI_ViewTableClick(Sender: TObject);
    procedure MI_ViewTilesClick(Sender: TObject);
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
    procedure LV_WeaponsSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure LV_WeaponsKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Btn_PrevImgClick(Sender: TObject);
    procedure Btn_NextImgClick(Sender: TObject);
    procedure Img_WeaponClick(Sender: TObject);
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
    FIsTileView: Boolean;
    FTilesDirty: Boolean;
    FSyncingListView: Boolean;
    FCardImages: TList<TCardImageRec>;
    FCurrentImgIdx: Integer;
    FThumbCache: TObjectDictionary<string, TBitmap>;
    procedure WeaponChangedHandler(Sender: TObject);
    procedure SetupRussianCaptions;
    procedure SetupGridColumns;
    procedure PopulateStaticCombos;
    procedure RefreshCascadingCombos(out ResetOccurred: Boolean);
    procedure ApplyFilters;
    procedure UpdateCardView;
    procedure DisplayCardImage(Idx: Integer);
    procedure RebuildTileView;
    procedure SyncTileSelectionToCurrent;
    procedure SetViewMode(TileMode: Boolean);
    procedure UpdateStatusBar;
    procedure ApplyRolePolicy;
    function SelectedComboID(CB: TComboBox): Integer;
    function GetCachedThumb(const FullPath: string): TBitmap;
    class function MakeShortWeaponName(const FullName: string): string;
  public
    procedure ClearThumbCache;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses
  LoginUnit, WeaponEditUnit, DictUnit, ChartsUnit, CompareUnit, UsersUnit, ReportUnit;

const
  THUMB_W = 144;
  THUMB_H = 96;

{ TLightboxForm }

constructor TLightboxForm.CreatePreview(AOwner: TComponent; const ATitle: string;
  AImages: TList<TCardImageRec>; AStartIdx: Integer);
var
  PBottom: TPanel;
  BtnClose: TButton;
begin
  inherited CreateNew(AOwner);
  FImages := AImages;
  FIdx := AStartIdx;
  if FIdx < 0 then FIdx := 0;
  if FIdx >= FImages.Count then FIdx := FImages.Count - 1;

  Caption := ATitle;
  Width := 920;
  Height := 640;
  Position := poScreenCenter;
  Color := clWhite;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  KeyPreview := True;
  OnKeyDown := FormKeyDownHandler;

  PBottom := TPanel.Create(Self);
  PBottom.Parent := Self;
  PBottom.Align := alBottom;
  PBottom.Height := 46;
  PBottom.BevelOuter := bvNone;
  PBottom.Color := clBtnFace;
  PBottom.ParentBackground := False;

  FBtnPrev := TButton.Create(Self);
  FBtnPrev.Parent := PBottom;
  FBtnPrev.SetBounds(12, 8, 95, 30);
  FBtnPrev.Caption := '< Назад';
  FBtnPrev.OnClick := PrevClick;

  FBtnNext := TButton.Create(Self);
  FBtnNext.Parent := PBottom;
  FBtnNext.SetBounds(115, 8, 95, 30);
  FBtnNext.Caption := 'Вперёд >';
  FBtnNext.OnClick := NextClick;

  BtnClose := TButton.Create(Self);
  BtnClose.Parent := PBottom;
  BtnClose.Align := alRight;
  BtnClose.Width := 110;
  BtnClose.Caption := 'Закрыть';
  BtnClose.Cancel := True;
  BtnClose.ModalResult := mrClose;

  FLbl := TLabel.Create(Self);
  FLbl.Parent := PBottom;
  FLbl.SetBounds(222, 8, 560, 30);
  FLbl.Anchors := [akLeft, akRight, akTop];
  FLbl.Layout := tlCenter;
  FLbl.Alignment := taCenter;
  FLbl.EllipsisPosition := epEndEllipsis;

  FImg := TImage.Create(Self);
  FImg.Parent := Self;
  FImg.Align := alClient;
  FImg.Center := True;
  FImg.Proportional := True;

  ShowCurrent;
end;

procedure TLightboxForm.ShowCurrent;
var
  Rec: TCardImageRec;
begin
  if (FImages = nil) or (FImages.Count = 0) then
  begin
    FImg.Picture.Assign(nil);
    FLbl.Caption := 'Нет изображений';
    FBtnPrev.Enabled := False;
    FBtnNext.Enabled := False;
    Exit;
  end;

  Rec := FImages[FIdx];
  TDM.LoadFileToImage(Rec.FullPath, FImg);
  if Rec.Caption <> '' then
    FLbl.Caption := Format('%d / %d — %s', [FIdx + 1, FImages.Count, Rec.Caption])
  else
    FLbl.Caption := Format('%d / %d', [FIdx + 1, FImages.Count]);

  FBtnPrev.Enabled := FImages.Count > 1;
  FBtnNext.Enabled := FImages.Count > 1;
end;

procedure TLightboxForm.PrevClick(Sender: TObject);
begin
  if (FImages = nil) or (FImages.Count <= 1) then Exit;
  FIdx := (FIdx - 1 + FImages.Count) mod FImages.Count;
  ShowCurrent;
end;

procedure TLightboxForm.NextClick(Sender: TObject);
begin
  if (FImages = nil) or (FImages.Count <= 1) then Exit;
  FIdx := (FIdx + 1) mod FImages.Count;
  ShowCurrent;
end;

procedure TLightboxForm.FormKeyDownHandler(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_LEFT then
    PrevClick(Self)
  else if Key = VK_RIGHT then
    NextClick(Self)
  else if Key = VK_ESCAPE then
    ModalResult := mrClose;
end;

{ TMainForm }

procedure TMainForm.FormCreate(Sender: TObject);
begin
  FSortField := 'wName';
  FSortAsc := True;
  FIsUpdatingFilters := False;
  FIsTileView := False;
  FTilesDirty := True;
  FSyncingListView := False;
  FCurrentImgIdx := 0;
  FCardImages := TList<TCardImageRec>.Create;
  FThumbCache := TObjectDictionary<string, TBitmap>.Create([doOwnsValues]);
  SetupRussianCaptions;
  DM.OnWeaponChanged := WeaponChangedHandler;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  DM.OnWeaponChanged := nil;
  FThumbCache.Free;
  FCardImages.Free;
end;

procedure TMainForm.ClearThumbCache;
begin
  FThumbCache.Clear;
  FTilesDirty := True;
end;

function TMainForm.GetCachedThumb(const FullPath: string): TBitmap;
var
  Key: string;
begin
  Key := AnsiLowerCase(Trim(FullPath));
  if not FThumbCache.TryGetValue(Key, Result) then
  begin
    Result := TDM.CreateThumbnailBitmap(FullPath, THUMB_W, THUMB_H);
    FThumbCache.Add(Key, Result);
  end;
end;

class function TMainForm.MakeShortWeaponName(const FullName: string): string;
var
  S: string;
begin
  S := Trim(FullName);
  if SameText(S, 'Пистолет Макарова (ПМ)') then Exit('ПМ');
  if SameText(S, 'Автоматический пистолет Стечкина (АПС)') then Exit('АПС');
  if SameText(S, 'Пистолет Ярыгина «Грач» (ПЯ)') then Exit('ПЯ «Грач»');
  if SameText(S, 'СВД (Снайперская винтовка Драгунова)') then Exit('СВД');
  if SameText(S, 'ПКМ (Пулемёт Калашникова модернизированный)') then Exit('ПКМ');
  if SameText(S, 'Винтовка Мосина обр. 1891/30 г.') then Exit('Винтовка Мосина');
  if SameText(S, 'Heckler & Koch MP5') then Exit('HK MP5');
  if SameText(S, 'Heckler & Koch HK416') then Exit('HK416');
  if SameText(S, 'Accuracy International AWM') then Exit('AI AWM');
  if SameText(S, 'Benelli M4 Super 90') then Exit('Benelli M4');
  if SameText(S, 'FN Minimi (M249 SAW)') then Exit('FN Minimi');
  if SameText(S, 'Heckler & Koch G36') then Exit('HK G36');
  if SameText(S, 'Heckler & Koch G3') then Exit('HK G3');
  if SameText(S, 'FN Browning Hi-Power') then Exit('FN Hi-Power');
  if SameText(S, 'FN MAG (M240)') then Exit('FN MAG');
  if SameText(S, 'IWI Tavor TAR-21') then Exit('Tavor TAR-21');
  if SameText(S, 'Karabiner 31 (K31)') then Exit('K31');
  if SameText(S, 'Lee-Enfield No. 4 Mk I') then Exit('Lee-Enfield');
  if SameText(S, 'CZ Scorpion EVO 3 A1') then Exit('Scorpion EVO 3');
  if SameText(S, 'Type 56 (Тип 56)') then Exit('Type 56');
  if SameText(S, 'QSZ-92 (Type 92)') then Exit('QSZ-92');
  if SameText(S, 'QBU-88 (Type 88)') then Exit('QBU-88');
  if SameText(S, 'StG 44 (Sturmgewehr 44)') then Exit('StG 44');
  if SameText(S, 'Ak 5 (Automatkarbin 5)') then Exit('Ak 5');
  if SameText(S, 'Winchester Model 1897') then Exit('Winchester 1897');
  Result := S;
end;

procedure TMainForm.SetupRussianCaptions;
begin
  Caption := 'Справочник по стрелковому оружию';

  MI_File.Caption := 'Файл';
  MI_SwitchUser.Caption := 'Сменить пользователя...';
  MI_Refresh.Caption := 'Обновить данные';
  MI_About.Caption := 'О программе';
  MI_Exit.Caption := 'Выход';

  MI_View.Caption := 'Вид';
  MI_ViewTable.Caption := 'Таблица';
  MI_ViewTiles.Caption := 'Плитка (иконки)';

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

  Lbl_Search.Caption := 'Поиск по каталогу:';
  E_Search.TextHint := 'Название, индекс, завод, калибр...';
  Lbl_Type.Caption := 'Тип оружия:';
  Lbl_Country.Caption := 'Страна:';
  Lbl_Caliber.Caption := 'Калибр:';
  Lbl_Action.Caption := 'Автоматика:';
  Lbl_Photo.Caption := 'Наличие фото:';
  Lbl_Service.Caption := 'Статус:';
  Chk_YearFilter.Caption := 'Период (год):';
  Lbl_YearDash.Caption := '—';
  Btn_ResetFilters.Caption := 'Сбросить фильтры';
  SB_ViewTable.Caption := 'Таблица';
  SB_ViewTiles.Caption := 'Плитка (иконки)';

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

  Lbl_ImgCounter.Caption := 'Нет изображений';
  Img_Weapon.Hint := 'Нажмите для просмотра в полном размере';
  Img_Weapon.ShowHint := True;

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
  PopulateStaticCombos;
  SetupGridColumns;
  ListView_SetIconSpacing(LV_Weapons.Handle, 168, 136);
  ApplyRolePolicy;
  ApplyFilters;
end;

procedure TMainForm.PopulateStaticCombos;
var
  Idx, PrevSvc, PrevPhoto: Integer;
begin
  FIsUpdatingFilters := True;
  try
    PrevSvc := CB_Service.ItemIndex;
    PrevPhoto := CB_Photo.ItemIndex;

    CB_OpCountry.Items.BeginUpdate;
    try
      CB_OpCountry.Items.Clear;
      DM.T_countries.First;
      while not DM.T_countries.Eof do
      begin
        Idx := CB_OpCountry.Items.AddObject(
          DM.T_countries.FieldByName('cName').AsString,
          TObject(NativeInt(DM.T_countries.FieldByName('IDcountry').AsInteger)));
        if Idx = 0 then
          CB_OpCountry.ItemIndex := 0;
        DM.T_countries.Next;
      end;
    finally
      CB_OpCountry.Items.EndUpdate;
    end;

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

    CB_Photo.Items.BeginUpdate;
    try
      CB_Photo.Items.Clear;
      CB_Photo.Items.Add('Все');
      CB_Photo.Items.Add('Только с фото');
      CB_Photo.Items.Add('Без фото');
      if (PrevPhoto >= 0) and (PrevPhoto < CB_Photo.Items.Count) then
        CB_Photo.ItemIndex := PrevPhoto
      else
        CB_Photo.ItemIndex := 0;
    finally
      CB_Photo.Items.EndUpdate;
    end;
  finally
    FIsUpdatingFilters := False;
  end;
end;

procedure TMainForm.RefreshCascadingCombos(out ResetOccurred: Boolean);
var
  CurType, CurCountry, CurCal, CurAct, SvcMode, PhotoMode: Integer;
  NewIdx: Integer;
begin
  ResetOccurred := False;
  CurType := SelectedComboID(CB_Type);
  CurCountry := SelectedComboID(CB_Country);
  CurCal := SelectedComboID(CB_Caliber);
  CurAct := SelectedComboID(CB_Action);
  SvcMode := CB_Service.ItemIndex;
  PhotoMode := CB_Photo.ItemIndex;

  FIsUpdatingFilters := True;
  try
    DM.PopulateCascadingFilter('IDwt', 'wtName', 'type',
      E_Search.Text, CurType, CurCountry, CurCal, CurAct, SvcMode, PhotoMode,
      SE_YearFrom.Value, SE_YearTo.Value, Chk_YearFilter.Checked,
      CB_Type.Items, CurType, NewIdx);
    CB_Type.ItemIndex := NewIdx;
    if (CurType > 0) and (NewIdx = 0) then
    begin
      CurType := 0;
      ResetOccurred := True;
    end;

    DM.PopulateCascadingFilter('IDcountry', 'cName', 'country',
      E_Search.Text, CurType, CurCountry, CurCal, CurAct, SvcMode, PhotoMode,
      SE_YearFrom.Value, SE_YearTo.Value, Chk_YearFilter.Checked,
      CB_Country.Items, CurCountry, NewIdx);
    CB_Country.ItemIndex := NewIdx;
    if (CurCountry > 0) and (NewIdx = 0) then
    begin
      CurCountry := 0;
      ResetOccurred := True;
    end;

    DM.PopulateCascadingFilter('IDcaliber', 'calName', 'caliber',
      E_Search.Text, CurType, CurCountry, CurCal, CurAct, SvcMode, PhotoMode,
      SE_YearFrom.Value, SE_YearTo.Value, Chk_YearFilter.Checked,
      CB_Caliber.Items, CurCal, NewIdx);
    CB_Caliber.ItemIndex := NewIdx;
    if (CurCal > 0) and (NewIdx = 0) then
    begin
      CurCal := 0;
      ResetOccurred := True;
    end;

    DM.PopulateCascadingFilter('IDaction', 'aName', 'action',
      E_Search.Text, CurType, CurCountry, CurCal, CurAct, SvcMode, PhotoMode,
      SE_YearFrom.Value, SE_YearTo.Value, Chk_YearFilter.Checked,
      CB_Action.Items, CurAct, NewIdx);
    CB_Action.ItemIndex := NewIdx;
    if (CurAct > 0) and (NewIdx = 0) then
      ResetOccurred := True;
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
  AddCol(DBGrid_Weapons, 'imgCount', 'Фото', 50);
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
var
  ResetOccurred: Boolean;
begin
  if FIsUpdatingFilters then
    Exit;

  RefreshCascadingCombos(ResetOccurred);
  DM.ApplyCatalogFilter(
    E_Search.Text,
    SelectedComboID(CB_Type),
    SelectedComboID(CB_Country),
    SelectedComboID(CB_Caliber),
    SelectedComboID(CB_Action),
    CB_Service.ItemIndex,
    CB_Photo.ItemIndex,
    SE_YearFrom.Value,
    SE_YearTo.Value,
    Chk_YearFilter.Checked,
    FSortField,
    FSortAsc
  );
  if ResetOccurred then
    RefreshCascadingCombos(ResetOccurred);

  FTilesDirty := True;
  if FIsTileView then
    RebuildTileView;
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
    if CB_Photo.Items.Count > 0 then CB_Photo.ItemIndex := 0;
    Chk_YearFilter.Checked := False;
    SE_YearFrom.Value := 1890;
    SE_YearTo.Value := 2025;
  finally
    FIsUpdatingFilters := False;
  end;
  ApplyFilters;
end;

procedure TMainForm.SetViewMode(TileMode: Boolean);
begin
  FIsTileView := TileMode;
  SB_ViewTable.Down := not TileMode;
  SB_ViewTiles.Down := TileMode;
  MI_ViewTable.Checked := not TileMode;
  MI_ViewTiles.Checked := TileMode;

  DBGrid_Weapons.Visible := not TileMode;
  LV_Weapons.Visible := TileMode;

  if TileMode then
  begin
    ListView_SetIconSpacing(LV_Weapons.Handle, 168, 136);
    if FTilesDirty then
      RebuildTileView
    else
      SyncTileSelectionToCurrent;
  end;
end;

procedure TMainForm.ViewModeClick(Sender: TObject);
begin
  SetViewMode(Sender = SB_ViewTiles);
end;

procedure TMainForm.MI_ViewTableClick(Sender: TObject);
begin
  SetViewMode(False);
end;

procedure TMainForm.MI_ViewTilesClick(Sender: TObject);
begin
  SetViewMode(True);
end;

procedure TMainForm.RebuildTileView;
var
  DS: TDataSet;
  BM: TBookmark;
  Item: TListItem;
  CurWID, RecWID, ImgIdx: Integer;
  RelPath, FullPath: string;
  Bmp: TBitmap;
  PathToIdx: TDictionary<string, Integer>;
  Key: string;
begin
  FTilesDirty := False;
  DS := DM.Q_Catalog;
  CurWID := DM.GetCurrentWeaponID;

  FSyncingListView := True;
  LV_Weapons.Items.BeginUpdate;
  PathToIdx := TDictionary<string, Integer>.Create;
  try
    LV_Weapons.Items.Clear;
    IL_Thumbs.Clear;

    if (not DS.Active) or DS.IsEmpty then
      Exit;

    DS.DisableControls;
    BM := DS.GetBookmark;
    try
      DS.First;
      while not DS.Eof do
      begin
        RecWID := DS.FieldByName('IDweapon').AsInteger;
        RelPath := DS.FieldByName('primaryImgPath').AsString;
        FullPath := DM.ResolveImageFullPath(RelPath);
        if (FullPath <> '') and FileExists(FullPath) then
          Key := AnsiLowerCase(FullPath)
        else
        begin
          FullPath := '';
          Key := '';
        end;

        if not PathToIdx.TryGetValue(Key, ImgIdx) then
        begin
          Bmp := GetCachedThumb(FullPath);
          ImgIdx := IL_Thumbs.Add(Bmp, nil);
          PathToIdx.Add(Key, ImgIdx);
        end;

        Item := LV_Weapons.Items.Add;
        Item.Caption := MakeShortWeaponName(DS.FieldByName('wName').AsString);
        Item.Data := Pointer(NativeInt(RecWID));
        Item.ImageIndex := ImgIdx;
        if RecWID = CurWID then
        begin
          Item.Selected := True;
          Item.Focused := True;
        end;
        DS.Next;
      end;
    finally
      if DS.BookmarkValid(BM) then
        DS.GotoBookmark(BM);
      DS.FreeBookmark(BM);
      DS.EnableControls;
    end;
  finally
    PathToIdx.Free;
    LV_Weapons.Items.EndUpdate;
    FSyncingListView := False;
  end;
end;

procedure TMainForm.SyncTileSelectionToCurrent;
var
  CurWID, I: Integer;
begin
  if (not FIsTileView) or FSyncingListView then Exit;
  CurWID := DM.GetCurrentWeaponID;
  FSyncingListView := True;
  try
    for I := 0 to LV_Weapons.Items.Count - 1 do
    begin
      if Integer(NativeInt(LV_Weapons.Items[I].Data)) = CurWID then
      begin
        LV_Weapons.Selected := LV_Weapons.Items[I];
        LV_Weapons.Items[I].MakeVisible(False);
        Exit;
      end;
    end;
  finally
    FSyncingListView := False;
  end;
end;

procedure TMainForm.LV_WeaponsSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
var
  WID: Integer;
begin
  if FSyncingListView or (not Selected) or (Item = nil) then Exit;
  WID := Integer(NativeInt(Item.Data));
  if (WID > 0) and (WID <> DM.GetCurrentWeaponID) then
  begin
    FSyncingListView := True;
    try
      DM.Q_Catalog.Locate('IDweapon', WID, []);
    finally
      FSyncingListView := False;
    end;
  end;
end;

procedure TMainForm.LV_WeaponsKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
    DBGrid_WeaponsDblClick(Sender);
end;

procedure TMainForm.WeaponChangedHandler(Sender: TObject);
begin
  UpdateCardView;
  UpdateStatusBar;
  if FIsTileView and (not FSyncingListView) then
    SyncTileSelectionToCurrent;
end;

procedure TMainForm.UpdateCardView;
var
  DS: TDataSet;
  Rec: TCardImageRec;
begin
  FCardImages.Clear;
  FCurrentImgIdx := 0;

  DS := DM.Q_Catalog;
  if (not DS.Active) or DS.IsEmpty then
  begin
    DisplayCardImage(-1);
    Memo_Card.Lines.Text := 'Нет выбранного образца оружия.';
    Exit;
  end;

  if DM.Q_Images.Active then
  begin
    DM.Q_Images.First;
    while not DM.Q_Images.Eof do
    begin
      Rec.FullPath := DM.ResolveImageFullPath(DM.Q_Images.FieldByName('imgFilePath').AsString);
      Rec.Caption := DM.Q_Images.FieldByName('imgCaption').AsString;
      Rec.IsPrimary := DM.Q_Images.FieldByName('imgIsPrimary').AsInteger = 1;
      FCardImages.Add(Rec);
      DM.Q_Images.Next;
    end;
  end;

  if FCardImages.Count > 0 then
    DisplayCardImage(0)
  else
    DisplayCardImage(-1);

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
    Memo_Card.Lines.Add('Изображений: ' + IntToStr(FCardImages.Count));
    Memo_Card.Lines.Add('');
    Memo_Card.Lines.Add('Описание:');
    Memo_Card.Lines.Add(DS.FieldByName('wDescription').AsString);
  finally
    Memo_Card.Lines.EndUpdate;
  end;
end;

procedure TMainForm.DisplayCardImage(Idx: Integer);
var
  Rec: TCardImageRec;
begin
  if (FCardImages.Count = 0) or (Idx < 0) or (Idx >= FCardImages.Count) then
  begin
    Img_Weapon.Picture.Assign(nil);
    Lbl_ImgCounter.Caption := 'Нет изображений';
    Btn_PrevImg.Enabled := False;
    Btn_NextImg.Enabled := False;
    Exit;
  end;

  FCurrentImgIdx := Idx;
  Rec := FCardImages[Idx];
  TDM.LoadFileToImage(Rec.FullPath, Img_Weapon);
  if (Rec.FullPath <> '') and (not FileExists(Rec.FullPath)) then
    Lbl_ImgCounter.Caption := Format('%d / %d — файл не найден', [Idx + 1, FCardImages.Count])
  else if Rec.Caption <> '' then
    Lbl_ImgCounter.Caption := Format('%d / %d — %s', [Idx + 1, FCardImages.Count, Rec.Caption])
  else
    Lbl_ImgCounter.Caption := Format('%d / %d', [Idx + 1, FCardImages.Count]);

  Btn_PrevImg.Enabled := FCardImages.Count > 1;
  Btn_NextImg.Enabled := FCardImages.Count > 1;
end;

procedure TMainForm.Btn_PrevImgClick(Sender: TObject);
begin
  if FCardImages.Count <= 1 then Exit;
  DisplayCardImage((FCurrentImgIdx - 1 + FCardImages.Count) mod FCardImages.Count);
end;

procedure TMainForm.Btn_NextImgClick(Sender: TObject);
begin
  if FCardImages.Count <= 1 then Exit;
  DisplayCardImage((FCurrentImgIdx + 1) mod FCardImages.Count);
end;

procedure TMainForm.Img_WeaponClick(Sender: TObject);
var
  LB: TLightboxForm;
  Title: string;
begin
  if FCardImages.Count = 0 then Exit;
  if DM.Q_Catalog.Active and (not DM.Q_Catalog.IsEmpty) then
    Title := DM.Q_Catalog.FieldByName('wName').AsString
  else
    Title := 'Просмотр изображения';
  LB := TLightboxForm.CreatePreview(Self, Title, FCardImages, FCurrentImgIdx);
  try
    LB.ShowModal;
  finally
    LB.Free;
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
    ClearThumbCache;
    DM.T_weapons.Requery;
    DM.T_weapon_images.Requery;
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
    MessageDlg('Выберите образец оружия в списке.', mtInformation, [mbOK], 0);
    Exit;
  end;
  if WeaponEditForm.OpenForEdit(WID) then
  begin
    ClearThumbCache;
    DM.T_weapons.Requery;
    DM.T_weapon_images.Requery;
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
  if MessageDlg('Удалить образец "' + WName + '" и связанные модификации/эксплуатантов/фото?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      DM.ADOConnection1.Execute('DELETE FROM weapons WHERE IDweapon = ' + IntToStr(WID));
      ClearThumbCache;
      DM.T_weapons.Requery;
      DM.T_weapon_images.Requery;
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
  ClearThumbCache;
  DM.OpenAllDataSets;
  PopulateStaticCombos;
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
  ClearThumbCache;
  DM.OpenAllDataSets;
  PopulateStaticCombos;
  ApplyFilters;
end;

procedure TMainForm.MI_AboutClick(Sender: TObject);
begin
  MessageDlg(
    'Информационная система «Справочник по стрелковому оружию»' + sLineBreak +
    'Курсовая работа по дисциплине «Базы данных»' + sLineBreak +
    'СУБД: MySQL / MariaDB (ODBC Win64)' + sLineBreak +
    'Клиент: Delphi VCL x64' + sLineBreak +
    'Хранение изображений: внешняя папка (' + DM.ImagesDir + ')',
    mtInformation, [mbOK], 0);
end;

procedure TMainForm.MI_ExitClick(Sender: TObject);
begin
  Close;
end;

end.

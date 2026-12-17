unit DictUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.Grids,
  Vcl.DBGrids, Vcl.DBCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.StdCtrls, Vcl.Mask,
  Vcl.Buttons;

type
  TDictForm = class(TForm)
    PageControl1: TPageControl;
    TS_Types: TTabSheet;
    DBNav_Types: TDBNavigator;
    DBGrid_Types: TDBGrid;
    TS_Countries: TTabSheet;
    DBNav_Countries: TDBNavigator;
    DBGrid_Countries: TDBGrid;
    TS_Manufacturers: TTabSheet;
    DBGrid_Mfg: TDBGrid;
    P_MfgControl: TPanel;
    P_MfgButtons: TPanel;
    Btn_MfgAdd: TButton;
    Btn_MfgEdit: TButton;
    Btn_MfgDel: TButton;
    P_MfgEdit: TPanel;
    Lbl_MfgName: TLabel;
    DBEdit_MfgName: TDBEdit;
    Lbl_MfgCountry: TLabel;
    DBL_MfgCountry: TDBLookupComboBox;
    Lbl_MfgYear: TLabel;
    DBEdit_MfgYear: TDBEdit;
    Lbl_MfgSite: TLabel;
    DBEdit_MfgSite: TDBEdit;
    Lbl_MfgDesc: TLabel;
    DBEdit_MfgDesc: TDBEdit;
    Btn_MfgSave: TButton;
    Btn_MfgCancel: TButton;
    TS_Calibers: TTabSheet;
    DBNav_Calibers: TDBNavigator;
    DBGrid_Calibers: TDBGrid;
    TS_Actions: TTabSheet;
    DBNav_Actions: TDBNavigator;
    DBGrid_Actions: TDBGrid;
    P_Bottom: TPanel;
    Lbl_RoleNotice: TLabel;
    Btn_Close: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Btn_MfgAddClick(Sender: TObject);
    procedure Btn_MfgEditClick(Sender: TObject);
    procedure Btn_MfgDelClick(Sender: TObject);
    procedure Btn_MfgSaveClick(Sender: TObject);
    procedure Btn_MfgCancelClick(Sender: TObject);
  private
    procedure SetupGridColumns;
    procedure DataSetDeleteError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
    procedure DataSetPostError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
  public
  end;

var
  DictForm: TDictForm;

implementation

{$R *.dfm}

uses DMUnit;

procedure TDictForm.FormCreate(Sender: TObject);
begin
  Caption := 'Справочники базы данных';
  TS_Types.Caption := 'Типы оружия';
  TS_Countries.Caption := 'Страны';
  TS_Manufacturers.Caption := 'Производители';
  TS_Calibers.Caption := 'Калибры';
  TS_Actions.Caption := 'Принципы автоматики';

  Btn_MfgAdd.Caption := 'Добавить';
  Btn_MfgEdit.Caption := 'Изменить';
  Btn_MfgDel.Caption := 'Удалить';
  Btn_MfgSave.Caption := 'Сохранить';
  Btn_MfgCancel.Caption := 'Отмена';
  Btn_Close.Caption := 'Закрыть';

  Lbl_MfgName.Caption := 'Название *:';
  Lbl_MfgCountry.Caption := 'Страна *:';
  Lbl_MfgYear.Caption := 'Год осн.:';
  Lbl_MfgSite.Caption := 'Сайт:';
  Lbl_MfgDesc.Caption := 'Описание:';

  DM.T_weapon_types.OnDeleteError := DataSetDeleteError;
  DM.T_countries.OnDeleteError := DataSetDeleteError;
  DM.T_calibers.OnDeleteError := DataSetDeleteError;
  DM.T_action_types.OnDeleteError := DataSetDeleteError;

  DM.T_weapon_types.OnPostError := DataSetPostError;
  DM.T_countries.OnPostError := DataSetPostError;
  DM.T_calibers.OnPostError := DataSetPostError;
  DM.T_action_types.OnPostError := DataSetPostError;
end;

procedure TDictForm.DataSetDeleteError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
begin
  Action := daAbort;
  MessageDlg('Невозможно удалить запись, так как на неё ссылаются записи в других таблицах.' +
    sLineBreak + E.Message, mtError, [mbOK], 0);
end;

procedure TDictForm.DataSetPostError(DataSet: TDataSet; E: EDatabaseError; var Action: TDataAction);
begin
  Action := daAbort;
  MessageDlg('Ошибка сохранения записи справочника (проверьте уникальность и обязательные поля).' +
    sLineBreak + E.Message, mtError, [mbOK], 0);
end;

procedure TDictForm.SetupGridColumns;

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
  DBGrid_Types.Columns.Clear;
  AddCol(DBGrid_Types, 'IDwt', 'Код', 55);
  AddCol(DBGrid_Types, 'wtName', 'Наименование типа', 260);
  AddCol(DBGrid_Types, 'wtDescription', 'Описание', 500);

  DBGrid_Countries.Columns.Clear;
  AddCol(DBGrid_Countries, 'IDcountry', 'Код', 55);
  AddCol(DBGrid_Countries, 'cName', 'Страна', 280);
  AddCol(DBGrid_Countries, 'cCode', 'Код ISO', 90);

  DBGrid_Mfg.Columns.Clear;
  AddCol(DBGrid_Mfg, 'mName', 'Производитель', 230);
  AddCol(DBGrid_Mfg, 'cName', 'Страна', 130);
  AddCol(DBGrid_Mfg, 'mFoundedYear', 'Год осн.', 75);
  AddCol(DBGrid_Mfg, 'mWebsite', 'Сайт', 175);
  AddCol(DBGrid_Mfg, 'mDescription', 'Описание', 230);

  DBGrid_Calibers.Columns.Clear;
  AddCol(DBGrid_Calibers, 'IDcaliber', 'Код', 55);
  AddCol(DBGrid_Calibers, 'calName', 'Обозначение', 180);
  AddCol(DBGrid_Calibers, 'calBulletDia', 'Диаметр, мм', 90);
  AddCol(DBGrid_Calibers, 'calCaseLen', 'Гильза, мм', 85);
  AddCol(DBGrid_Calibers, 'calMuzzleEnergy', 'Энергия, Дж', 95);
  AddCol(DBGrid_Calibers, 'calCategory', 'Класс', 200);

  DBGrid_Actions.Columns.Clear;
  AddCol(DBGrid_Actions, 'IDaction', 'Код', 55);
  AddCol(DBGrid_Actions, 'aName', 'Принцип автоматики', 280);
  AddCol(DBGrid_Actions, 'aDescription', 'Описание', 480);
end;

procedure TDictForm.FormShow(Sender: TObject);
var
  IsAdm: Boolean;
begin
  IsAdm := DM.IsAdmin;

  DBNav_Types.Visible := IsAdm;
  DBNav_Countries.Visible := IsAdm;
  DBNav_Calibers.Visible := IsAdm;
  DBNav_Actions.Visible := IsAdm;
  P_MfgControl.Visible := IsAdm;

  DBGrid_Types.ReadOnly := not IsAdm;
  DBGrid_Countries.ReadOnly := not IsAdm;
  DBGrid_Calibers.ReadOnly := not IsAdm;
  DBGrid_Actions.ReadOnly := not IsAdm;

  if IsAdm then
    Lbl_RoleNotice.Caption := 'Режим администратора: редактирование справочников разрешено.'
  else
    Lbl_RoleNotice.Caption := 'Режим только для чтения (изменение справочников доступно только администратору).';

  P_MfgEdit.Visible := False;
  P_MfgButtons.Visible := True;
  DBGrid_Mfg.Enabled := True;

  DM.RefreshManufacturers;
  SetupGridColumns;
end;

procedure TDictForm.Btn_MfgAddClick(Sender: TObject);
begin
  if not DM.IsAdmin then Exit;
  if DM.T_manufacturers.State = dsBrowse then
  begin
    DBGrid_Mfg.Enabled := False;
    P_MfgButtons.Visible := False;
    P_MfgEdit.Visible := True;
    DM.T_manufacturers.Append;
  end;
end;

procedure TDictForm.Btn_MfgEditClick(Sender: TObject);
begin
  if (not DM.IsAdmin) or DM.Q_Manufacturers.IsEmpty then Exit;
  if DM.T_manufacturers.State = dsBrowse then
  begin
    DM.T_manufacturers.Locate('IDmfg', DM.Q_Manufacturers.FieldByName('IDmfg').AsInteger, []);
    DBGrid_Mfg.Enabled := False;
    P_MfgButtons.Visible := False;
    P_MfgEdit.Visible := True;
    DM.T_manufacturers.Edit;
  end;
end;

procedure TDictForm.Btn_MfgDelClick(Sender: TObject);
var
  MfgID: Integer;
begin
  if (not DM.IsAdmin) or DM.Q_Manufacturers.IsEmpty then Exit;
  MfgID := DM.Q_Manufacturers.FieldByName('IDmfg').AsInteger;
  if MessageDlg('Удалить выбранного производителя?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      DM.ADOConnection1.Execute('DELETE FROM manufacturers WHERE IDmfg = ' + IntToStr(MfgID));
      DM.T_manufacturers.Requery;
      DM.RefreshManufacturers;
    except
      on E: Exception do
        MessageDlg('Невозможно удалить производителя (возможно, к нему привязаны образцы оружия).' +
          sLineBreak + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TDictForm.Btn_MfgSaveClick(Sender: TObject);
begin
  if DM.T_manufacturers.State in [dsInsert, dsEdit] then
  begin
    try
      DM.T_manufacturers.Post;
      P_MfgEdit.Visible := False;
      P_MfgButtons.Visible := True;
      DBGrid_Mfg.Enabled := True;
      DM.RefreshManufacturers;
    except
      on E: Exception do
        MessageDlg('Ошибка сохранения производителя: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

procedure TDictForm.Btn_MfgCancelClick(Sender: TObject);
begin
  if DM.T_manufacturers.State in [dsInsert, dsEdit] then
    DM.T_manufacturers.Cancel;
  P_MfgEdit.Visible := False;
  P_MfgButtons.Visible := True;
  DBGrid_Mfg.Enabled := True;
end;

end.

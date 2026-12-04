unit Unit4;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls, Data.DB, Vcl.Grids,
  Vcl.DBGrids, Vcl.DBCtrls, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Mask,
  Vcl.Samples.Spin;

type
  TForm4 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    DBGrid1: TDBGrid;
    DBGrid2: TDBGrid;
    Label1: TLabel;
    DBText1: TDBText;
    InsertEditDeletePanel: TPanel;
    PanelToInputValues: TPanel;
    InsertButton: TButton;
    EditButton: TButton;
    DeleteButton: TButton;
    DBLookupComboBox1: TDBLookupComboBox;
    DBEdit1: TDBEdit;
    DBEdit2: TDBEdit;
    DBEdit3: TDBEdit;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    PostButton: TButton;
    CancelButton: TButton;
    E_dFormat: TEdit;
    B_setFormat: TButton;
    GroupBox1: TGroupBox;
    Label6: TLabel;
    ComboCostCondition: TComboBox;
    Label7: TLabel;
    SpinCostValue: TSpinEdit;
    ChkCostFilter: TCheckBox;
    procedure InsertButtonClick(Sender: TObject);
    procedure EditButtonClick(Sender: TObject);
    procedure DeleteButtonClick(Sender: TObject);
    procedure PostButtonClick(Sender: TObject);
    procedure CancelButtonClick(Sender: TObject);
    procedure B_setFormatClick(Sender: TObject);
    procedure ChkCostFilterClick(Sender: TObject);
    procedure ComboCostConditionChange(Sender: TObject);
    procedure SpinCostValueChange(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form4: TForm4;

implementation

{$R *.dfm}

uses Unit2, Unit1, Unit3;

procedure TForm4.B_setFormatClick(Sender: TObject);
begin
  DataModule2.Q_v_goods_cataloggcCost.DisplayFormat := E_dFormat.Text;
end;

procedure TForm4.CancelButtonClick(Sender: TObject);
begin
if DataModule2.T_goods_catalog.State in [dsInsert, dsEdit] then
begin
// Выполним операцию отмены
DataModule2.T_goods_catalog.Cancel;
InsertEditDeletePanel.Visible := True;
PanelToInputValues.Visible := False;
DBGrid1.Enabled := True;
end;
end;

procedure TForm4.ChkCostFilterClick(Sender: TObject);
var
  baseSQL, filter_s: string;
begin
  // Защита от ошибки, если пользователь стёр все цифры в SpinCostValue
  if (ChkCostFilter.Checked) and (SpinCostValue.Text = '') then
    Exit;

  DataModule2.Q_v_goods_catalog.DisableControls;
  DataModule2.Q_v_goods_catalog.Active := False;
  baseSQL := 'SELECT * FROM view_goods_catalog';
  DataModule2.Q_v_goods_catalog.SQL.Text := baseSQL;
  filter_s := '';
  if ChkCostFilter.Checked then
  begin
    // Формирование условия выборки по цене
    filter_s := ' WHERE gcCost ' + ComboCostCondition.Text + ' ' +
                IntToStr(SpinCostValue.Value);
    DataModule2.Q_v_goods_catalog.SQL.Text := baseSQL + filter_s;
  end;
  DataModule2.Q_v_goods_catalog.Active := True;
  DataModule2.Q_v_goods_catalog.EnableControls;
end;

procedure TForm4.ComboCostConditionChange(Sender: TObject);
begin
  ChkCostFilterClick(nil);
end;

procedure TForm4.SpinCostValueChange(Sender: TObject);
begin
  ChkCostFilterClick(nil);
end;

procedure TForm4.DeleteButtonClick(Sender: TObject);
begin
if DataModule2.T_goods_catalog.State = dsBrowse then
if MessageDlg('Подтвердите удаление записи', mtConfirmation,
[mbYes, mbNo], 0) = mrYes then
DataModule2.T_goods_catalog.Delete;
end;

procedure TForm4.EditButtonClick(Sender: TObject);
begin
if DataModule2.T_goods_catalog.State = dsBrowse then
begin
DBGrid1.Enabled := False;
InsertEditDeletePanel.Visible := False;
PanelToInputValues.Visible := True;
// Переведем НД в режим редактирования записи, используя
// метод Edit
DataModule2.T_goods_catalog.Edit;
end;
end;

procedure TForm4.InsertButtonClick(Sender: TObject);
begin
if DataModule2.T_goods_catalog.State = dsBrowse then
begin
// Отключим возможность изменения курсора НД в компоненте DBGrid1
DBGrid1.Enabled := False;
// Сделаем невидимой панель с кнопками Вставить, Изменить,
// Удалить
InsertEditDeletePanel.Visible := False;
// Сделаем видимой панель для ввода значения в запись
PanelToInputValues.Visible := True;
// Переведем НД в режим добавления записи, используя
// метод Append
DataModule2.T_goods_catalog.Append;
end;
end;

procedure TForm4.PostButtonClick(Sender: TObject);
begin
if DataModule2.T_goods_catalog.State in [dsInsert, dsEdit] then
begin
// Выполним операцию сохранения
DataModule2.T_goods_catalog.Post;
// Сделаем видимой панель с кнопками Вставить, Изменить,
// Удалить
InsertEditDeletePanel.Visible := True;
// Сделаем невидимой панель для ввода значения в запись
PanelToInputValues.Visible := False;
// Включим возможность изменения курсора НД
// в компоненте DBGrid1
DBGrid1.Enabled := True;
end;
end;

end.

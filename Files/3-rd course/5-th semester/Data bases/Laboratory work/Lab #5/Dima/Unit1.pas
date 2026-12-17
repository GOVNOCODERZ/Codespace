unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Data.Win.ADODB, Vcl.ComCtrls,
  Vcl.Grids, Vcl.DBGrids, Vcl.Menus, Vcl.StdCtrls, Unit5, Vcl.ExtCtrls;

type
  TForm1 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    Операции: TTabSheet;
    DBGrid1: TDBGrid;
    DBGrid2: TDBGrid;
    MainMenu1: TMainMenu;
    N1: TMenuItem;
    N2: TMenuItem;
    N3: TMenuItem;
    N4: TMenuItem;
    DBGrid3: TDBGrid;
    Label1: TLabel;
    PopupMenu1: TPopupMenu;
    N5: TMenuItem;
    N6: TMenuItem;
    N7: TMenuItem;
    Panel2: TPanel;
    Label3: TLabel;
    E_Filter: TEdit;
    Panel1: TPanel;
    RadioGroup1: TRadioGroup;
    GroupBox1: TGroupBox;
    CheckBox1: TCheckBox;
    DateTimePicker1: TDateTimePicker;
    Label2: TLabel;
    DateTimePicker2: TDateTimePicker;
    N_Analytics: TMenuItem;
    N_Charts: TMenuItem;
    N_ReportGoods: TMenuItem;
    N_ReportLabels: TMenuItem;
    N_ReportOperations: TMenuItem;
    N_ReportStorage: TMenuItem;
    procedure N2Click(Sender: TObject);
    procedure N3Click(Sender: TObject);
    procedure N4Click(Sender: TObject);
    procedure RadioGroup1Click(Sender: TObject);
    procedure N5Click(Sender: TObject);
    procedure N6Click(Sender: TObject);
    procedure N7Click(Sender: TObject);
    procedure E_FilterChange(Sender: TObject);
    procedure CheckBox1Click(Sender: TObject);
    procedure DateTimePicker1Change(Sender: TObject);
    procedure DateTimePicker2Change(Sender: TObject);
    procedure N_ChartsClick(Sender: TObject);
    procedure N_ReportGoodsClick(Sender: TObject);
    procedure N_ReportLabelsClick(Sender: TObject);
    procedure N_ReportOperationsClick(Sender: TObject);
    procedure N_ReportStorageClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

uses Unit2, Unit3, Unit4, Unit6, Unit7;

procedure TForm1.CheckBox1Click(Sender: TObject);
begin
// Отключение фильтра
DataModule2.Q_v_goods_operations.Filtered := false;
// Формирование строки фильтрации
DataModule2.Q_v_goods_operations.Filter := 'oDateTime >= ' +
QuotedStr(FormatDateTime('YYYY-MM-DD', DateTimePicker1.Date)) +
' and oDateTime <= ' + QuotedStr(FormatDateTime('YYYY-MM-DD HH:MM:SS',
DateTimePicker2.DateTime));
// задание параметра активности фильтра как у состояния CheckBox1
DataModule2.Q_v_goods_operations.Filtered := CheckBox1.Checked;
end;

procedure TForm1.DateTimePicker1Change(Sender: TObject);
begin
CheckBox1Click(nil);
end;

procedure TForm1.DateTimePicker2Change(Sender: TObject);
begin
CheckBox1Click(nil);
end;

procedure TForm1.E_FilterChange(Sender: TObject);
var
baseSQL, filter_s: string;
begin
DataModule2.Q_v_storage.DisableControls;
DataModule2.Q_v_storage.Active := false;
baseSQL := 'SELECT * FROM view_storage ';
filter_s := '';
if length(E_Filter.Text) > 0 then
filter_s := 'WHERE tgName LIKE ' + QuotedStr('%' + E_Filter.Text +
'%') + ' OR gcName LIKE ' + QuotedStr('%' + E_Filter.Text + '%');
DataModule2.Q_v_storage.SQL.Text := baseSQL + filter_s;
DataModule2.Q_v_storage.Active := true;
DataModule2.Q_v_storage.EnableControls;

end;

procedure TForm1.N2Click(Sender: TObject);
begin
  Close;
end;

procedure TForm1.N3Click(Sender: TObject);
begin
  Form3.Show;
end;

procedure TForm1.N4Click(Sender: TObject);
begin
  Form4.Show;
end;

procedure TForm1.N5Click(Sender: TObject);
begin
  DataModule2.T_operations.AppendRecord([nil, Now(), 1]);
  Form5.ShowModal;
end;

procedure TForm1.N6Click(Sender: TObject);
begin
  // 0 - тип операции "Поставка"
  DataModule2.T_operations.AppendRecord([nil, Now(), 0]);
  Form5.ShowModal; // Открываем форму
end;

procedure TForm1.N7Click(Sender: TObject);
begin
  // Здесь мы не создаем новую запись, а просто открываем форму
  // для той операции, на которой сейчас стоит курсор в таблице.
  Form5.ShowModal;
end;

procedure TForm1.N_ChartsClick(Sender: TObject);
begin
  Form6.ShowModal;
end;

procedure TForm1.N_ReportGoodsClick(Sender: TObject);
begin
  Form7.ShowGoodsReport;
end;

procedure TForm1.N_ReportLabelsClick(Sender: TObject);
begin
  Form7.ShowLabelsReport;
end;

procedure TForm1.N_ReportOperationsClick(Sender: TObject);
begin
  Form7.ShowOperationsReport;
end;

procedure TForm1.N_ReportStorageClick(Sender: TObject);
begin
  Form7.ShowStorageReport;
end;

procedure TForm1.RadioGroup1Click(Sender: TObject);
begin
  // Отключаем связь с визуальным компонентом
  DataModule2.Q_v_goods_operations.DisableControls;
  // Деактивируем НД
  DataModule2.Q_v_goods_operations.Active := false;
  // Очищаем SQL код
  DataModule2.Q_v_goods_operations.SQL.Clear;
  // Добавляем базовую часть SQL запроса
  DataModule2.Q_v_goods_operations.SQL.Add('SELECT * FROM view_goods_operations ');

  // В зависимости от выбранного элемента добавляем условие
  if RadioGroup1.ItemIndex = 1 then
    DataModule2.Q_v_goods_operations.SQL.Add('WHERE oIsSale = 1 ');
  if RadioGroup1.ItemIndex = 2 then
    DataModule2.Q_v_goods_operations.SQL.Add('WHERE oIsSale = 0 ');

  // Активируем НД
  DataModule2.Q_v_goods_operations.Active := true;
  // Включаем связь с визуальным компонентом
  DataModule2.Q_v_goods_operations.EnableControls;
end;

end.

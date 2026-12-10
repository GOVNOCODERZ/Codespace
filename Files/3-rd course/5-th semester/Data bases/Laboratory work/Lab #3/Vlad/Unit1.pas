unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.Grids, Vcl.DBGrids,
  Vcl.ComCtrls, Vcl.Menus, Vcl.StdCtrls, Vcl.ExtCtrls, System.DateUtils;

type
  TForm1 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    DBGrid1: TDBGrid;
    DBGrid2: TDBGrid;
    MainMenu1: TMainMenu;
    N1: TMenuItem;
    N2: TMenuItem;
    N3: TMenuItem;
    N4: TMenuItem;
    DBGrid3: TDBGrid;
    Label1: TLabel;
    Panel1: TPanel;
    RadioGroup1: TRadioGroup;
    PopupMenu1: TPopupMenu;
    PM_add_sale: TMenuItem;
    PM_add_supply: TMenuItem;
    PM_Edit_Operation: TMenuItem;
    procedure N4Click(Sender: TObject);
    procedure N2Click(Sender: TObject);
    procedure N3Click(Sender: TObject);
    procedure RadioGroup1Click(Sender: TObject);
    procedure PM_add_saleClick(Sender: TObject);
    procedure PM_add_supplyClick(Sender: TObject);
    procedure PM_Edit_OperationClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

uses Unit2, Unit3, Unit4, Unit5;

procedure DisplayForm5();
begin
  // Назначение даты (Trunc "отрезает" дробную часть со временем)
  Form5.DatePicker1.Date := Trunc(DataModule2.T_operationsoDateTime.Value);
  // Назначение времени
  Form5.TimePicker1.Time := TimeOf(DataModule2.T_operationsoDateTime.Value);
  // Вызов модальной формы (блокирует Form1 до закрытия Form5)
  Form5.ShowModal;
end;

procedure TForm1.N2Click(Sender: TObject);
begin
Form3.Show;
end;

procedure TForm1.N3Click(Sender: TObject);
begin
Form4.Show;
end;

procedure TForm1.N4Click(Sender: TObject);
begin
Close;
end;

procedure TForm1.PM_add_saleClick(Sender: TObject);
begin
  // nil — автоинкрементный IDoperation, Now() — текущие дата/время, 1 — продажа
  DataModule2.T_operations.AppendRecord([nil, Now(), 1]);
  DisplayForm5();
end;

procedure TForm1.PM_add_supplyClick(Sender: TObject);
begin
  // 0 — поставка
  DataModule2.T_operations.AppendRecord([nil, Now(), 0]);
  DisplayForm5();
end;

procedure TForm1.PM_Edit_OperationClick(Sender: TObject);
begin
  DisplayForm5();
end;

procedure TForm1.RadioGroup1Click(Sender: TObject);
begin
  // Отключаем перерисовку визуальных компонентов (из 2-й лабы: убирает мерцание)
  DataModule2.Q_v_goods_operations.DisableControls;
  // Деактивируем НД Q_v_goods_operations
  DataModule2.Q_v_goods_operations.Active := False;
  // Очищаем SQL-код
  DataModule2.Q_v_goods_operations.SQL.Clear;
  // Базовая часть запроса
  DataModule2.Q_v_goods_operations.SQL.Add('SELECT * FROM view_goods_operations ');
  // Добавляем условие фильтрации в зависимости от выбранной радиокнопки
  if RadioGroup1.ItemIndex = 1 then
    DataModule2.Q_v_goods_operations.SQL.Add('WHERE oIsSale = 1 ');
  if RadioGroup1.ItemIndex = 2 then
    DataModule2.Q_v_goods_operations.SQL.Add('WHERE oIsSale = 0 ');
  // Активируем НД и возвращаем связь с визуальными компонентами
  DataModule2.Q_v_goods_operations.Active := True;
  DataModule2.Q_v_goods_operations.EnableControls;
end;

end.

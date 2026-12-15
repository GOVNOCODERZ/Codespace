unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.Grids, Vcl.DBGrids,
  Vcl.ComCtrls, Vcl.Menus, Vcl.StdCtrls, Vcl.ExtCtrls, System.DateUtils,
  Vcl.Samples.Spin;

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
    Panel2: TPanel;
    Label2: TLabel;
    E_Filter: TEdit;
    GroupBox1: TGroupBox;
    CheckBox1: TCheckBox;
    DateTimePicker1: TDateTimePicker;
    Label3: TLabel;
    DateTimePicker2: TDateTimePicker;
    N5: TMenuItem;
    N6: TMenuItem;
    N7: TMenuItem;
    N8: TMenuItem;
    N9: TMenuItem;
    N10: TMenuItem;
    Label4: TLabel;
    SpinEdit1: TSpinEdit;
    GroupBox2: TGroupBox;
    GroupBox3: TGroupBox;
    B_NA_ColorSel: TButton;
    B_NA_FontSel: TButton;
    p_NA_record: TPanel;
    B_A_ColorSel: TButton;
    B_A_FontSel: TButton;
    p_A_record: TPanel;
    ColorDialog1: TColorDialog;
    FontDialog1: TFontDialog;
    procedure N4Click(Sender: TObject);
    procedure N2Click(Sender: TObject);
    procedure N3Click(Sender: TObject);
    procedure RadioGroup1Click(Sender: TObject);
    procedure PM_add_saleClick(Sender: TObject);
    procedure PM_add_supplyClick(Sender: TObject);
    procedure PM_Edit_OperationClick(Sender: TObject);
    procedure E_FilterChange(Sender: TObject);
    procedure CheckBox1Click(Sender: TObject);
    procedure DateTimePicker1Change(Sender: TObject);
    procedure DateTimePicker2Change(Sender: TObject);
    procedure N6Click(Sender: TObject);
    procedure N7Click(Sender: TObject);
    procedure N8Click(Sender: TObject);
    procedure N9Click(Sender: TObject);
    procedure N10Click(Sender: TObject);
    procedure DBGrid1TitleClick(Column: TColumn);
    procedure DBGrid2TitleClick(Column: TColumn);
    procedure SpinEdit1Change(Sender: TObject);
    procedure B_NA_ColorSelClick(Sender: TObject);
    procedure B_NA_FontSelClick(Sender: TObject);
    procedure B_A_ColorSelClick(Sender: TObject);
    procedure B_A_FontSelClick(Sender: TObject);
    procedure DBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;
  CSort_st: Integer = -1; // индекс отсортированного столбца в DBGrid1 (-1 = нет сортировки)
  OrderBy_field: string;  // строка поля и направления для ORDER BY
  CSort_op: Integer = -1; // индекс отсортированного столбца в DBGrid2 (-1 = нет сортировки)

implementation

{$R *.dfm}

uses Unit2, Unit3, Unit4, Unit5, Unit6;

procedure DisplayForm5();
begin
  // Назначение даты (Trunc "отрезает" дробную часть со временем)
  Form5.DatePicker1.Date := Trunc(DataModule2.T_operationsoDateTime.Value);
  // Назначение времени
  Form5.TimePicker1.Time := TimeOf(DataModule2.T_operationsoDateTime.Value);
  // Вызов модальной формы (блокирует Form1 до закрытия Form5)
  Form5.ShowModal;
end;

procedure TForm1.B_NA_ColorSelClick(Sender: TObject);
begin
  ColorDialog1.Color := p_NA_record.Color;
  if ColorDialog1.Execute then
    p_NA_record.Color := ColorDialog1.Color;
  DBGrid1.Invalidate;
end;

procedure TForm1.B_NA_FontSelClick(Sender: TObject);
begin
  FontDialog1.Font := p_NA_record.Font;
  if FontDialog1.Execute then
    p_NA_record.Font := FontDialog1.Font;
  DBGrid1.Invalidate;
end;

procedure TForm1.B_A_ColorSelClick(Sender: TObject);
begin
  ColorDialog1.Color := p_A_record.Color;
  if ColorDialog1.Execute then
    p_A_record.Color := ColorDialog1.Color;
  DBGrid1.Invalidate;
end;

procedure TForm1.B_A_FontSelClick(Sender: TObject);
begin
  FontDialog1.Font := p_A_record.Font;
  if FontDialog1.Execute then
    p_A_record.Font := FontDialog1.Font;
  DBGrid1.Invalidate;
end;

procedure TForm1.CheckBox1Click(Sender: TObject);
begin
  // Отключаем старый фильтр
  DataModule2.Q_v_goods_operations.Filtered := False;
  // Формируем строку фильтрации (конечная дата включительно до 23:59:59)
  DataModule2.Q_v_goods_operations.Filter := 'oDateTime >= ' +
    QuotedStr(FormatDateTime('YYYY-MM-DD', DateTimePicker1.Date)) +
    ' and oDateTime <= ' +
    QuotedStr(FormatDateTime('YYYY-MM-DD 23:59:59', DateTimePicker2.Date));
  // Включаем/выключаем фильтр в зависимости от галочки CheckBox1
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

procedure TForm1.DBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  with DBGrid1.Canvas do
  begin
    // Защита от пустого набора данных и пустого текста в SpinEdit1
    if (not DataModule2.Q_v_storage.IsEmpty) and (SpinEdit1.Text <> '') and
       (DataModule2.Q_v_storagesCount.Value <= SpinEdit1.Value) then
    begin
      // Стиль обычной подсвеченной записи берём с панели p_NA_record
      Font := p_NA_record.Font;
      Brush.Color := p_NA_record.Color;

      // Если строка сейчас выделена курсором — берём стиль с p_A_record
      if (gdSelected in State) then
      begin
        Font := p_A_record.Font;
        Brush.Color := p_A_record.Color;
      end;
    end;
  end;
  // Выполняем стандартную отрисовку ячейки с заданными выше цветами/шрифтом
  DBGrid1.DefaultDrawColumnCell(Rect, DataCol, Column, State);
end;

procedure TForm1.DBGrid1TitleClick(Column: TColumn);
var
  sorttype: string;
begin
  // Сбрасываем оформление заголовка предыдущего столбца
  if CSort_st >= 0 then
  begin
    DBGrid1.Columns[CSort_st].Title.Font.Color := clBlack;
    DBGrid1.Columns[CSort_st].Title.Font.Style :=
      DBGrid1.Columns[CSort_st].Title.Font.Style - [fsBold];
  end;

  sorttype := '';
  CSort_st := Column.Index;

  // Проверяем, не была ли уже сортировка по убыванию для этого поля
  if OrderBy_field <> Column.FieldName + ' DESC' then
  begin
    // Если уже была по возрастанию — переключаем на убывание (пробел перед DESC обязателен!)
    if OrderBy_field = Column.FieldName then
      sorttype := ' DESC';

    Column.Title.Font.Style := Column.Title.Font.Style + [fsBold];
    if sorttype = '' then
      Column.Title.Font.Color := clGreen  // По возрастанию
    else
      Column.Title.Font.Color := clBlue;  // По убыванию

    OrderBy_field := Column.FieldName + sorttype;
  end
  else
    // 3-й клик — отключаем сортировку
    OrderBy_field := '';

  // Перезапускаем запрос через обработчик фильтра
  E_FilterChange(Self);
end;

procedure TForm1.DBGrid2TitleClick(Column: TColumn);
var
  sorttype: string;
begin
  // Сбрасываем оформление предыдущего столбца
  if CSort_op >= 0 then
  begin
    DBGrid2.Columns[CSort_op].Title.Font.Color := clBlack;
    DBGrid2.Columns[CSort_op].Title.Font.Style :=
      DBGrid2.Columns[CSort_op].Title.Font.Style - [fsBold];
  end;

  sorttype := '';
  CSort_op := Column.Index;

  if DataModule2.Q_v_goods_operations.Sort <> Column.FieldName + ' DESC' then
  begin
    if DataModule2.Q_v_goods_operations.Sort = Column.FieldName then
      sorttype := ' DESC';

    Column.Title.Font.Style := Column.Title.Font.Style + [fsBold];
    if sorttype = '' then
      Column.Title.Font.Color := clGreen // По возрастанию
    else
      Column.Title.Font.Color := clBlue; // По убыванию

    DataModule2.Q_v_goods_operations.Sort := Column.FieldName + sorttype;
  end
  else
    DataModule2.Q_v_goods_operations.Sort := '';
end;

procedure TForm1.E_FilterChange(Sender: TObject);
var
  baseSQL, filter_s, orderBy_s: string;
begin
  DataModule2.Q_v_storage.DisableControls;
  DataModule2.Q_v_storage.Active := False;

  baseSQL := 'SELECT * FROM view_storage ';
  filter_s := '';
  orderBy_s := '';

  if Length(E_Filter.Text) > 0 then
    filter_s := 'WHERE tgName LIKE ' + QuotedStr('%' + E_Filter.Text + '%') +
                ' OR gcName LIKE ' + QuotedStr('%' + E_Filter.Text + '%');

  // Добавляем ORDER BY, если задано поле сортировки
  if Length(OrderBy_field) > 0 then
    orderBy_s := ' ORDER BY ' + OrderBy_field;

  DataModule2.Q_v_storage.SQL.Text := baseSQL + filter_s + orderBy_s;
  DataModule2.Q_v_storage.Active := True;
  DataModule2.Q_v_storage.EnableControls;
end;

procedure TForm1.N10Click(Sender: TObject);
begin
DataModule2.frxReport4.ShowReport();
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

procedure TForm1.N6Click(Sender: TObject);
begin
Form6.ShowModal;
end;

procedure TForm1.N7Click(Sender: TObject);
begin
DataModule2.frxReport1.ShowReport();
end;

procedure TForm1.N8Click(Sender: TObject);
begin
DataModule2.frxReport2.ShowReport();
end;

procedure TForm1.N9Click(Sender: TObject);
begin
DataModule2.frxReport3.ShowReport();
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

procedure TForm1.SpinEdit1Change(Sender: TObject);
begin
  DBGrid1.Invalidate;
end;

end.

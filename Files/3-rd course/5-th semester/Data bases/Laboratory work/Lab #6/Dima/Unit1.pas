unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Data.Win.ADODB, Vcl.ComCtrls,
  Vcl.Grids, Vcl.DBGrids, Vcl.Menus, Vcl.StdCtrls, Unit5, Vcl.ExtCtrls, Vcl.Samples.Spin;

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
    Label4: TLabel;
    SpinEdit1: TSpinEdit;
    GroupBox2: TGroupBox;
    B_NA_ColorSel: TButton;
    B_NA_FontSel: TButton;
    p_NA_record: TPanel;
    GroupBox3: TGroupBox;
    B_A_ColorSel: TButton;
    B_A_FontSel: TButton;
    p_A_record: TPanel;
    ColorDialog1: TColorDialog;
    FontDialog1: TFontDialog;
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
    procedure DBGrid1TitleClick(Column: TColumn);
    procedure DBGrid2TitleClick(Column: TColumn);
    procedure SpinEdit1Change(Sender: TObject);
    procedure DBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure B_NA_ColorSelClick(Sender: TObject);
    procedure B_NA_FontSelClick(Sender: TObject);
    procedure B_A_ColorSelClick(Sender: TObject);
    procedure B_A_FontSelClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;
  CSort_st: Integer = -1;
  OrderBy_field: string;
  CSort_op: Integer = -1;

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
  baseSQL, filter_s, orderBy_s: string;
begin
  DataModule2.Q_v_storage.DisableControls;
  DataModule2.Q_v_storage.Active := false;
  baseSQL := 'SELECT * FROM view_storage ';
  filter_s := '';
  orderBy_s := '';
  if length(E_Filter.Text) > 0 then
    filter_s := 'WHERE tgName LIKE ' + QuotedStr('%' + E_Filter.Text +
      '%') + ' OR gcName LIKE ' + QuotedStr('%' + E_Filter.Text + '%');
  if length(OrderBy_field) > 0 then
    orderBy_s := ' ORDER BY ' + OrderBy_field;
  DataModule2.Q_v_storage.SQL.Text := baseSQL + filter_s + orderBy_s;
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

procedure TForm1.DBGrid1TitleClick(Column: TColumn);
var
  sorttype: string;
begin
  if CSort_st >= 0 then
  begin
    DBGrid1.Columns[CSort_st].Title.Font.Color := clBlack;
    DBGrid1.Columns[CSort_st].Title.Font.Style :=
      DBGrid1.Columns[CSort_st].Title.Font.Style - [fsBold];
  end;

  sorttype := '';
  CSort_st := Column.Index;

  if OrderBy_field <> Column.FieldName + ' DESC' then
  begin
    if OrderBy_field = Column.FieldName then
      sorttype := ' DESC';
    Column.Title.Font.Style := Column.Title.Font.Style + [fsBold];
    if sorttype = '' then
      Column.Title.Font.Color := clGreen
    else
      Column.Title.Font.Color := clBlue;
    OrderBy_field := Column.FieldName + sorttype;
  end
  else
    OrderBy_field := '';

  E_FilterChange(self);
end;

procedure TForm1.DBGrid2TitleClick(Column: TColumn);
var
  sorttype: string;
begin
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
      Column.Title.Font.Color := clGreen
    else
      Column.Title.Font.Color := clBlue;
    DataModule2.Q_v_goods_operations.Sort := Column.FieldName + sorttype;
  end
  else
    DataModule2.Q_v_goods_operations.Sort := '';
end;

procedure TForm1.SpinEdit1Change(Sender: TObject);
begin
  DBGrid1.Invalidate;
end;

procedure TForm1.DBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
  DataCol: Integer; Column: TColumn; State: TGridDrawState);
begin
  with DBGrid1.Canvas do
  begin
    if (DataModule2.Q_v_storage.FieldByName('sCount').AsInteger <= SpinEdit1.Value) then
    begin
      Font := p_NA_record.Font;
      Brush.Color := p_NA_record.Color;
      if (gdSelected in State) then
      begin
        Font := p_A_record.Font;
        Brush.Color := p_A_record.Color;
      end;
    end;
  end;
  DBGrid1.DefaultDrawColumnCell(Rect, DataCol, Column, State);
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

end.

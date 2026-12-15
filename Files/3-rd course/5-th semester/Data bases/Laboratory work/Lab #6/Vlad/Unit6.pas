unit Unit6;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, VCLTee.TeEngine, VCLTee.Series,
  Vcl.ExtCtrls, VCLTee.TeeProcs, VCLTee.Chart, VCLTee.DBChart, Vcl.ComCtrls,
  Vcl.StdCtrls, Vcl.DBCtrls;

type
  TForm6 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    TabSheet3: TTabSheet;
    DBChart1: TDBChart;
    Series1: TBarSeries;
    DBChart2: TDBChart;
    Series2: TLineSeries;
    DBChart3: TDBChart;
    Panel1: TPanel;
    Label1: TLabel;
    DBLookupComboBox1: TDBLookupComboBox;
    Button1: TButton;
    Series3: THorizBarSeries;
    procedure DBLookupComboBox1CloseUp(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form6: TForm6;

implementation

{$R *.dfm}

uses Unit2;

procedure TForm6.Button1Click(Sender: TObject);
begin
  // Сбрасываем выбор на пустое значение
  DBLookupComboBox1.KeyValue := Null;
  // Обновляем график
  DBLookupComboBox1CloseUp(nil);
end;


procedure TForm6.DBLookupComboBox1CloseUp(Sender: TObject);
var
  baseSQL, filter_s: string;
begin
  baseSQL := 'SELECT * FROM view_storage ';
  filter_s := '';

  if not VarIsNull(DBLookupComboBox1.KeyValue) then
    filter_s := 'WHERE IDtg = ' + IntToStr(DBLookupComboBox1.KeyValue);
    // Если в твоём view_storage нет столбца IDtg, замени строку выше на:
    // filter_s := 'WHERE tgName = ' + QuotedStr(DBLookupComboBox1.Text);

  DataModule2.Q_storage_count.Active := False;
  DataModule2.Q_storage_count.SQL.Text := baseSQL + filter_s;
  DataModule2.Q_storage_count.Active := True;
  DBChart3.RefreshData;
end;


end.

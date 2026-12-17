unit Unit6;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls, VclTee.TeeGDIPlus,
  VCLTee.TeEngine, VCLTee.Series, Vcl.ExtCtrls, VCLTee.TeeProcs, VCLTee.Chart,
  VCLTee.DBChart, Vcl.StdCtrls, Vcl.DBCtrls, Data.DB;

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
    Panel1: TPanel;
    Label1: TLabel;
    DBLookupComboBox1: TDBLookupComboBox;
    Button1: TButton;
    DBChart3: TDBChart;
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
  // назначаем пустое значение в качестве выбора
  DBLookupComboBox1.KeyValue := null;
  // имитируем выполнение события OnCloseUp в компоненте DBLookupComboBox1
  DBLookupComboBox1CloseUp(nil);
end;

procedure TForm6.DBLookupComboBox1CloseUp(Sender: TObject);
var
  baseSQL, filter_s: string;
begin
  baseSQL := 'SELECT * FROM view_storage ';
  filter_s := '';

  if DBLookupComboBox1.KeyValue <> null then
    filter_s := 'WHERE IDtg = ' + IntToStr(DBLookupComboBox1.KeyValue);

  DataModule2.Q_storage_count.SQL.Text := baseSQL + filter_s;
  DataModule2.Q_storage_count.Active := True;
  DBChart3.RefreshData;
end;

end.

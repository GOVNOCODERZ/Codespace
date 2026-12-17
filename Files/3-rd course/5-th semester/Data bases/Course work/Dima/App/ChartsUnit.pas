unit ChartsUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls,
  Vcl.StdCtrls, Vcl.ExtCtrls, VclTee.TeeGDIPlus, VCLTee.TeEngine,
  VCLTee.Series, VCLTee.TeeProcs, VCLTee.Chart, VCLTee.DBChart, Data.DB;

type
  TChartsForm = class(TForm)
    PageControl1: TPageControl;
    TS_ByType: TTabSheet;
    DBChart1: TDBChart;
    Series1: TBarSeries;
    TS_ByCountry: TTabSheet;
    P_CountryFilter: TPanel;
    Lbl_TypeFilter: TLabel;
    CB_ChartTypeFilter: TComboBox;
    Btn_ResetChartFilter: TButton;
    DBChart2: TDBChart;
    Series2: THorizBarSeries;
    TS_ByDecade: TTabSheet;
    DBChart3: TDBChart;
    Series3: TLineSeries;
    TS_AvgRange: TTabSheet;
    DBChart4: TDBChart;
    Series4: TBarSeries;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure CB_ChartTypeFilterChange(Sender: TObject);
    procedure Btn_ResetChartFilterClick(Sender: TObject);
  private
    procedure FillTypeFilter;
  public
  end;

var
  ChartsForm: TChartsForm;

implementation

{$R *.dfm}

uses DMUnit;

procedure TChartsForm.FormCreate(Sender: TObject);
begin
  Caption := 'Аналитические графики и статистика';
  TS_ByType.Caption := 'По типам оружия';
  TS_ByCountry.Caption := 'По странам';
  TS_ByDecade.Caption := 'По десятилетиям';
  TS_AvgRange.Caption := 'Средняя дальность';

  Lbl_TypeFilter.Caption := 'Тип оружия:';
  Btn_ResetChartFilter.Caption := 'Сбросить фильтр';

  DBChart1.Title.Text.Text := 'Количество образцов по типам оружия';
  DBChart1.LeftAxis.Title.Caption := 'Количество образцов, шт.';
  DBChart1.BottomAxis.Title.Caption := 'Тип оружия';

  DBChart2.Title.Text.Text := 'Распределение образцов по странам-производителям';
  DBChart2.BottomAxis.Title.Caption := 'Количество образцов, шт.';
  DBChart2.LeftAxis.Title.Caption := 'Страна';

  DBChart3.Title.Text.Text := 'Динамика разработки образцов по десятилетиям';
  DBChart3.LeftAxis.Title.Caption := 'Количество образцов, шт.';
  DBChart3.BottomAxis.Title.Caption := 'Десятилетие';

  DBChart4.Title.Text.Text := 'Средняя прицельная дальность по типам оружия';
  DBChart4.LeftAxis.Title.Caption := 'Средняя дальность, м';
  DBChart4.BottomAxis.Title.Caption := 'Тип оружия';
end;

procedure TChartsForm.FillTypeFilter;
begin
  CB_ChartTypeFilter.Items.BeginUpdate;
  try
    CB_ChartTypeFilter.Items.Clear;
    CB_ChartTypeFilter.Items.AddObject('Все типы оружия', TObject(0));
    DM.T_weapon_types.First;
    while not DM.T_weapon_types.Eof do
    begin
      CB_ChartTypeFilter.Items.AddObject(
        DM.T_weapon_types.FieldByName('wtName').AsString,
        TObject(NativeInt(DM.T_weapon_types.FieldByName('IDwt').AsInteger)));
      DM.T_weapon_types.Next;
    end;
    CB_ChartTypeFilter.ItemIndex := 0;
  finally
    CB_ChartTypeFilter.Items.EndUpdate;
  end;
end;

procedure TChartsForm.FormShow(Sender: TObject);
begin
  FillTypeFilter;
  DM.RefreshCharts(0);
  DBChart1.RefreshData;
  DBChart2.RefreshData;
  DBChart3.RefreshData;
  DBChart4.RefreshData;
end;

procedure TChartsForm.CB_ChartTypeFilterChange(Sender: TObject);
var
  TypeID: Integer;
begin
  if CB_ChartTypeFilter.ItemIndex >= 0 then
    TypeID := Integer(NativeInt(CB_ChartTypeFilter.Items.Objects[CB_ChartTypeFilter.ItemIndex]))
  else
    TypeID := 0;
  DM.RefreshCharts(TypeID);
  DBChart2.RefreshData;
end;

procedure TChartsForm.Btn_ResetChartFilterClick(Sender: TObject);
begin
  if CB_ChartTypeFilter.Items.Count > 0 then
    CB_ChartTypeFilter.ItemIndex := 0;
  CB_ChartTypeFilterChange(nil);
end;

end.

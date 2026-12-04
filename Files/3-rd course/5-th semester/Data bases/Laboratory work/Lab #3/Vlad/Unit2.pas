unit Unit2;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, System.Variants;

type
  TDataModule2 = class(TDataModule)
    ADOConnection1: TADOConnection;
    T_goods_catalog: TADOTable;
    T_type_goods: TADOTable;
    T_suppliers_catalog: TADOTable;
    T_operations: TADOTable;
    T_op_goods_list: TADOTable;
    T_storage: TADOTable;
    Q_v_goods_catalog: TADOQuery;
    Q_v_goods_operations: TADOQuery;
    Q_v_storage: TADOQuery;
    DS_T_goods_catalog: TDataSource;
    DS_T_type_goods: TDataSource;
    DS_T_suppliers_catalog: TDataSource;
    DS_T_operations: TDataSource;
    DS_T_op_goods_list: TDataSource;
    DS_T_storage: TDataSource;
    DS_Q_v_storage: TDataSource;
    DS_Q_v_goods_operations: TDataSource;
    DS_Q_v_goods_catalog: TDataSource;
    Q_v_goods_catalogIDgc: TAutoIncField;
    Q_v_goods_cataloggcName: TWideStringField;
    Q_v_goods_catalogtgName: TWideStringField;
    Q_v_goods_cataloggcDescription: TWideStringField;
    Q_v_goods_cataloggcPhoto: TBlobField;
    Q_v_goods_cataloggcCost: TBCDField;
    DS_Q_v_operation_goods_list: TDataSource;
    DS_Q_v_operations_fullcost: TDataSource;
    DS_Q_v_selector_goods: TDataSource;
    Q_v_operation_goods_list: TADOQuery;
    Q_v_operations_fullcost: TADOQuery;
    Q_v_selector_goods: TADOQuery;
    Q_v_goods_operationsIDoperation: TAutoIncField;
    Q_v_goods_operationsoDateTime: TDateTimeField;
    Q_v_goods_operationsoIsSale: TSmallintField;
    Q_v_goods_operationsopType: TWideStringField;
    Q_v_goods_operationsscName: TWideStringField;
    Q_v_goods_operationsoFullCost: TFMTBCDField;
    Q_v_operation_goods_listIDgc: TIntegerField;
    Q_v_operation_goods_listocCount: TIntegerField;
    Q_v_operation_goods_listIDoperation: TIntegerField;
    Q_v_operation_goods_listgcName: TWideStringField;
    Q_v_operation_goods_listgcCost: TBCDField;
    Q_v_operation_goods_listtgName: TWideStringField;
    Q_v_operation_goods_listogcFCost: TFMTBCDField;
    T_operationsIDoperation: TAutoIncField;
    T_operationsoDateTime: TDateTimeField;
    T_operationsoIsSale: TSmallintField;
    T_operationsIDsc: TIntegerField;
    T_op_goods_listIDoperation: TIntegerField;
    T_op_goods_listIDgc: TIntegerField;
    T_op_goods_listocCount: TIntegerField;
    procedure Q_v_goods_catalogAfterScroll(DataSet: TDataSet);
    procedure T_goods_catalogAfterDelete(DataSet: TDataSet);
    procedure T_goods_catalogAfterPost(DataSet: TDataSet);
    procedure Q_v_goods_operationsAfterScroll(DataSet: TDataSet);
    procedure Q_v_operation_goods_listAfterScroll(DataSet: TDataSet);
    procedure T_operationsAfterPost(DataSet: TDataSet);
    procedure T_operationsAfterDelete(DataSet: TDataSet);
    procedure T_op_goods_listAfterDelete(DataSet: TDataSet);
    procedure T_op_goods_listAfterPost(DataSet: TDataSet);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DataModule2: TDataModule2;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

uses Unit3, Unit5;

{$R *.dfm}

procedure TDataModule2.Q_v_goods_catalogAfterScroll(DataSet:
TDataSet);
begin
// проверка количества отображаемых записей
if Q_v_goods_catalog.RecordCount > 0 then
// выполнение синхронизации методом Locate
T_goods_catalog.Locate('IDgc', Q_v_goods_catalogIDgc.Value, [])
end;

procedure TDataModule2.T_goods_catalogAfterDelete(DataSet: TDataSet);
begin
// обновление данных в НД Q_v_goods_catalog
Q_v_goods_catalog.Requery();
// обновление данных в НД Q_v_storage
Q_v_storage.Requery();
end;
procedure TDataModule2.T_goods_catalogAfterPost(DataSet: TDataSet);
var pos:TBookmark;
begin
// создание для текущей записи объекта-закладки
pos := Q_v_goods_catalog.GetBookmark;
Q_v_goods_catalog.Close();
Q_v_goods_catalog.Open();
// перемещение курсора БД на запись, определяемую закладкой
Q_v_goods_catalog.GotoBookmark(pos);
Q_v_storage.Requery();
end;

procedure TDataModule2.T_operationsAfterPost(DataSet: TDataSet);
var
  IDoperation: Integer;
begin
  IDoperation := T_operationsIDoperation.Value;
  Q_v_goods_operations.DisableControls();
  Q_v_goods_operations.Requery();
  Q_v_goods_operations.Locate('IDoperation', IDoperation, []);
  Q_v_goods_operations.EnableControls();
end;

procedure TDataModule2.T_op_goods_listAfterDelete(DataSet: TDataSet);
begin
  Q_v_operation_goods_list.DisableControls();
  Q_v_operation_goods_list.Requery();
  Q_v_operation_goods_list.EnableControls();
  Q_v_operations_fullcost.Requery();
end;

procedure TDataModule2.T_op_goods_listAfterPost(DataSet: TDataSet);
var
  IDgcVal: Integer;
begin
  IDgcVal := T_op_goods_listIDgc.Value;
  Q_v_operation_goods_list.DisableControls();
  Q_v_operation_goods_list.Requery();
  Q_v_operation_goods_list.Locate('IDgc', IDgcVal, []);
  Q_v_operation_goods_list.EnableControls();
  Q_v_operations_fullcost.Requery();
end;

procedure TDataModule2.T_operationsAfterDelete(DataSet: TDataSet);
begin
  Q_v_goods_operations.DisableControls();
  Q_v_goods_operations.Requery();
  Q_v_goods_operations.EnableControls();
end;

procedure TDataModule2.Q_v_goods_operationsAfterScroll(DataSet: TDataSet);
begin
  if Q_v_goods_operations.RecordCount > 0 then
    T_operations.Locate('IDoperation', Q_v_goods_operationsIDoperation.Value, []);
end;

procedure TDataModule2.Q_v_operation_goods_listAfterScroll(DataSet: TDataSet);
begin
  // Проверяем, создана ли уже форма Form5 (защита от срабатывания при старте программы)
  if Assigned(Form5) then
    if Q_v_operation_goods_list.RecordCount > 0 then
    begin
      // Передаем ID текущего товара в параметр :IDgcSelected
      Q_v_selector_goods.Parameters[1].Value := Q_v_operation_goods_listIDgc.Value;
      // Обновляем список товаров для DBL_goods_selector
      Q_v_selector_goods.Requery();
      // Синхронизируем таблицу T_op_goods_list по составному ключу
      T_op_goods_list.Locate('IDoperation;IDgc',
        VarArrayOf([Q_v_operation_goods_listIDoperation.Value,
                    Q_v_operation_goods_listIDgc.Value]), []);
    end;
end;

end.

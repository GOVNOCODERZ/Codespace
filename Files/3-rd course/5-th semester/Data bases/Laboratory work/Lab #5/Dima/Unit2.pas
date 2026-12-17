unit Unit2;

interface

uses
  Dialogs, System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, System.Variants;

type
  TDataModule2 = class(TDataModule)
    T_goods_catalog: TADOTable;
    T_type_goods: TADOTable;
    T_suppliers_catalog: TADOTable;
    T_operations: TADOTable;
    T_op_goods_list: TADOTable;
    T_storage: TADOTable;
    DS_T_goods_catalog: TDataSource;
    DS_T_type_goods: TDataSource;
    DS_T_suppliers_catalog: TDataSource;
    DS_T_operations: TDataSource;
    DS_T_op_goods_list: TDataSource;
    DS_T_storage: TDataSource;
    Q_v_goods_catalog: TADOQuery;
    Q_v_goods_operations: TADOQuery;
    Q_v_storage: TADOQuery;
    DS_Q_v_goods_catalog: TDataSource;
    DS_Q_v_goods_operations: TDataSource;
    DS_Q_v_storage: TDataSource;
    ADOConnection1: TADOConnection;
    Q_v_goods_catalogIDgc: TAutoIncField;
    Q_v_goods_cataloggcName: TWideStringField;
    Q_v_goods_catalogtgName: TWideStringField;
    Q_v_goods_cataloggcDescription: TWideStringField;
    Q_v_goods_cataloggcPhoto: TBlobField;
    Q_v_goods_cataloggcCost: TBCDField;
    T_suppliers_catalogIDsc: TAutoIncField;
    T_suppliers_catalogscName: TWideStringField;
    T_suppliers_catalogscAddress: TWideStringField;
    T_suppliers_catalogscPhone: TWideStringField;
    T_suppliers_catalogscEmail: TWideStringField;
    T_goods_catalogIDgc: TAutoIncField;
    T_goods_cataloggcName: TWideStringField;
    T_goods_catalogIDtg: TIntegerField;
    T_goods_cataloggcDescription: TWideStringField;
    T_goods_cataloggcPhoto: TBlobField;
    T_goods_cataloggcCost: TBCDField;
    Q_v_goods_operationsIDoperation: TAutoIncField;
    Q_v_goods_operationsoDateTime: TDateTimeField;
    Q_v_goods_operationsoIsSale: TSmallintField;
    Q_v_goods_operationsscName: TWideStringField;
    Q_v_goods_operationsopType: TWideStringField;
    Q_v_goods_operationsoFullCost: TFMTBCDField;
    Q_v_operation_goods_list: TADOQuery;
    DS_Q_v_operation_goods_list: TDataSource;
    Q_v_operation_goods_listIDoperation: TIntegerField;
    Q_v_operation_goods_listIDgc: TIntegerField;
    Q_v_operation_goods_listocCount: TIntegerField;
    Q_v_operation_goods_listgcName: TWideStringField;
    Q_v_operation_goods_listgcCost: TBCDField;
    Q_v_operation_goods_listtgName: TWideStringField;
    Q_v_operation_goods_listogcFCost: TFMTBCDField;
    Q_v_operations_fullcost: TADOQuery;
    DS_Q_v_operations_fullcost: TDataSource;
    Q_v_selector_goods: TADOQuery;
    DS_Q_v_selector_goods: TDataSource;
    T_op_goods_listIDoperation: TIntegerField;
    T_op_goods_listIDgc: TIntegerField;
    T_op_goods_listocCount: TIntegerField;
    Q_v_selector_goodsIDgc: TAutoIncField;
    Q_v_selector_goodssNameCost: TWideStringField;
    Q_v_selector_goodssCount: TIntegerField;
    Q_avg_cost_by_type: TADOQuery;
    Q_sales_by_days: TADOQuery;
    Q_storage_count: TADOQuery;
    procedure Q_v_goods_catalogAfterScroll(DataSet: TDataSet);
    procedure T_goods_catalogAfterDelete(DataSet: TDataSet);
    procedure T_goods_catalogAfterPost(DataSet: TDataSet);
    procedure Q_v_goods_operationsAfterScroll(DataSet: TDataSet);
    procedure T_suppliers_catalogscEmailValidate(Sender: TField);
    procedure T_goods_cataloggcCostSetText(Sender: TField; const Text: string);
    procedure T_op_goods_listocCountChange(Sender: TField);
    procedure T_goods_catalogBeforePost(DataSet: TDataSet);
    procedure T_suppliers_catalogscNameGetText(Sender: TField; var Text: string;
      DisplayText: Boolean);
    procedure T_operationsAfterPost(DataSet: TDataSet);
    procedure T_operationsAfterDelete(DataSet: TDataSet);
    procedure T_op_goods_listAfterPost(DataSet: TDataSet);
    procedure T_op_goods_listAfterDelete(DataSet: TDataSet);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DataModule2: TDataModule2;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

procedure TDataModule2.Q_v_goods_catalogAfterScroll(DataSet: TDataSet);
begin
  if Q_v_goods_catalog.RecordCount > 0 then
    T_goods_catalog.Locate('IDgc', Q_v_goods_catalogIDgc.Value, []);
end;

procedure TDataModule2.Q_v_goods_operationsAfterScroll(DataSet: TDataSet);
begin
  // Синхронизируем таблицу операций с выбранной строкой в представлении
  if T_operations.Active and (Q_v_goods_operations.RecordCount > 0) then
    T_operations.Locate('IDoperation', Q_v_goods_operationsIDoperation.Value, []);
end;

procedure TDataModule2.T_goods_catalogAfterDelete(DataSet: TDataSet);
begin
  Q_v_goods_catalog.DisableControls();
  Q_v_goods_catalog.Requery();
  Q_v_storage.Requery();
  Q_v_goods_catalog.EnableControls();
end;

procedure TDataModule2.T_goods_catalogAfterPost(DataSet: TDataSet);
var
  pos: TBookmark;
begin
  pos := Q_v_goods_catalog.GetBookmark;
  Q_v_goods_catalog.Close();
  Q_v_goods_catalog.Open();
  Q_v_goods_catalog.GotoBookmark(pos);
  Q_v_storage.Requery();
end;

procedure TDataModule2.T_goods_catalogBeforePost(DataSet: TDataSet);
begin
if T_goods_catalogIDtg.IsNull or T_goods_cataloggcCost.IsNull or
(Length(T_goods_cataloggcName.AsString) < 2) then
raise Exception.Create('Наименования товара, тип товара и ' +
'цена не должны иметь пустые значения, а также Наименования ' +
'товара иметь короткую запись (менее трех символов)');
end;

procedure TDataModule2.T_goods_cataloggcCostSetText(Sender: TField;
  const Text: string);
var
Tmp: double;
begin
Tmp := StrToFloat(Text);
if Tmp < 5 then
ShowMessage('Стоимость товара должна быть больше 5 руб.')
else
T_goods_cataloggcCost.Value := Tmp;

end;

procedure TDataModule2.T_op_goods_listocCountChange(Sender: TField);
begin
    if T_op_goods_listocCount.Value < 1 then
raise Exception.Create
('Необходимо указать количество не менее одной единицы товара');
end;

procedure TDataModule2.T_suppliers_catalogscEmailValidate(Sender: TField);
begin
if not(pos('@', T_suppliers_catalogscEmail.AsString) > 0) then
begin
ShowMessage('В поле отсутствует символ @!');
Abort;
end;
end;

procedure TDataModule2.T_suppliers_catalogscNameGetText(Sender: TField;
  var Text: string; DisplayText: Boolean);
begin
if DisplayText then
Text := ' " ' + T_suppliers_catalogscName.AsString + ' " '
end;

procedure TDataModule2.T_operationsAfterPost(DataSet: TDataSet);
var
  IDoperation: integer;
begin
  Q_v_goods_operations.DisableControls();
  try
    Q_v_goods_operations.Requery();
    if not T_operations.IsEmpty then
    begin
      IDoperation := T_operations.FieldByName('IDoperation').AsInteger;
      Q_v_goods_operations.Locate('IDoperation', IDoperation, []);
    end;
  finally
    Q_v_goods_operations.EnableControls();
  end;
end;

procedure TDataModule2.T_operationsAfterDelete(DataSet: TDataSet);
begin
  Q_v_goods_operations.DisableControls();
  try
    Q_v_goods_operations.Requery();
  finally
    Q_v_goods_operations.EnableControls();
  end;
end;

procedure TDataModule2.T_op_goods_listAfterDelete(DataSet: TDataSet);
begin
  Q_v_operation_goods_list.DisableControls();
  try
    Q_v_operation_goods_list.Requery();
  finally
    Q_v_operation_goods_list.EnableControls();
  end;
  Q_v_operations_fullcost.Requery();
end;

procedure TDataModule2.T_op_goods_listAfterPost(DataSet: TDataSet);
var
  IDgcVal: integer;
begin
  IDgcVal := T_op_goods_listIDgc.Value;
  Q_v_operation_goods_list.DisableControls();
  try
    Q_v_operation_goods_list.Requery();
    Q_v_operation_goods_list.Locate('IDgc', IDgcVal, []);
  finally
    Q_v_operation_goods_list.EnableControls();
  end;
  Q_v_operations_fullcost.Requery();
end;

end.

unit Unit2;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB, System.Variants, Vcl.Dialogs,
  frxSmartMemo, frxClass, frCoreClasses, frxDBSet, Vcl.Imaging.jpeg, Vcl.Imaging.pngimage;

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
    T_suppliers_catalogscName: TWideStringField;
    T_suppliers_catalogscPhone: TWideStringField;
    T_suppliers_catalogscEmail: TWideStringField;
    T_goods_cataloggcName: TWideStringField;
    T_goods_catalogIDtg: TIntegerField;
    T_goods_cataloggcCost: TBCDField;
    T_goods_catalogIDgc: TAutoIncField;
    T_goods_cataloggcDescription: TWideStringField;
    T_goods_cataloggcPhoto: TBlobField;
    T_suppliers_catalogIDsc: TAutoIncField;
    T_suppliers_catalogscAddress: TWideStringField;
    Q_v_selector_goodsIDgc: TAutoIncField;
    Q_v_selector_goodssNameCost: TWideStringField;
    Q_v_selector_goodssCount: TIntegerField;
    Q_avg_cost_by_type: TADOQuery;
    Q_sales_by_days: TADOQuery;
    Q_storage_count: TADOQuery;
    frxDBDataset1: TfrxDBDataset;
    frxReport1: TfrxReport;
    frxReport2: TfrxReport;
    op_master: TfrxDBDataset;
    op_detail: TfrxDBDataset;
    frxReport3: TfrxReport;
    frxDBDataset2: TfrxDBDataset;
    frxReport4: TfrxReport;
    Q_v_storageIDstorage: TAutoIncField;
    Q_v_storageIDgc: TIntegerField;
    Q_v_storagesCount: TIntegerField;
    Q_v_storagegcName: TWideStringField;
    Q_v_storageIDtg: TIntegerField;
    Q_v_storagetgName: TWideStringField;
    procedure Q_v_goods_catalogAfterScroll(DataSet: TDataSet);
    procedure T_goods_catalogAfterDelete(DataSet: TDataSet);
    procedure T_goods_catalogAfterPost(DataSet: TDataSet);
    procedure Q_v_goods_operationsAfterScroll(DataSet: TDataSet);
    procedure Q_v_operation_goods_listAfterScroll(DataSet: TDataSet);
    procedure T_operationsAfterPost(DataSet: TDataSet);
    procedure T_operationsAfterDelete(DataSet: TDataSet);
    procedure T_op_goods_listAfterDelete(DataSet: TDataSet);
    procedure T_op_goods_listAfterPost(DataSet: TDataSet);
    procedure T_suppliers_catalogscEmailValidate(Sender: TField);
    procedure T_goods_cataloggcCostSetText(Sender: TField; const Text: string);
    procedure T_op_goods_listocCountChange(Sender: TField);
    procedure T_op_goods_listBeforePost(DataSet: TDataSet);
    procedure T_goods_catalogBeforePost(DataSet: TDataSet);
    procedure T_suppliers_catalogscNameGetText(Sender: TField; var Text: string;
      DisplayText: Boolean);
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

procedure TDataModule2.T_goods_catalogBeforePost(DataSet: TDataSet);
begin
  if T_goods_catalogIDtg.IsNull or T_goods_cataloggcCost.IsNull or
    (Length(T_goods_cataloggcName.AsString) < 2) then
    raise Exception.Create('Наименование товара, тип товара и ' +
      'цена не должны иметь пустые значения, а также наименование ' +
      'товара не должно быть короче двух символов');
end;

procedure TDataModule2.T_goods_cataloggcCostSetText(Sender: TField;
  const Text: string);
var
  Tmp: Double;
begin
  Tmp := StrToFloat(Text);
  if Tmp < 5 then
    ShowMessage('Стоимость товара должна быть больше 5 руб.')
  else
    T_goods_cataloggcCost.Value := Tmp;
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

procedure TDataModule2.T_op_goods_listBeforePost(DataSet: TDataSet);
var
  ErrMsgCnt: string; // сообщение о недостаточном количестве товара
  mod_val: Integer;  // расчёт допустимого количества при редактировании
begin
  ErrMsgCnt := 'Количество продаваемого товара должно быть не больше ' +
               'имеющегося на складе. Доступно для оформления продажи: ';

  // Проверяем, что выбраны товар и количество
  if T_op_goods_listIDgc.IsNull or T_op_goods_listocCount.IsNull then
    raise Exception.Create('Необходимо выбрать наименование товара и указать количество')
  // Если это продажа (oIsSale = 1), контролируем остаток на складе
  else if (T_operationsoIsSale.Value = 1) then
  begin
    // При добавлении нового товара в чек
    if T_op_goods_list.State = dsInsert then
      if (T_op_goods_listocCount.Value > Q_v_selector_goodssCount.Value) then
        raise Exception.Create(ErrMsgCnt + Q_v_selector_goodssCount.AsString);

    // При редактировании уже добавленного товара
    if T_op_goods_list.State = dsEdit then
    begin
      mod_val := Q_v_selector_goodssCount.Value + T_op_goods_listocCount.OldValue;
      // Если поменяли сам товар на другой — сверяем просто с текущим остатком нового товара
      if (T_op_goods_listIDgc.OldValue <> T_op_goods_listIDgc.NewValue)
        and (T_op_goods_listocCount.Value > Q_v_selector_goodssCount.Value) then
        raise Exception.Create(ErrMsgCnt + Q_v_selector_goodssCount.AsString)
      // Если товар тот же — учитываем уже «занятое» им старое количество (OldValue)
      else if (T_op_goods_listIDgc.OldValue = T_op_goods_listIDgc.NewValue)
        and (T_op_goods_listocCount.Value > mod_val) then
        raise Exception.Create(ErrMsgCnt + IntToStr(mod_val));
    end;
  end;
end;

procedure TDataModule2.T_op_goods_listocCountChange(Sender: TField);
begin
  if T_op_goods_listocCount.Value < 1 then
    raise Exception.Create('Необходимо указать количество не менее одной единицы товара');
end;

procedure TDataModule2.T_suppliers_catalogscEmailValidate(Sender: TField);
begin
  if not (Pos('@', T_suppliers_catalogscEmail.AsString) > 0) then
  begin
    ShowMessage('В поле отсутствует символ @!');
    Abort;
  end;
end;

procedure TDataModule2.T_suppliers_catalogscNameGetText(Sender: TField;
  var Text: string; DisplayText: Boolean);
begin
  if DisplayText then
    Text := ' "' + T_suppliers_catalogscName.AsString + '" '
  else
    Text := T_suppliers_catalogscName.AsString;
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

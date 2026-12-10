unit Unit5;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.ComCtrls, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.DBCtrls, Vcl.WinXPickers, Vcl.Mask, Vcl.Grids, Vcl.DBGrids;

type
  TForm5 = class(TForm)
    P_EditOperationInfo: TPanel;
    GB_DateTime: TGroupBox;
    TimePicker1: TTimePicker;
    DatePicker1: TDatePicker;
    GB_Supplier: TGroupBox;
    DBL_supplier: TDBLookupComboBox;
    B_ModifyOperationInfo: TButton;
    P_BaseControl: TPanel;
    B_AppendGoods: TButton;
    B_ModifyGoods: TButton;
    B_DeleteGoods: TButton;
    B_CompleteModifyOperation: TButton;
    StaticText1: TStaticText;
    StaticText2: TStaticText;
    Label1: TLabel;
    DBText1: TDBText;
    P_ModifyData: TPanel;
    Label2: TLabel;
    DBL_goods_selector: TDBLookupComboBox;
    Label3: TLabel;
    DBEdit1: TDBEdit;
    B_SaveData: TButton;
    B_CancelModify: TButton;
    DBGrid1: TDBGrid;
    DBText2: TDBText;
    procedure DatePicker1Change(Sender: TObject);
    procedure B_ModifyOperationInfoClick(Sender: TObject);
    procedure B_CompleteModifyOperationClick(Sender: TObject);
    procedure B_AppendGoodsClick(Sender: TObject);
    procedure B_ModifyGoodsClick(Sender: TObject);
    procedure B_DeleteGoodsClick(Sender: TObject);
    procedure B_SaveDataClick(Sender: TObject);
    procedure B_CancelModifyClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form5: TForm5;

implementation

{$R *.dfm}

uses Unit2;

procedure TForm5.B_AppendGoodsClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State = dsBrowse then
  begin
    DBGrid1.Enabled := False;
    // Указываем в параметре :IDgcSelected, что товар пока не выбран (-1)
    DataModule2.Q_v_selector_goods.Parameters[1].Value := -1;
    // Обновляем список доступных для выбора товаров
    DataModule2.Q_v_selector_goods.Requery();
    // Переходим в режим добавления новой строки
    DataModule2.T_op_goods_list.Append;
    P_ModifyData.Visible := True;
    P_BaseControl.Visible := False;
    P_EditOperationInfo.Enabled := False;
  end;
end;

procedure TForm5.B_CancelModifyClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State in [dsEdit, dsInsert] then
  begin
    DataModule2.T_op_goods_list.Cancel;
    P_BaseControl.Visible := True;
    P_ModifyData.Visible := False;
    DBGrid1.Enabled := True;
    P_EditOperationInfo.Enabled := True;
  end;
end;

procedure TForm5.B_CompleteModifyOperationClick(Sender: TObject);
begin
  Form5.Close;
end;

procedure TForm5.B_DeleteGoodsClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State = dsBrowse then
    if MessageDlg('Подтвердите удаление записи', mtConfirmation,
      [mbYes, mbNo], 0) = mrYes then
      DataModule2.T_op_goods_list.Delete;
end;

procedure TForm5.B_ModifyGoodsClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State = dsBrowse then
  begin
    DBGrid1.Enabled := False;
    // Синхронизируем выпадающий список с текущим товаром
    DataModule2.Q_v_selector_goods.Locate('IDgc',
      DataModule2.T_op_goods_listIDgc.Value, []);
    DataModule2.T_op_goods_list.Edit;
    P_ModifyData.Visible := True;
    P_BaseControl.Visible := False;
    P_EditOperationInfo.Enabled := False;
  end;
end;

procedure TForm5.B_ModifyOperationInfoClick(Sender: TObject);
begin
  if DataModule2.T_operations.State = dsEdit then
    DataModule2.T_operations.Post;
end;

procedure TForm5.B_SaveDataClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State in [dsEdit, dsInsert] then
  begin
    DataModule2.T_op_goods_list.Post;
    P_BaseControl.Visible := True;
    P_ModifyData.Visible := False;
    DBGrid1.Enabled := True;
    P_EditOperationInfo.Enabled := True;
  end;
end;

procedure TForm5.DatePicker1Change(Sender: TObject);
begin
  // Если во время активности формы изменились дата/время относительно БД
  if Form5.Active and (DataModule2.T_operationsoDateTime.Value <>
    (DatePicker1.Date + TimePicker1.Time)) then
  begin
    // Переводим НД в режим редактирования, если он в режиме просмотра
    if DataModule2.T_operations.State = dsBrowse then
      DataModule2.T_operations.Edit;
    // TDateTime = TDate + TTime
    DataModule2.T_operationsoDateTime.Value := DatePicker1.Date + TimePicker1.Time;
  end;
end;

procedure TForm5.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  // 1. Нельзя закрыть форму, если открыта панель редактирования товара
  if P_ModifyData.Visible then
  begin
    ShowMessage('В данный момент происходит изменения перечня товаров в рамках операции, вы не можете завершить оформление');
    CanClose := False;
    Exit();
  end;
  // 2. Если в операции нет ни одного товара — удаляем саму пустую операцию
  if DataModule2.T_op_goods_list.RecordCount = 0 then
  begin
    if DataModule2.T_operations.State = dsEdit then
      DataModule2.T_operations.Cancel;
    DataModule2.T_operations.Delete;
  end
  // 3. Если товары есть, но шапка операции не сохранена — предлагаем сохранить
  else if DataModule2.T_operations.State = dsEdit then
  begin
    if MessageDlg('Подтвердить сохранение измененных данных операции',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      DataModule2.T_operations.Post
    else
      DataModule2.T_operations.Cancel;
  end;
  // 4. Обновляем список операций и состояние склада
  DataModule2.T_operationsAfterPost(nil);
  DataModule2.Q_v_storage.Requery;
end;

procedure TForm5.FormShow(Sender: TObject);
begin
  if DataModule2.T_operationsoIsSale.Value = 1 then
  begin
    GB_Supplier.Visible := False;
    GB_DateTime.Caption := 'Дата и время продажи товара';
  end
  else
  begin
    GB_DateTime.Caption := 'Дата и время поставки товара';
    GB_Supplier.Visible := True;
  end;
end;

end.

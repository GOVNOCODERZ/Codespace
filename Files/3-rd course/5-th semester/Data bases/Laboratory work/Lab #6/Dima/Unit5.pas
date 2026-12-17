unit Unit5;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.DBCtrls,
  Vcl.WinXPickers, Vcl.ComCtrls, Unit2, Data.DB, Vcl.Grids, Vcl.DBGrids,
  Vcl.Mask;

type
  TForm5 = class(TForm)
    P_EditOperationInfo: TPanel;
    GB_DateTime: TGroupBox;
    GB_Supplier: TGroupBox;
    DatePicker1: TDateTimePicker;
    TimePicker1: TTimePicker;
    DBL_supplier: TDBLookupComboBox;
    B_ModifyOperationInfo: TButton;
    DBGrid1: TDBGrid;
    P_BaseControl: TPanel;
    B_ModifyGoods: TButton;
    B_DeleteGoods: TButton;
    B_AppendGoods: TButton;
    DBText1: TDBText;
    Label1: TLabel;
    B_CompleteModifyOperation: TButton;
    P_ModifyData: TPanel;
    DBL_goods_selector: TDBLookupComboBox;
    DBEdit1: TDBEdit;
    B_SaveData: TButton;
    B_CancelModify: TButton;
    Label2: TLabel;
    Label3: TLabel;
    DBText2: TDBText;
    procedure B_CompleteModifyOperationClick(Sender: TObject);
    procedure B_AppendGoodsClick(Sender: TObject);
    procedure B_ModifyGoodsClick(Sender: TObject);
    procedure B_DeleteGoodsClick(Sender: TObject);
    procedure B_SaveDataClick(Sender: TObject);
    procedure B_CancelModifyClick(Sender: TObject);
    procedure B_ModifyOperationInfoClick(Sender: TObject);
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

procedure TForm5.B_AppendGoodsClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State = dsBrowse then
  begin
    DBGrid1.Enabled := false; // Блокируем таблицу
    // Передаем -1, чтобы показать все доступные товары
    DataModule2.Q_v_selector_goods.Parameters[1].Value := -1;
    DataModule2.Q_v_selector_goods.Requery(); // Обновляем список товаров

    DataModule2.T_op_goods_list.Append; // Включаем режим добавления
    P_ModifyData.Visible := true;       // Показываем панель ввода
    P_BaseControl.Visible := false;     // Скрываем панель с кнопками
    P_EditOperationInfo.Enabled := false; // Блокируем верхнюю панель
  end;
end;

procedure TForm5.B_CancelModifyClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State in [dsEdit, dsInsert] then
  begin
    DataModule2.T_op_goods_list.Cancel; // Отменяем изменения
    P_BaseControl.Visible := true;
    P_ModifyData.Visible := false;
    DBGrid1.Enabled := true;
    P_EditOperationInfo.Enabled := true;
  end;
end;

procedure TForm5.B_CompleteModifyOperationClick(Sender: TObject);
begin
  Form5.Close;
end;

procedure TForm5.B_DeleteGoodsClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State = dsBrowse then
    if MessageDlg('Подтвердите удаление записи', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      DataModule2.T_op_goods_list.Delete;
end;

procedure TForm5.B_ModifyGoodsClick(Sender: TObject);
begin
  if DataModule2.T_op_goods_list.State = dsBrowse then
  begin
    DBGrid1.Enabled := false;

    DataModule2.Q_v_selector_goods.Locate('IDgc', DataModule2.T_op_goods_listIDgc.Value, []);

    DataModule2.T_op_goods_list.Edit;

    P_ModifyData.Visible := true;
    P_BaseControl.Visible := false;
    P_EditOperationInfo.Enabled := false;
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
    DataModule2.T_op_goods_list.Post; // Сохраняем
    P_BaseControl.Visible := true;    // Возвращаем панели
    P_ModifyData.Visible := false;
    DBGrid1.Enabled := true;
    P_EditOperationInfo.Enabled := true;
  end;
end;

procedure TForm5.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if P_ModifyData.Visible then
  begin
    ShowMessage('В данный момент происходит изменение перечня товаров в рамках операции, вы не можете завершить оформление');
    CanClose := false;
    exit();
  end;

  if DataModule2.T_op_goods_list.RecordCount = 0 then
  begin
    if DataModule2.T_operations.State = dsEdit then
      DataModule2.T_operations.Cancel;
    DataModule2.T_operations.Delete;
  end
  else if DataModule2.T_operations.State = dsEdit then
  begin
    if MessageDlg('Подтвердить сохранение измененных данных операции',
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      DataModule2.T_operations.Post
    else
      DataModule2.T_operations.Cancel;
  end;

  DataModule2.T_operationsAfterPost(nil);
  DataModule2.Q_v_storage.Requery;
end;

end.

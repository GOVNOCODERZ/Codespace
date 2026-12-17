unit Unit4;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.DBCtrls, Vcl.StdCtrls,
  Vcl.Grids, Vcl.DBGrids, Vcl.ComCtrls, Vcl.ExtCtrls, Vcl.Mask;

type
  TForm4 = class(TForm)
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    DBGrid1: TDBGrid;
    DBGrid2: TDBGrid;
    Label1: TLabel;
    DBText1: TDBText;
    InsertEditDeletePanel: TPanel;
    InsertButton: TButton;
    EditButton: TButton;
    DeleteButton: TButton;
    PanelToInputValues: TPanel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    DBLookupComboBox1: TDBLookupComboBox;
    DBEdit1: TDBEdit;
    DBEdit3: TDBEdit;
    DBEdit2: TDBEdit;
    PostButton: TButton;
    CancelButton: TButton;
    procedure CancelButtonClick(Sender: TObject);
    procedure PostButtonClick(Sender: TObject);
    procedure InsertButtonClick(Sender: TObject);
    procedure EditButtonClick(Sender: TObject);
    procedure DeleteButtonClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form4: TForm4;

implementation

{$R *.dfm}

uses Unit2;

procedure TForm4.InsertButtonClick(Sender: TObject);
begin
  if DataModule2.T_goods_catalog.State = dsBrowse then
  begin
    DBGrid1.Enabled := False;
    InsertEditDeletePanel.Visible := False;
    PanelToInputValues.Visible := True;
    DataModule2.T_goods_catalog.Append;
  end;
end;

procedure TForm4.EditButtonClick(Sender: TObject);
begin
  if DataModule2.T_goods_catalog.State = dsBrowse then
  begin
    DBGrid1.Enabled := False;
    InsertEditDeletePanel.Visible := False;
    PanelToInputValues.Visible := True;
    DataModule2.T_goods_catalog.Edit;
  end;
end;

procedure TForm4.DeleteButtonClick(Sender: TObject);
begin
  if DataModule2.T_goods_catalog.State = dsBrowse then
    if MessageDlg('Подтвердите удаление записи', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      DataModule2.T_goods_catalog.Delete;
end;

procedure TForm4.PostButtonClick(Sender: TObject);
begin
  if DataModule2.T_goods_catalog.State in [dsInsert, dsEdit] then
  begin
    DataModule2.T_goods_catalog.Post;
    InsertEditDeletePanel.Visible := True;
    PanelToInputValues.Visible := False;
    DBGrid1.Enabled := True;
  end;
end;

procedure TForm4.CancelButtonClick(Sender: TObject);
begin
  if DataModule2.T_goods_catalog.State in [dsInsert, dsEdit] then
  begin
    DataModule2.T_goods_catalog.Cancel;
    InsertEditDeletePanel.Visible := True;
    PanelToInputValues.Visible := False;
    DBGrid1.Enabled := True;
  end;
end;

end.

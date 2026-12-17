unit Unit1;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Data.Win.ADODB, Vcl.ComCtrls,
  Vcl.Grids, Vcl.DBGrids, Vcl.Menus, Vcl.StdCtrls, Unit5, Vcl.ExtCtrls;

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
    Panel1: TPanel;
    RadioGroup1: TRadioGroup;
    PopupMenu1: TPopupMenu;
    N5: TMenuItem;
    N6: TMenuItem;
    N7: TMenuItem;
    procedure N2Click(Sender: TObject);
    procedure N3Click(Sender: TObject);
    procedure N4Click(Sender: TObject);
    procedure RadioGroup1Click(Sender: TObject);
    procedure N5Click(Sender: TObject);
    procedure N6Click(Sender: TObject);
    procedure N7Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

uses Unit2, Unit3, Unit4;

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

end.

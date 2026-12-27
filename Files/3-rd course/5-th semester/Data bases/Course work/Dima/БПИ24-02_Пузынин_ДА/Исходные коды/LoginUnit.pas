unit LoginUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls;

type
  TLoginForm = class(TForm)
    Lbl_Title: TLabel;
    Lbl_Login: TLabel;
    Lbl_Password: TLabel;
    E_Login: TEdit;
    E_Password: TEdit;
    Btn_Login: TButton;
    Btn_Guest: TButton;
    Btn_Cancel: TButton;
    Lbl_Hint: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure Btn_LoginClick(Sender: TObject);
    procedure Btn_GuestClick(Sender: TObject);
  private
  public
  end;

var
  LoginForm: TLoginForm;

implementation

{$R *.dfm}

uses DMUnit;

procedure TLoginForm.FormCreate(Sender: TObject);
begin
  Caption := 'Авторизация — Справочник по оружию';
  Lbl_Title.Caption := 'Вход в информационную систему';
  Lbl_Login.Caption := 'Логин:';
  Lbl_Password.Caption := 'Пароль:';
  Btn_Login.Caption := 'Войти';
  Btn_Guest.Caption := 'Гостевой вход';
  Btn_Cancel.Caption := 'Выход';
  Lbl_Hint.Caption :=
    'Демо-учётные записи:' + sLineBreak +
    'Администратор: admin / admin123' + sLineBreak +
    'Редактор: editor / editor123   |   Гость: guest / guest123';
  E_Login.Text := 'admin';
  E_Password.Text := '';
end;

procedure TLoginForm.Btn_LoginClick(Sender: TObject);
var
  ErrMsg: string;
begin
  if DM.AuthenticateUser(E_Login.Text, E_Password.Text, ErrMsg) then
    ModalResult := mrOk
  else
  begin
    MessageDlg(ErrMsg, mtWarning, [mbOK], 0);
    E_Password.SetFocus;
    E_Password.SelectAll;
  end;
end;

procedure TLoginForm.Btn_GuestClick(Sender: TObject);
begin
  DM.LoginAsGuest;
  ModalResult := mrOk;
end;

end.

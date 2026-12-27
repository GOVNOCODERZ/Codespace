unit UsersUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.Hash,
  System.UITypes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB,
  Vcl.Grids, Vcl.DBGrids, Vcl.StdCtrls, Vcl.ExtCtrls;

type
  TUsersForm = class(TForm)
    DBGrid_Users: TDBGrid;
    P_Add: TPanel;
    Lbl_Login: TLabel;
    E_Login: TEdit;
    Lbl_FullName: TLabel;
    E_FullName: TEdit;
    Lbl_Password: TLabel;
    E_Password: TEdit;
    Lbl_Role: TLabel;
    CB_Role: TComboBox;
    Chk_Active: TCheckBox;
    Btn_AddUser: TButton;
    Btn_ToggleActive: TButton;
    Btn_ResetPwd: TButton;
    Btn_DeleteUser: TButton;
    Btn_Close: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Btn_AddUserClick(Sender: TObject);
    procedure Btn_ToggleActiveClick(Sender: TObject);
    procedure Btn_ResetPwdClick(Sender: TObject);
    procedure Btn_DeleteUserClick(Sender: TObject);
  private
    procedure SetupColumns;
    procedure FillRoles;
  public
  end;

var
  UsersForm: TUsersForm;

implementation

{$R *.dfm}

uses DMUnit;

procedure TUsersForm.FormCreate(Sender: TObject);
begin
  Caption := 'Управление пользователями и ролями';
  Lbl_Login.Caption := 'Логин *:';
  Lbl_FullName.Caption := 'ФИО пользователя *:';
  Lbl_Password.Caption := 'Пароль *:';
  Lbl_Role.Caption := 'Роль *:';
  Chk_Active.Caption := 'Активен';
  Btn_AddUser.Caption := 'Добавить пользователя';
  Btn_ToggleActive.Caption := 'Блокировать / Разблок.';
  Btn_ResetPwd.Caption := 'Сменить пароль';
  Btn_DeleteUser.Caption := 'Удалить пользователя';
  Btn_Close.Caption := 'Закрыть';
end;

procedure TUsersForm.SetupColumns;

  procedure AddCol(const FieldName, Title: string; Width: Integer);
  var
    Col: TColumn;
  begin
    Col := DBGrid_Users.Columns.Add;
    Col.FieldName := FieldName;
    Col.Title.Caption := Title;
    Col.Width := Width;
  end;

begin
  DBGrid_Users.Columns.Clear;
  AddCol('IDuser', 'Код', 50);
  AddCol('uLogin', 'Логин', 120);
  AddCol('uFullName', 'ФИО', 210);
  AddCol('rName', 'Роль', 130);
  AddCol('uIsActive', 'Активен (1/0)', 90);
  AddCol('uCreatedAt', 'Создан', 130);
end;

procedure TUsersForm.FillRoles;
begin
  CB_Role.Items.BeginUpdate;
  try
    CB_Role.Items.Clear;
    DM.T_roles.First;
    while not DM.T_roles.Eof do
    begin
      CB_Role.Items.AddObject(
        DM.T_roles.FieldByName('rName').AsString,
        TObject(NativeInt(DM.T_roles.FieldByName('IDrole').AsInteger)));
      DM.T_roles.Next;
    end;
    if CB_Role.Items.Count > 0 then
      CB_Role.ItemIndex := 0;
  finally
    CB_Role.Items.EndUpdate;
  end;
end;

procedure TUsersForm.FormShow(Sender: TObject);
begin
  FillRoles;
  DM.RefreshUsers;
  SetupColumns;
end;

procedure TUsersForm.Btn_AddUserClick(Sender: TObject);
var
  RoleID, IsAct: Integer;
  PwdHash: string;
begin
  if (Trim(E_Login.Text) = '') or (Trim(E_FullName.Text) = '') or (E_Password.Text = '') then
  begin
    MessageDlg('Заполните логин, ФИО и пароль.', mtWarning, [mbOK], 0);
    Exit;
  end;
  if CB_Role.ItemIndex < 0 then Exit;

  RoleID := Integer(NativeInt(CB_Role.Items.Objects[CB_Role.ItemIndex]));
  if Chk_Active.Checked then IsAct := 1 else IsAct := 0;
  PwdHash := LowerCase(THashSHA2.GetHashString(E_Password.Text));

  try
    DM.Q_Exec.Close;
    DM.Q_Exec.SQL.Text :=
      'INSERT INTO users (uLogin, uPasswordHash, uFullName, IDrole, uIsActive) ' +
      'VALUES (:pLogin, :pHash, :pName, :pRole, :pAct)';
    DM.Q_Exec.Parameters.ParamByName('pLogin').Value := Trim(E_Login.Text);
    DM.Q_Exec.Parameters.ParamByName('pHash').Value := PwdHash;
    DM.Q_Exec.Parameters.ParamByName('pName').Value := Trim(E_FullName.Text);
    DM.Q_Exec.Parameters.ParamByName('pRole').Value := RoleID;
    DM.Q_Exec.Parameters.ParamByName('pAct').Value := IsAct;
    DM.Q_Exec.ExecSQL;

    E_Login.Text := '';
    E_FullName.Text := '';
    E_Password.Text := '';
    DM.RefreshUsers;
  except
    on E: Exception do
      MessageDlg('Ошибка создания пользователя: ' + E.Message, mtError, [mbOK], 0);
  end;
end;

procedure TUsersForm.Btn_ToggleActiveClick(Sender: TObject);
var
  UID, NewAct: Integer;
begin
  if DM.Q_Users.IsEmpty then Exit;
  UID := DM.Q_Users.FieldByName('IDuser').AsInteger;
  if UID = DM.CurrentUserID then
  begin
    MessageDlg('Нельзя заблокировать собственную активную учётную запись.', mtWarning, [mbOK], 0);
    Exit;
  end;
  if DM.Q_Users.FieldByName('uIsActive').AsInteger = 1 then NewAct := 0 else NewAct := 1;
  DM.ADOConnection1.Execute(Format('UPDATE users SET uIsActive = %d WHERE IDuser = %d', [NewAct, UID]));
  DM.RefreshUsers;
  DM.Q_Users.Locate('IDuser', UID, []);
end;

procedure TUsersForm.Btn_ResetPwdClick(Sender: TObject);
var
  UID: Integer;
  NewPwd, PwdHash: string;
begin
  if DM.Q_Users.IsEmpty then Exit;
  UID := DM.Q_Users.FieldByName('IDuser').AsInteger;
  NewPwd := '';
  if not InputQuery('Смена пароля', 'Введите новый пароль для ' +
    DM.Q_Users.FieldByName('uLogin').AsString + ':', NewPwd) then
    Exit;
  if Trim(NewPwd) = '' then
  begin
    MessageDlg('Пароль не может быть пустым.', mtWarning, [mbOK], 0);
    Exit;
  end;
  PwdHash := LowerCase(THashSHA2.GetHashString(NewPwd));
  DM.Q_Exec.Close;
  DM.Q_Exec.SQL.Text := 'UPDATE users SET uPasswordHash = :pHash WHERE IDuser = :pUID';
  DM.Q_Exec.Parameters.ParamByName('pHash').Value := PwdHash;
  DM.Q_Exec.Parameters.ParamByName('pUID').Value := UID;
  DM.Q_Exec.ExecSQL;
  MessageDlg('Пароль успешно обновлён.', mtInformation, [mbOK], 0);
end;

procedure TUsersForm.Btn_DeleteUserClick(Sender: TObject);
var
  UID: Integer;
  ULogin: string;
begin
  if DM.Q_Users.IsEmpty then Exit;
  UID := DM.Q_Users.FieldByName('IDuser').AsInteger;
  ULogin := DM.Q_Users.FieldByName('uLogin').AsString;
  if MessageDlg('Удалить пользователя "' + ULogin + '"?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    try
      DM.ADOConnection1.Execute('DELETE FROM users WHERE IDuser = ' + IntToStr(UID));
      DM.RefreshUsers;
    except
      on E: Exception do
        MessageDlg('Ошибка удаления пользователя: ' + E.Message, mtError, [mbOK], 0);
    end;
  end;
end;

end.

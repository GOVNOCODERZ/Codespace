program WeaponsHandbook;

uses
  Vcl.Forms,
  Vcl.Dialogs,
  System.UITypes,
  System.SysUtils,
  DMUnit in 'DMUnit.pas' {DM: TDataModule},
  LoginUnit in 'LoginUnit.pas' {LoginForm},
  MainUnit in 'MainUnit.pas' {MainForm},
  WeaponEditUnit in 'WeaponEditUnit.pas' {WeaponEditForm},
  DictUnit in 'DictUnit.pas' {DictForm},
  ChartsUnit in 'ChartsUnit.pas' {ChartsForm},
  CompareUnit in 'CompareUnit.pas' {CompareForm},
  UsersUnit in 'UsersUnit.pas' {UsersForm},
  ReportUnit in 'ReportUnit.pas';

{$R *.res}

var
  ErrMsg: string;
begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Справочник по стрелковому оружию';
  Application.CreateForm(TDM, DM);

  if not DM.ConnectFromIni(ErrMsg) then
  begin
    MessageDlg(
      'Не удалось подключиться к базе данных MySQL/MariaDB.' + sLineBreak +
      'Проверьте, что сервер запущен, база weapons_handbook создана, ' +
      'и параметры в config.ini указаны верно.' + sLineBreak + sLineBreak +
      'Ошибка: ' + ErrMsg,
      mtError, [mbOK], 0);
    Exit;
  end;

  Application.CreateForm(TLoginForm, LoginForm);
  if LoginForm.ShowModal <> mrOk then
  begin
    LoginForm.Free;
    Exit;
  end;
  LoginForm.Free;

  Application.CreateForm(TMainForm, MainForm);
  Application.CreateForm(TWeaponEditForm, WeaponEditForm);
  Application.CreateForm(TDictForm, DictForm);
  Application.CreateForm(TChartsForm, ChartsForm);
  Application.CreateForm(TCompareForm, CompareForm);
  Application.CreateForm(TUsersForm, UsersForm);
  Application.Run;
end.

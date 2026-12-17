unit DMUnit;

interface

uses
  System.SysUtils, System.Classes, System.IniFiles, System.Hash,
  Data.DB, Data.Win.ADODB, Vcl.ExtCtrls, Vcl.Graphics, System.Variants;

type
  TDM = class(TDataModule)
    ADOConnection1: TADOConnection;
    T_weapon_types: TADOTable;
    DS_T_weapon_types: TDataSource;
    T_countries: TADOTable;
    DS_T_countries: TDataSource;
    T_manufacturers: TADOTable;
    DS_T_manufacturers: TDataSource;
    T_calibers: TADOTable;
    DS_T_calibers: TDataSource;
    T_action_types: TADOTable;
    DS_T_action_types: TDataSource;
    T_weapons: TADOTable;
    DS_T_weapons: TDataSource;
    T_modifications: TADOTable;
    DS_T_modifications: TDataSource;
    T_weapon_operators: TADOTable;
    DS_T_weapon_operators: TDataSource;
    T_roles: TADOTable;
    DS_T_roles: TDataSource;
    T_users: TADOTable;
    DS_T_users: TDataSource;
    Q_Catalog: TADOQuery;
    DS_Q_Catalog: TDataSource;
    Q_Modifications: TADOQuery;
    DS_Q_Modifications: TDataSource;
    Q_Operators: TADOQuery;
    DS_Q_Operators: TDataSource;
    Q_Manufacturers: TADOQuery;
    DS_Q_Manufacturers: TDataSource;
    Q_Users: TADOQuery;
    DS_Q_Users: TDataSource;
    Q_ChartByType: TADOQuery;
    Q_ChartByCountry: TADOQuery;
    Q_ChartByDecade: TADOQuery;
    Q_ChartRangeByType: TADOQuery;
    Q_ReportMfg: TADOQuery;
    DS_Q_ReportMfg: TDataSource;
    Q_Exec: TADOQuery;
    procedure Q_CatalogAfterScroll(DataSet: TDataSet);
    procedure Q_ManufacturersAfterScroll(DataSet: TDataSet);
  private
    FOnWeaponChanged: TNotifyEvent;
    FLastServerInfo: string;
    function EscapeSqlStr(const S: string): string;
  public
    CurrentUserID: Integer;
    CurrentLogin: string;
    CurrentFullName: string;
    CurrentRoleCode: string;
    CurrentRoleName: string;

    property OnWeaponChanged: TNotifyEvent read FOnWeaponChanged write FOnWeaponChanged;
    property LastServerInfo: string read FLastServerInfo;

    function IsAdmin: Boolean;
    function CanEdit: Boolean;
    function ConnectFromIni(out ErrMsg: string): Boolean;
    function AuthenticateUser(const ALogin, APassword: string; out ErrMsg: string): Boolean;
    procedure LoginAsGuest;
    procedure OpenAllDataSets;
    procedure ApplyCatalogFilter(
      const SearchText: string;
      TypeID, CountryID, CaliberID, ActionID, ServiceMode, YearFrom, YearTo: Integer;
      UseYearFilter: Boolean;
      const SortField: string;
      SortAsc: Boolean);
    procedure LoadWeaponDetails(WeaponID: Integer);
    procedure RefreshCharts(FilterTypeID: Integer = 0);
    procedure RefreshUsers;
    procedure RefreshManufacturers;
    function GetCurrentWeaponID: Integer;
    class procedure LoadBlobToImage(AField: TField; AImage: TImage);
  end;

var
  DM: TDM;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

function TDM.EscapeSqlStr(const S: string): string;
begin
  Result := StringReplace(S, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, '''', '''''', [rfReplaceAll]);
end;

function TDM.IsAdmin: Boolean;
begin
  Result := SameText(CurrentRoleCode, 'admin');
end;

function TDM.CanEdit: Boolean;
begin
  Result := SameText(CurrentRoleCode, 'admin') or SameText(CurrentRoleCode, 'editor');
end;

function TDM.ConnectFromIni(out ErrMsg: string): Boolean;
var
  IniPath: string;
  Ini: TIniFile;
  Driver, Server, Port, Database, User, Password, ConnStr: string;
begin
  Result := False;
  ErrMsg := '';
  IniPath := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'config.ini';

  Ini := TIniFile.Create(IniPath);
  try
    if not FileExists(IniPath) then
    begin
      Ini.WriteString('Database', 'Driver', 'MySQL ODBC 26.7 Unicode Driver');
      Ini.WriteString('Database', 'Server', '127.0.0.1');
      Ini.WriteString('Database', 'Port', '3306');
      Ini.WriteString('Database', 'Database', 'weapons_handbook');
      Ini.WriteString('Database', 'User', 'root');
      Ini.WriteString('Database', 'Password', '');
    end;

    Driver := Ini.ReadString('Database', 'Driver', 'MySQL ODBC 26.7 Unicode Driver');
    Server := Ini.ReadString('Database', 'Server', '127.0.0.1');
    Port := Ini.ReadString('Database', 'Port', '3306');
    Database := Ini.ReadString('Database', 'Database', 'weapons_handbook');
    User := Ini.ReadString('Database', 'User', 'root');
    Password := Ini.ReadString('Database', 'Password', '');
  finally
    Ini.Free;
  end;

  FLastServerInfo := Server + ':' + Port + ' / ' + Database;

  ConnStr :=
    'Provider=MSDASQL.1;Persist Security Info=False;' +
    'Extended Properties="COLUMN_SIZE_S32=1;' +
    'DATABASE=' + Database + ';' +
    'DB=' + Database + ';' +
    'DRIVER=' + Driver + ';' +
    'NO_SCHEMA=1;' +
    'PORT=' + Port + ';' +
    'SERVER=' + Server + ';' +
    'UID=' + User + ';' +
    'USER=' + User;
  if Password <> '' then
    ConnStr := ConnStr + ';PWD=' + Password;
  ConnStr := ConnStr + '"';

  try
    ADOConnection1.Connected := False;
    ADOConnection1.ConnectionString := ConnStr;
    ADOConnection1.DefaultDatabase := Database;
    ADOConnection1.Connected := True;
    Result := True;
  except
    on E: Exception do
      ErrMsg := E.Message;
  end;
end;

function TDM.AuthenticateUser(const ALogin, APassword: string; out ErrMsg: string): Boolean;
var
  PwdHash: string;
begin
  Result := False;
  ErrMsg := '';
  if Trim(ALogin) = '' then
  begin
    ErrMsg := 'Введите логин пользователя.';
    Exit;
  end;

  PwdHash := LowerCase(THashSHA2.GetHashString(APassword));
  try
    Q_Exec.Close;
    Q_Exec.SQL.Text :=
      'SELECT u.IDuser, u.uLogin, u.uFullName, u.uIsActive, r.rCode, r.rName ' +
      'FROM users u JOIN roles r ON u.IDrole = r.IDrole ' +
      'WHERE u.uLogin = :pLogin AND u.uPasswordHash = :pHash LIMIT 1';
    Q_Exec.Parameters.ParamByName('pLogin').Value := Trim(ALogin);
    Q_Exec.Parameters.ParamByName('pHash').Value := PwdHash;
    Q_Exec.Open;

    if Q_Exec.IsEmpty then
    begin
      ErrMsg := 'Неверный логин или пароль.';
      Exit;
    end;

    if Q_Exec.FieldByName('uIsActive').AsInteger <> 1 then
    begin
      ErrMsg := 'Учётная запись заблокирована администратором.';
      Exit;
    end;

    CurrentUserID := Q_Exec.FieldByName('IDuser').AsInteger;
    CurrentLogin := Q_Exec.FieldByName('uLogin').AsString;
    CurrentFullName := Q_Exec.FieldByName('uFullName').AsString;
    CurrentRoleCode := Q_Exec.FieldByName('rCode').AsString;
    CurrentRoleName := Q_Exec.FieldByName('rName').AsString;
    Q_Exec.Close;
    Result := True;
  except
    on E: Exception do
      ErrMsg := 'Ошибка проверки учётной записи: ' + E.Message;
  end;
end;

procedure TDM.LoginAsGuest;
begin
  CurrentUserID := 0;
  CurrentLogin := 'guest';
  CurrentFullName := 'Гостевой вход';
  CurrentRoleCode := 'guest';
  CurrentRoleName := 'Гость';
end;

procedure TDM.OpenAllDataSets;
begin
  T_weapon_types.Close; T_weapon_types.Open;
  T_countries.Close; T_countries.Open;
  T_manufacturers.Close; T_manufacturers.Open;
  T_calibers.Close; T_calibers.Open;
  T_action_types.Close; T_action_types.Open;
  T_weapons.Close; T_weapons.Open;
  T_modifications.Close; T_modifications.Open;
  T_weapon_operators.Close; T_weapon_operators.Open;
  T_roles.Close; T_roles.Open;
  T_users.Close; T_users.Open;

  RefreshManufacturers;
  RefreshUsers;
  ApplyCatalogFilter('', 0, 0, 0, 0, 0, 1850, 2030, False, 'wName', True);
end;

procedure TDM.ApplyCatalogFilter(
  const SearchText: string;
  TypeID, CountryID, CaliberID, ActionID, ServiceMode, YearFrom, YearTo: Integer;
  UseYearFilter: Boolean;
  const SortField: string;
  SortAsc: Boolean);
var
  SQLStr, WhereStr, SearchEsc, SafeOrder, DirStr: string;
begin
  WhereStr := ' WHERE 1=1';

  if Trim(SearchText) <> '' then
  begin
    SearchEsc := '%' + EscapeSqlStr(Trim(SearchText)) + '%';
    WhereStr := WhereStr +
      ' AND (wName LIKE ''' + SearchEsc + '''' +
      ' OR IFNULL(wIndex, '''') LIKE ''' + SearchEsc + '''' +
      ' OR mName LIKE ''' + SearchEsc + '''' +
      ' OR calName LIKE ''' + SearchEsc + '''' +
      ' OR IFNULL(wDescription, '''') LIKE ''' + SearchEsc + ''')';
  end;

  if TypeID > 0 then
    WhereStr := WhereStr + ' AND IDwt = ' + IntToStr(TypeID);
  if CountryID > 0 then
    WhereStr := WhereStr + ' AND IDcountry = ' + IntToStr(CountryID);
  if CaliberID > 0 then
    WhereStr := WhereStr + ' AND IDcaliber = ' + IntToStr(CaliberID);
  if ActionID > 0 then
    WhereStr := WhereStr + ' AND IDaction = ' + IntToStr(ActionID);

  if ServiceMode = 1 then
    WhereStr := WhereStr + ' AND wInService = 1'
  else if ServiceMode = 2 then
    WhereStr := WhereStr + ' AND wInService = 0';

  if UseYearFilter then
    WhereStr := WhereStr + Format(' AND wYear BETWEEN %d AND %d', [YearFrom, YearTo]);

  // Безопасная проверка имени столбца сортировки
  SafeOrder := 'wName';
  if (SortField = 'wName') or (SortField = 'wIndex') or (SortField = 'wtName') or
     (SortField = 'mName') or (SortField = 'cName') or (SortField = 'calName') or
     (SortField = 'aName') or (SortField = 'wYear') or (SortField = 'wWeightKg') or
     (SortField = 'wLengthMm') or (SortField = 'wBarrelMm') or (SortField = 'wRangeM') or
     (SortField = 'wFireRate') or (SortField = 'wMagCapacity') or (SortField = 'wServiceText') then
    SafeOrder := SortField;

  if SortAsc then
    DirStr := ' ASC'
  else
    DirStr := ' DESC';

  SQLStr := 'SELECT * FROM view_weapons_catalog' + WhereStr +
            ' ORDER BY ' + SafeOrder + DirStr + ', wName ASC';

  Q_Catalog.DisableControls;
  try
    Q_Catalog.Close;
    Q_Catalog.SQL.Text := SQLStr;
    Q_Catalog.Open;
  finally
    Q_Catalog.EnableControls;
  end;

  LoadWeaponDetails(GetCurrentWeaponID);
  if Assigned(FOnWeaponChanged) then
    FOnWeaponChanged(Self);
end;

function TDM.GetCurrentWeaponID: Integer;
begin
  if Q_Catalog.Active and (not Q_Catalog.IsEmpty) then
    Result := Q_Catalog.FieldByName('IDweapon').AsInteger
  else
    Result := -1;
end;

procedure TDM.LoadWeaponDetails(WeaponID: Integer);
begin
  Q_Modifications.Close;
  Q_Modifications.SQL.Text :=
    'SELECT IDmod, IDweapon, modName, modYear, modChanges ' +
    'FROM modifications WHERE IDweapon = ' + IntToStr(WeaponID) +
    ' ORDER BY modYear ASC, modName ASC';
  Q_Modifications.Open;

  Q_Operators.Close;
  Q_Operators.SQL.Text :=
    'SELECT IDweapon, IDcountry, cName, cCode, opStartYear, opEndYear, opStatus ' +
    'FROM view_weapon_operators WHERE IDweapon = ' + IntToStr(WeaponID) +
    ' ORDER BY opStartYear ASC, cName ASC';
  Q_Operators.Open;
end;

procedure TDM.Q_CatalogAfterScroll(DataSet: TDataSet);
begin
  if Q_Catalog.ControlsDisabled then
    Exit;
  LoadWeaponDetails(GetCurrentWeaponID);
  if Assigned(FOnWeaponChanged) then
    FOnWeaponChanged(Self);
end;

procedure TDM.Q_ManufacturersAfterScroll(DataSet: TDataSet);
begin
  if T_manufacturers.Active and Q_Manufacturers.Active and (not Q_Manufacturers.IsEmpty) then
    T_manufacturers.Locate('IDmfg', Q_Manufacturers.FieldByName('IDmfg').AsInteger, []);
end;

procedure TDM.RefreshCharts(FilterTypeID: Integer);
var
  SqlCountry: string;
begin
  Q_ChartByType.Close;
  Q_ChartByType.SQL.Text :=
    'SELECT wtName, weaponCount, avgRangeM, avgWeightKg FROM view_chart_by_type ORDER BY weaponCount DESC';
  Q_ChartByType.Open;

  if FilterTypeID > 0 then
    SqlCountry :=
      'SELECT c.cName, COUNT(w.IDweapon) AS weaponCount ' +
      'FROM countries c ' +
      'JOIN manufacturers m ON c.IDcountry = m.IDcountry ' +
      'JOIN weapons w ON m.IDmfg = w.IDmfg ' +
      'WHERE w.IDwt = ' + IntToStr(FilterTypeID) + ' ' +
      'GROUP BY c.IDcountry, c.cName ORDER BY weaponCount DESC'
  else
    SqlCountry := 'SELECT cName, weaponCount FROM view_chart_by_country ORDER BY weaponCount DESC';

  Q_ChartByCountry.Close;
  Q_ChartByCountry.SQL.Text := SqlCountry;
  Q_ChartByCountry.Open;

  Q_ChartByDecade.Close;
  Q_ChartByDecade.SQL.Text :=
    'SELECT decadeLabel, decadeStart, weaponCount FROM view_chart_by_decade ORDER BY decadeStart ASC';
  Q_ChartByDecade.Open;

  Q_ChartRangeByType.Close;
  Q_ChartRangeByType.SQL.Text :=
    'SELECT wtName, IFNULL(avgRangeM, 0) AS avgRangeM FROM view_chart_by_type ORDER BY avgRangeM DESC';
  Q_ChartRangeByType.Open;
end;

procedure TDM.RefreshUsers;
begin
  Q_Users.Close;
  Q_Users.SQL.Text := 'SELECT * FROM view_users_roles ORDER BY IDuser ASC';
  Q_Users.Open;
end;

procedure TDM.RefreshManufacturers;
begin
  Q_Manufacturers.Close;
  Q_Manufacturers.SQL.Text := 'SELECT * FROM view_manufacturers ORDER BY mName ASC';
  Q_Manufacturers.Open;
end;

class procedure TDM.LoadBlobToImage(AField: TField; AImage: TImage);
var
  MS: TMemoryStream;
  WIC: TWICImage;
begin
  AImage.Picture.Assign(nil);
  if (AField = nil) or AField.IsNull then
    Exit;
  MS := TMemoryStream.Create;
  try
    TBlobField(AField).SaveToStream(MS);
    if MS.Size = 0 then
      Exit;
    MS.Position := 0;
    WIC := TWICImage.Create;
    try
      WIC.LoadFromStream(MS);
      AImage.Picture.Assign(WIC);
    finally
      WIC.Free;
    end;
  finally
    MS.Free;
  end;
end;

end.

unit DMUnit;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.IniFiles, System.Hash,
  System.IOUtils, Data.DB, Data.Win.ADODB, Vcl.ExtCtrls, Vcl.Graphics,
  System.Variants, Vcl.Imaging.jpeg, Vcl.Imaging.pngimage;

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
    T_weapon_images: TADOTable;
    DS_T_weapon_images: TDataSource;
    Q_Catalog: TADOQuery;
    DS_Q_Catalog: TDataSource;
    Q_Modifications: TADOQuery;
    DS_Q_Modifications: TDataSource;
    Q_Operators: TADOQuery;
    DS_Q_Operators: TDataSource;
    Q_Images: TADOQuery;
    DS_Q_Images: TDataSource;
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
    Q_Lookup: TADOQuery;
    procedure Q_CatalogAfterScroll(DataSet: TDataSet);
    procedure Q_ManufacturersAfterScroll(DataSet: TDataSet);
  private
    FOnWeaponChanged: TNotifyEvent;
    FLastServerInfo: string;
    FImagesDir: string;
    function EscapeSqlStr(const S: string): string;
    function BuildCatalogWhere(
      const SearchText: string;
      TypeID, CountryID, CaliberID, ActionID, ServiceMode, PhotoMode, YearFrom, YearTo: Integer;
      UseYearFilter: Boolean;
      const SkipField: string = ''): string;
  public
    CurrentUserID: Integer;
    CurrentLogin: string;
    CurrentFullName: string;
    CurrentRoleCode: string;
    CurrentRoleName: string;

    property OnWeaponChanged: TNotifyEvent read FOnWeaponChanged write FOnWeaponChanged;
    property LastServerInfo: string read FLastServerInfo;
    property ImagesDir: string read FImagesDir;

    function IsAdmin: Boolean;
    function CanEdit: Boolean;
    function ConnectFromIni(out ErrMsg: string): Boolean;
    function AuthenticateUser(const ALogin, APassword: string; out ErrMsg: string): Boolean;
    procedure LoginAsGuest;
    procedure OpenAllDataSets;
    procedure ApplyCatalogFilter(
      const SearchText: string;
      TypeID, CountryID, CaliberID, ActionID, ServiceMode, PhotoMode, YearFrom, YearTo: Integer;
      UseYearFilter: Boolean;
      const SortField: string;
      SortAsc: Boolean);
    procedure PopulateCascadingFilter(
      const IdCol, NameCol, SkipField, SearchText: string;
      TypeID, CountryID, CaliberID, ActionID, ServiceMode, PhotoMode, YearFrom, YearTo: Integer;
      UseYearFilter: Boolean;
      TargetStrings: TStrings;
      KeepID: Integer;
      out NewIndex: Integer);
    procedure LoadWeaponDetails(WeaponID: Integer);
    procedure RefreshCharts(FilterTypeID: Integer = 0);
    procedure RefreshUsers;
    procedure RefreshManufacturers;
    function GetCurrentWeaponID: Integer;
    function ResolveImageFullPath(const RelPath: string): string;
    function CopyImageToStorage(const SrcFile: string; WeaponID: Integer): string;
    class procedure LoadFileToImage(const FullPath: string; AImage: TImage);
    class function CreateThumbnailBitmap(const FullPath: string; ThumbW, ThumbH: Integer): TBitmap;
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
  ExeDir, IniPath, CfgImgDir, Candidate1, Candidate2: string;
  Ini: TIniFile;
  Driver, Server, Port, Database, User, Password, ConnStr: string;
  IniExists: Boolean;
begin
  Result := False;
  ErrMsg := '';
  ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  IniPath := ExeDir + 'config.ini';
  IniExists := FileExists(IniPath);

  Ini := TIniFile.Create(IniPath);
  try
    if not IniExists then
    begin
      Ini.WriteString('Database', 'Driver', 'MySQL ODBC 26.7 Unicode Driver');
      Ini.WriteString('Database', 'Server', '127.0.0.1');
      Ini.WriteString('Database', 'Port', '3306');
      Ini.WriteString('Database', 'Database', 'weapons_handbook');
      Ini.WriteString('Database', 'User', 'root');
      Ini.WriteString('Database', 'Password', '');
      Ini.WriteString('Paths', 'ImagesDir', 'Images');
    end;

    Driver := Ini.ReadString('Database', 'Driver', 'MySQL ODBC 26.7 Unicode Driver');
    Server := Ini.ReadString('Database', 'Server', '127.0.0.1');
    Port := Ini.ReadString('Database', 'Port', '3306');
    Database := Ini.ReadString('Database', 'Database', 'weapons_handbook');
    User := Ini.ReadString('Database', 'User', 'root');
    Password := Ini.ReadString('Database', 'Password', '');
    CfgImgDir := Trim(Ini.ReadString('Paths', 'ImagesDir', 'Images'));
  finally
    Ini.Free;
  end;

  if CfgImgDir = '' then
    CfgImgDir := 'Images';
  CfgImgDir := StringReplace(CfgImgDir, '/', '\', [rfReplaceAll]);

  if TPath.IsRelativePath(CfgImgDir) then
  begin
    Candidate1 := ExpandFileName(ExeDir + CfgImgDir);
    Candidate2 := ExpandFileName(ExeDir + '..\..\' + CfgImgDir);
    if DirectoryExists(Candidate1) then
      FImagesDir := IncludeTrailingPathDelimiter(Candidate1)
    else if DirectoryExists(Candidate2) then
      FImagesDir := IncludeTrailingPathDelimiter(Candidate2)
    else
      FImagesDir := IncludeTrailingPathDelimiter(Candidate1);
  end
  else
    FImagesDir := IncludeTrailingPathDelimiter(CfgImgDir);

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

function TDM.ResolveImageFullPath(const RelPath: string): string;
var
  P, CleanName, ExeDir, Cand: string;
begin
  Result := '';
  P := Trim(RelPath);
  if P = '' then
    Exit;
  P := StringReplace(P, '/', '\', [rfReplaceAll]);

  if not TPath.IsRelativePath(P) then
  begin
    Result := P;
    Exit;
  end;

  ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  Cand := ExpandFileName(ExeDir + P);
  if FileExists(Cand) then
  begin
    Result := Cand;
    Exit;
  end;

  CleanName := P;
  if SameText(Copy(CleanName, 1, 7), 'Images\') then
    Delete(CleanName, 1, 7);

  if FImagesDir <> '' then
  begin
    Cand := IncludeTrailingPathDelimiter(FImagesDir) + CleanName;
    if FileExists(Cand) then
    begin
      Result := Cand;
      Exit;
    end;
  end;

  Cand := ExpandFileName(ExeDir + '..\..\' + P);
  if FileExists(Cand) then
  begin
    Result := Cand;
    Exit;
  end;

  if FImagesDir <> '' then
    Result := IncludeTrailingPathDelimiter(FImagesDir) + CleanName
  else
    Result := ExpandFileName(ExeDir + P);
end;

function TDM.CopyImageToStorage(const SrcFile: string; WeaponID: Integer): string;
var
  SrcFull, SrcDir, StorageDir, Ext, NewName: string;
begin
  Result := '';
  if (Trim(SrcFile) = '') or (not FileExists(SrcFile)) then
    Exit;

  StorageDir := FImagesDir;
  if StorageDir = '' then
    StorageDir := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0))) + 'Images\';
  StorageDir := IncludeTrailingPathDelimiter(StorageDir);
  ForceDirectories(StorageDir);

  SrcFull := ExpandFileName(SrcFile);
  SrcDir := IncludeTrailingPathDelimiter(ExtractFilePath(SrcFull));
  if SameText(SrcDir, StorageDir) then
  begin
    Result := 'Images/' + ExtractFileName(SrcFull);
    Exit;
  end;

  Ext := LowerCase(ExtractFileExt(SrcFull));
  if Ext = '' then
    Ext := '.jpg';
  NewName := Format('w%d_%s%s', [WeaponID, FormatDateTime('yyyymmdd_hhnnss_zzz', Now), Ext]);
  TFile.Copy(SrcFull, StorageDir + NewName, True);
  Result := 'Images/' + NewName;
end;

class procedure TDM.LoadFileToImage(const FullPath: string; AImage: TImage);
var
  WIC: TWICImage;
begin
  AImage.Picture.Assign(nil);
  if (Trim(FullPath) = '') or (not FileExists(FullPath)) then
    Exit;

  WIC := TWICImage.Create;
  try
    try
      WIC.LoadFromFile(FullPath);
      AImage.Picture.Assign(WIC);
    except
      AImage.Picture.Assign(nil);
    end;
  finally
    WIC.Free;
  end;
end;

class function TDM.CreateThumbnailBitmap(const FullPath: string; ThumbW, ThumbH: Integer): TBitmap;
var
  WIC: TWICImage;
  SrcBmp: TBitmap;
  Loaded: Boolean;
  MaxW, MaxH, DW, DH, DX, DY, OldMode: Integer;
  Scale: Double;
  Txt: string;
  TW, TH: Integer;
  Pt: TPoint;
begin
  Result := TBitmap.Create;
  Result.PixelFormat := pf24bit;
  Result.SetSize(ThumbW, ThumbH);

  Result.Canvas.Brush.Color := clWhite;
  Result.Canvas.FillRect(Rect(0, 0, ThumbW, ThumbH));

  Loaded := False;
  if (Trim(FullPath) <> '') and FileExists(FullPath) then
  begin
    WIC := TWICImage.Create;
    try
      try
        WIC.LoadFromFile(FullPath);
        if (WIC.Width > 0) and (WIC.Height > 0) then
        begin
          SrcBmp := TBitmap.Create;
          try
            SrcBmp.PixelFormat := pf24bit;
            SrcBmp.SetSize(WIC.Width, WIC.Height);
            SrcBmp.Canvas.Brush.Color := clWhite;
            SrcBmp.Canvas.FillRect(Rect(0, 0, WIC.Width, WIC.Height));
            SrcBmp.Canvas.Draw(0, 0, WIC);

            MaxW := ThumbW - 8;
            MaxH := ThumbH - 8;
            Scale := MaxW / WIC.Width;
            if (MaxH / WIC.Height) < Scale then
              Scale := MaxH / WIC.Height;

            DW := Round(WIC.Width * Scale);
            DH := Round(WIC.Height * Scale);
            if DW < 1 then DW := 1;
            if DH < 1 then DH := 1;
            DX := (ThumbW - DW) div 2;
            DY := (ThumbH - DH) div 2;

            OldMode := SetStretchBltMode(Result.Canvas.Handle, HALFTONE);
            SetBrushOrgEx(Result.Canvas.Handle, 0, 0, @Pt);
            StretchBlt(
              Result.Canvas.Handle, DX, DY, DW, DH,
              SrcBmp.Canvas.Handle, 0, 0, SrcBmp.Width, SrcBmp.Height,
              SRCCOPY);
            SetStretchBltMode(Result.Canvas.Handle, OldMode);
            Loaded := True;
          finally
            SrcBmp.Free;
          end;
        end;
      except
        Loaded := False;
      end;
    finally
      WIC.Free;
    end;
  end;

  if not Loaded then
  begin
    Result.Canvas.Brush.Color := $00F7F5F4;
    Result.Canvas.FillRect(Rect(0, 0, ThumbW, ThumbH));
    Result.Canvas.Pen.Color := $00DDD6CE;
    Result.Canvas.Brush.Style := bsClear;
    Result.Canvas.Rectangle(ThumbW div 2 - 18, ThumbH div 2 - 20, ThumbW div 2 + 18, ThumbH div 2 + 4);
    Result.Canvas.Ellipse(ThumbW div 2 - 6, ThumbH div 2 - 14, ThumbW div 2 + 6, ThumbH div 2 - 2);
    Result.Canvas.Brush.Style := bsSolid;
    Result.Canvas.Font.Name := 'Segoe UI';
    Result.Canvas.Font.Size := 8;
    Result.Canvas.Font.Color := $00948A80;
    Txt := 'Нет фото';
    TW := Result.Canvas.TextWidth(Txt);
    TH := Result.Canvas.TextHeight(Txt);
    Result.Canvas.TextOut((ThumbW - TW) div 2, ThumbH div 2 + 10 - (TH div 6), Txt);
  end;

  Result.Canvas.Pen.Color := $00E5DCD6;
  Result.Canvas.Brush.Style := bsClear;
  Result.Canvas.Rectangle(0, 0, ThumbW, ThumbH);
  Result.Canvas.Brush.Style := bsSolid;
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
  T_weapon_images.Close; T_weapon_images.Open;
  T_modifications.Close; T_modifications.Open;
  T_weapon_operators.Close; T_weapon_operators.Open;
  T_roles.Close; T_roles.Open;
  T_users.Close; T_users.Open;

  RefreshManufacturers;
  RefreshUsers;
  ApplyCatalogFilter('', 0, 0, 0, 0, 0, 0, 1850, 2030, False, 'wName', True);
end;

function TDM.BuildCatalogWhere(
  const SearchText: string;
  TypeID, CountryID, CaliberID, ActionID, ServiceMode, PhotoMode, YearFrom, YearTo: Integer;
  UseYearFilter: Boolean;
  const SkipField: string): string;
var
  SearchEsc: string;
begin
  Result := ' WHERE 1=1';

  if Trim(SearchText) <> '' then
  begin
    SearchEsc := '%' + EscapeSqlStr(Trim(SearchText)) + '%';
    Result := Result +
      ' AND (wName LIKE ''' + SearchEsc + '''' +
      ' OR IFNULL(wIndex, '''') LIKE ''' + SearchEsc + '''' +
      ' OR mName LIKE ''' + SearchEsc + '''' +
      ' OR calName LIKE ''' + SearchEsc + '''' +
      ' OR IFNULL(wDescription, '''') LIKE ''' + SearchEsc + ''')';
  end;

  if (TypeID > 0) and (not SameText(SkipField, 'type')) then
    Result := Result + ' AND IDwt = ' + IntToStr(TypeID);
  if (CountryID > 0) and (not SameText(SkipField, 'country')) then
    Result := Result + ' AND IDcountry = ' + IntToStr(CountryID);
  if (CaliberID > 0) and (not SameText(SkipField, 'caliber')) then
    Result := Result + ' AND IDcaliber = ' + IntToStr(CaliberID);
  if (ActionID > 0) and (not SameText(SkipField, 'action')) then
    Result := Result + ' AND IDaction = ' + IntToStr(ActionID);

  if ServiceMode = 1 then
    Result := Result + ' AND wInService = 1'
  else if ServiceMode = 2 then
    Result := Result + ' AND wInService = 0';

  if PhotoMode = 1 then
    Result := Result + ' AND imgCount > 0'
  else if PhotoMode = 2 then
    Result := Result + ' AND imgCount = 0';

  if UseYearFilter then
    Result := Result + Format(' AND wYear BETWEEN %d AND %d', [YearFrom, YearTo]);
end;

procedure TDM.ApplyCatalogFilter(
  const SearchText: string;
  TypeID, CountryID, CaliberID, ActionID, ServiceMode, PhotoMode, YearFrom, YearTo: Integer;
  UseYearFilter: Boolean;
  const SortField: string;
  SortAsc: Boolean);
var
  SQLStr, WhereStr, SafeOrder, DirStr: string;
begin
  WhereStr := BuildCatalogWhere(SearchText, TypeID, CountryID, CaliberID, ActionID,
    ServiceMode, PhotoMode, YearFrom, YearTo, UseYearFilter, '');

  SafeOrder := 'wName';
  if (SortField = 'wName') or (SortField = 'wIndex') or (SortField = 'wtName') or
     (SortField = 'mName') or (SortField = 'cName') or (SortField = 'calName') or
     (SortField = 'aName') or (SortField = 'wYear') or (SortField = 'wWeightKg') or
     (SortField = 'wLengthMm') or (SortField = 'wBarrelMm') or (SortField = 'wRangeM') or
     (SortField = 'wFireRate') or (SortField = 'wMagCapacity') or (SortField = 'wServiceText') or
     (SortField = 'imgCount') then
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

procedure TDM.PopulateCascadingFilter(
  const IdCol, NameCol, SkipField, SearchText: string;
  TypeID, CountryID, CaliberID, ActionID, ServiceMode, PhotoMode, YearFrom, YearTo: Integer;
  UseYearFilter: Boolean;
  TargetStrings: TStrings;
  KeepID: Integer;
  out NewIndex: Integer);
var
  WhereStr: string;
  Idx, RecID: Integer;
begin
  NewIndex := 0;
  WhereStr := BuildCatalogWhere(SearchText, TypeID, CountryID, CaliberID, ActionID,
    ServiceMode, PhotoMode, YearFrom, YearTo, UseYearFilter, SkipField);

  TargetStrings.BeginUpdate;
  try
    TargetStrings.Clear;
    TargetStrings.AddObject('Все', TObject(0));

    Q_Lookup.Close;
    Q_Lookup.SQL.Text :=
      'SELECT DISTINCT ' + IdCol + ', ' + NameCol +
      ' FROM view_weapons_catalog' + WhereStr +
      ' ORDER BY ' + NameCol + ' ASC';
    Q_Lookup.Open;
    try
      while not Q_Lookup.Eof do
      begin
        RecID := Q_Lookup.FieldByName(IdCol).AsInteger;
        Idx := TargetStrings.AddObject(
          Q_Lookup.FieldByName(NameCol).AsString,
          TObject(NativeInt(RecID)));
        if RecID = KeepID then
          NewIndex := Idx;
        Q_Lookup.Next;
      end;
    finally
      Q_Lookup.Close;
    end;
  finally
    TargetStrings.EndUpdate;
  end;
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
  Q_Images.Close;
  Q_Images.SQL.Text :=
    'SELECT IDimg, IDweapon, imgFilePath, imgCaption, imgSortOrder, imgIsPrimary ' +
    'FROM weapon_images WHERE IDweapon = ' + IntToStr(WeaponID) +
    ' ORDER BY imgIsPrimary DESC, imgSortOrder ASC, IDimg ASC';
  Q_Images.Open;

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

end.

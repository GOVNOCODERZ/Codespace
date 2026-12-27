unit ReportUnit;

interface

procedure ShowCatalogReport;
procedure ShowWeaponPassportReport(WeaponID: Integer);
procedure ShowManufacturersReport;
procedure ShowCompareReport(WeaponID1, WeaponID2: Integer);

implementation

uses
  Winapi.Windows, Winapi.ShellAPI, System.SysUtils, System.Classes,
  System.IOUtils, System.NetEncoding, System.UITypes, Data.DB, Vcl.Dialogs, DMUnit;

function HtmlEscape(const S: string): string;
begin
  Result := StringReplace(S, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
end;

function FileToDataUri(const FullPath: string): string;
var
  Bytes: TBytes;
  Mime: string;
begin
  Result := '';
  if (Trim(FullPath) = '') or (not TFile.Exists(FullPath)) then Exit;
  try
    Bytes := TFile.ReadAllBytes(FullPath);
  except
    Exit;
  end;
  if Length(Bytes) < 8 then Exit;
  if (Bytes[0] = $89) and (Bytes[1] = $50) then
    Mime := 'image/png'
  else if (Bytes[0] = $42) and (Bytes[1] = $4D) then
    Mime := 'image/bmp'
  else if (Bytes[0] = $52) and (Bytes[1] = $49) and (Bytes[2] = $46) and (Bytes[3] = $46) then
    Mime := 'image/webp'
  else
    Mime := 'image/jpeg';
  Result := 'data:' + Mime + ';base64,' + TNetEncoding.Base64.EncodeBytesToString(Bytes);
end;

procedure SaveAndOpenHtml(const FileName, Title, BodyHtml, ExtraCss: string);
var
  SL: TStringList;
  FullPath: string;
begin
  FullPath := TPath.Combine(TPath.GetTempPath, FileName);
  SL := TStringList.Create;
  try
    SL.Add('<!DOCTYPE html>');
    SL.Add('<html lang="ru">');
    SL.Add('<head>');
    SL.Add('  <meta charset="utf-8">');
    SL.Add('  <title>' + HtmlEscape(Title) + '</title>');
    SL.Add('  <style>');
    SL.Add('    body { font-family: "Segoe UI", Arial, sans-serif; margin: 24px; color: #222; font-size: 13px; }');
    SL.Add('    h1 { text-align: center; font-size: 20px; margin-bottom: 6px; }');
    SL.Add('    h2 { font-size: 15px; margin-top: 18px; margin-bottom: 8px; border-bottom: 1px solid #bbb; padding-bottom: 3px; }');
    SL.Add('    .meta { text-align: center; color: #555; font-size: 12px; margin-bottom: 16px; }');
    SL.Add('    table { width: 100%; border-collapse: collapse; margin-bottom: 14px; }');
    SL.Add('    th, td { border: 1px solid #888; padding: 5px 8px; text-align: left; vertical-align: top; }');
    SL.Add('    th { background: #e9ecef; font-weight: 600; }');
    SL.Add('    .num { text-align: right; white-space: nowrap; }');
    SL.Add('    .better { background: #e6f9e6; font-weight: 600; }');
    SL.Add('    .summary { font-weight: 600; background: #f8f9fa; }');
    SL.Add('    .gallery { display: flex; flex-wrap: wrap; gap: 12px; justify-content: center; margin-bottom: 14px; }');
    SL.Add('    .gallery figure { margin: 0; border: 1px solid #ccc; padding: 6px; background: #fff; text-align: center; max-width: 300px; }');
    SL.Add('    .gallery img { max-width: 286px; max-height: 190px; display: block; margin: 0 auto; }');
    SL.Add('    .gallery figcaption { margin-top: 5px; font-size: 11px; color: #555; }');
    SL.Add('    @media print { body { margin: 10mm; } }');
    SL.Add(ExtraCss);
    SL.Add('  </style>');
    SL.Add('</head>');
    SL.Add('<body>');
    SL.Add(BodyHtml);
    SL.Add('  <div class="meta">Сформировано: ' +
      FormatDateTime('dd.mm.yyyy hh:nn:ss', Now) +
      ' | Пользователь: ' + HtmlEscape(DM.CurrentFullName) +
      ' (' + HtmlEscape(DM.CurrentRoleName) + ')</div>');
    SL.Add('</body>');
    SL.Add('</html>');
    SL.SaveToFile(FullPath, TEncoding.UTF8);
  finally
    SL.Free;
  end;
  ShellExecute(0, 'open', PChar(FullPath), nil, nil, SW_SHOWNORMAL);
end;

procedure ShowCatalogReport;
var
  SB: TStringBuilder;
  DS: TDataSet;
  BM: TBookmark;
  Cnt: Integer;
  SumWeight, SumRange: Double;
begin
  DS := DM.Q_Catalog;
  if (not DS.Active) or DS.IsEmpty then
  begin
    MessageDlg('Нет данных в текущем представлении каталога.', mtInformation, [mbOK], 0);
    Exit;
  end;

  SB := TStringBuilder.Create;
  try
    SB.AppendLine('<h1>Справочный каталог стрелкового оружия</h1>');
    SB.AppendLine('<table>');
    SB.AppendLine('  <thead><tr>' +
      '<th>№</th><th>Наименование</th><th>Тип</th><th>Производитель</th>' +
      '<th>Страна</th><th>Калибр</th><th class="num">Год</th>' +
      '<th class="num">Масса, кг</th><th class="num">Дальность, м</th><th>Статус</th>' +
      '</tr></thead><tbody>');

    Cnt := 0;
    SumWeight := 0;
    SumRange := 0;
    DS.DisableControls;
    BM := DS.GetBookmark;
    try
      DS.First;
      while not DS.Eof do
      begin
        Inc(Cnt);
        SumWeight := SumWeight + DS.FieldByName('wWeightKg').AsFloat;
        SumRange := SumRange + DS.FieldByName('wRangeM').AsFloat;
        SB.AppendLine('    <tr>');
        SB.AppendLine('      <td class="num">' + IntToStr(Cnt) + '</td>');
        SB.AppendLine('      <td>' + HtmlEscape(DS.FieldByName('wName').AsString) + '</td>');
        SB.AppendLine('      <td>' + HtmlEscape(DS.FieldByName('wtName').AsString) + '</td>');
        SB.AppendLine('      <td>' + HtmlEscape(DS.FieldByName('mName').AsString) + '</td>');
        SB.AppendLine('      <td>' + HtmlEscape(DS.FieldByName('cName').AsString) + '</td>');
        SB.AppendLine('      <td>' + HtmlEscape(DS.FieldByName('calName').AsString) + '</td>');
        SB.AppendLine('      <td class="num">' + DS.FieldByName('wYear').AsString + '</td>');
        SB.AppendLine('      <td class="num">' + FormatFloat('0.00', DS.FieldByName('wWeightKg').AsFloat) + '</td>');
        SB.AppendLine('      <td class="num">' + DS.FieldByName('wRangeM').AsString + '</td>');
        SB.AppendLine('      <td>' + HtmlEscape(DS.FieldByName('wServiceText').AsString) + '</td>');
        SB.AppendLine('    </tr>');
        DS.Next;
      end;
    finally
      if DS.BookmarkValid(BM) then
        DS.GotoBookmark(BM);
      DS.FreeBookmark(BM);
      DS.EnableControls;
    end;

    if Cnt > 0 then
    begin
      SB.AppendLine('    <tr class="summary">');
      SB.AppendLine('      <td colspan="7">Итого по выборке (образцов: ' + IntToStr(Cnt) + '), средние показатели:</td>');
      SB.AppendLine('      <td class="num">' + FormatFloat('0.00', SumWeight / Cnt) + '</td>');
      SB.AppendLine('      <td class="num">' + FormatFloat('0', SumRange / Cnt) + '</td>');
      SB.AppendLine('      <td></td>');
      SB.AppendLine('    </tr>');
    end;
    SB.AppendLine('  </tbody></table>');

    SaveAndOpenHtml('report_weapons_catalog.html', 'Каталог стрелкового оружия', SB.ToString, '');
  finally
    SB.Free;
  end;
end;

procedure ShowWeaponPassportReport(WeaponID: Integer);
var
  SB: TStringBuilder;
  ImgUri, ImgPath, ImgCap: string;
  HasAnyImg: Boolean;
begin
  DM.Q_Exec.Close;
  DM.Q_Exec.SQL.Text := 'SELECT * FROM view_weapons_catalog WHERE IDweapon = ' + IntToStr(WeaponID);
  DM.Q_Exec.Open;
  if DM.Q_Exec.IsEmpty then
  begin
    DM.Q_Exec.Close;
    Exit;
  end;

  SB := TStringBuilder.Create;
  try
    SB.AppendLine('<h1>Паспорт образца стрелкового оружия</h1>');
    SB.AppendLine('<h2>' + HtmlEscape(DM.Q_Exec.FieldByName('wName').AsString) + '</h2>');

    SB.AppendLine('<table><tbody>');
    SB.AppendLine('<tr><th style="width:35%;">Индекс / обозначение</th><td>' + HtmlEscape(DM.Q_Exec.FieldByName('wIndex').AsString) + '</td></tr>');
    SB.AppendLine('<tr><th>Тип оружия</th><td>' + HtmlEscape(DM.Q_Exec.FieldByName('wtName').AsString) + '</td></tr>');
    SB.AppendLine('<tr><th>Производитель</th><td>' + HtmlEscape(DM.Q_Exec.FieldByName('mName').AsString) + ' (' + HtmlEscape(DM.Q_Exec.FieldByName('cName').AsString) + ')</td></tr>');
    SB.AppendLine('<tr><th>Калибр</th><td>' + HtmlEscape(DM.Q_Exec.FieldByName('calName').AsString) + ' (' + HtmlEscape(DM.Q_Exec.FieldByName('calCategory').AsString) + ')</td></tr>');
    SB.AppendLine('<tr><th>Принцип автоматики</th><td>' + HtmlEscape(DM.Q_Exec.FieldByName('aName').AsString) + '</td></tr>');
    SB.AppendLine('<tr><th>Год разработки / принятия</th><td>' + DM.Q_Exec.FieldByName('wYear').AsString + '</td></tr>');
    SB.AppendLine('<tr><th>Масса без патронов</th><td>' + FormatFloat('0.##', DM.Q_Exec.FieldByName('wWeightKg').AsFloat) + ' кг</td></tr>');
    SB.AppendLine('<tr><th>Общая длина / длина ствола</th><td>' + DM.Q_Exec.FieldByName('wLengthMm').AsString + ' мм / ' + DM.Q_Exec.FieldByName('wBarrelMm').AsString + ' мм</td></tr>');
    SB.AppendLine('<tr><th>Прицельная дальность</th><td>' + DM.Q_Exec.FieldByName('wRangeM').AsString + ' м</td></tr>');
    SB.AppendLine('<tr><th>Темп стрельбы</th><td>' + DM.Q_Exec.FieldByName('wFireRate').AsString + ' выстр/мин</td></tr>');
    SB.AppendLine('<tr><th>Ёмкость магазина / ленты</th><td>' + DM.Q_Exec.FieldByName('wMagCapacity').AsString + ' патронов</td></tr>');
    SB.AppendLine('<tr><th>Статус</th><td>' + HtmlEscape(DM.Q_Exec.FieldByName('wServiceText').AsString) + '</td></tr>');
    SB.AppendLine('<tr><th>Описание</th><td>' + HtmlEscape(DM.Q_Exec.FieldByName('wDescription').AsString) + '</td></tr>');
    SB.AppendLine('</tbody></table>');
    DM.Q_Exec.Close;

    // Галерея изображений
    DM.Q_Exec.SQL.Text :=
      'SELECT imgFilePath, imgCaption, imgIsPrimary FROM weapon_images ' +
      'WHERE IDweapon = ' + IntToStr(WeaponID) +
      ' ORDER BY imgIsPrimary DESC, imgSortOrder ASC, IDimg ASC';
    DM.Q_Exec.Open;
    HasAnyImg := False;
    if not DM.Q_Exec.IsEmpty then
    begin
      SB.AppendLine('<h2>Изображения</h2>');
      SB.AppendLine('<div class="gallery">');
      while not DM.Q_Exec.Eof do
      begin
        ImgPath := DM.ResolveImageFullPath(DM.Q_Exec.FieldByName('imgFilePath').AsString);
        ImgCap := DM.Q_Exec.FieldByName('imgCaption').AsString;
        ImgUri := FileToDataUri(ImgPath);
        if ImgUri <> '' then
        begin
          HasAnyImg := True;
          SB.AppendLine('<figure><img src="' + ImgUri + '" alt="' + HtmlEscape(ImgCap) + '">');
          if ImgCap <> '' then
            SB.AppendLine('<figcaption>' + HtmlEscape(ImgCap) + '</figcaption>');
          SB.AppendLine('</figure>');
        end;
        DM.Q_Exec.Next;
      end;
      SB.AppendLine('</div>');
      if not HasAnyImg then
        SB.AppendLine('<p>Файлы изображений не найдены на диске.</p>');
    end;
    DM.Q_Exec.Close;

    // Модификации
    DM.Q_Exec.SQL.Text := 'SELECT modName, modYear, modChanges FROM modifications WHERE IDweapon = ' + IntToStr(WeaponID) + ' ORDER BY modYear ASC';
    DM.Q_Exec.Open;
    SB.AppendLine('<h2>Модификации</h2>');
    if DM.Q_Exec.IsEmpty then
      SB.AppendLine('<p>Зарегистрированные модификации отсутствуют.</p>')
    else
    begin
      SB.AppendLine('<table><thead><tr><th>Модификация</th><th class="num">Год</th><th>Основные отличия</th></tr></thead><tbody>');
      while not DM.Q_Exec.Eof do
      begin
        SB.AppendLine('<tr><td>' + HtmlEscape(DM.Q_Exec.FieldByName('modName').AsString) + '</td>' +
          '<td class="num">' + DM.Q_Exec.FieldByName('modYear').AsString + '</td>' +
          '<td>' + HtmlEscape(DM.Q_Exec.FieldByName('modChanges').AsString) + '</td></tr>');
        DM.Q_Exec.Next;
      end;
      SB.AppendLine('</tbody></table>');
    end;
    DM.Q_Exec.Close;

    // Страны-эксплуатанты
    DM.Q_Exec.SQL.Text := 'SELECT cName, cCode, opStartYear, opEndYear, opStatus FROM view_weapon_operators WHERE IDweapon = ' + IntToStr(WeaponID) + ' ORDER BY opStartYear ASC';
    DM.Q_Exec.Open;
    SB.AppendLine('<h2>Страны-эксплуатанты</h2>');
    if DM.Q_Exec.IsEmpty then
      SB.AppendLine('<p>Сведения об эксплуатантах отсутствуют.</p>')
    else
    begin
      SB.AppendLine('<table><thead><tr><th>Страна</th><th>Код</th><th class="num">С года</th><th class="num">По год</th><th>Статус</th></tr></thead><tbody>');
      while not DM.Q_Exec.Eof do
      begin
        SB.AppendLine('<tr><td>' + HtmlEscape(DM.Q_Exec.FieldByName('cName').AsString) + '</td>' +
          '<td>' + HtmlEscape(DM.Q_Exec.FieldByName('cCode').AsString) + '</td>' +
          '<td class="num">' + DM.Q_Exec.FieldByName('opStartYear').AsString + '</td>' +
          '<td class="num">' + HtmlEscape(DM.Q_Exec.FieldByName('opEndYear').AsString) + '</td>' +
          '<td>' + HtmlEscape(DM.Q_Exec.FieldByName('opStatus').AsString) + '</td></tr>');
        DM.Q_Exec.Next;
      end;
      SB.AppendLine('</tbody></table>');
    end;
    DM.Q_Exec.Close;

    SaveAndOpenHtml('report_weapon_passport.html', 'Паспорт образца оружия', SB.ToString, '');
  finally
    SB.Free;
  end;
end;

procedure ShowManufacturersReport;
var
  SB: TStringBuilder;
  TotalWeapons: Integer;
begin
  DM.Q_ReportMfg.Close;
  DM.Q_ReportMfg.Open;
  SB := TStringBuilder.Create;
  try
    SB.AppendLine('<h1>Сводный аналитический отчёт по производителям оружия</h1>');
    SB.AppendLine('<table>');
    SB.AppendLine('  <thead><tr>' +
      '<th>Производитель</th><th>Страна</th><th class="num">Год осн.</th>' +
      '<th class="num">Образцов</th><th class="num">Ср. масса, кг</th>' +
      '<th class="num">Ср. дальность, м</th><th class="num">Годы моделей</th>' +
      '</tr></thead><tbody>');

    TotalWeapons := 0;
    DM.Q_ReportMfg.First;
    while not DM.Q_ReportMfg.Eof do
    begin
      TotalWeapons := TotalWeapons + DM.Q_ReportMfg.FieldByName('weaponCount').AsInteger;
      SB.AppendLine('    <tr>');
      SB.AppendLine('      <td>' + HtmlEscape(DM.Q_ReportMfg.FieldByName('mName').AsString) + '</td>');
      SB.AppendLine('      <td>' + HtmlEscape(DM.Q_ReportMfg.FieldByName('cName').AsString) + '</td>');
      SB.AppendLine('      <td class="num">' + DM.Q_ReportMfg.FieldByName('mFoundedYear').AsString + '</td>');
      SB.AppendLine('      <td class="num">' + DM.Q_ReportMfg.FieldByName('weaponCount').AsString + '</td>');
      SB.AppendLine('      <td class="num">' + HtmlEscape(DM.Q_ReportMfg.FieldByName('avgWeightKg').AsString) + '</td>');
      SB.AppendLine('      <td class="num">' + HtmlEscape(DM.Q_ReportMfg.FieldByName('avgRangeM').AsString) + '</td>');
      if not DM.Q_ReportMfg.FieldByName('minYear').IsNull then
        SB.AppendLine('      <td class="num">' + DM.Q_ReportMfg.FieldByName('minYear').AsString + '–' +
          DM.Q_ReportMfg.FieldByName('maxYear').AsString + '</td>')
      else
        SB.AppendLine('      <td class="num">—</td>');
      SB.AppendLine('    </tr>');
      DM.Q_ReportMfg.Next;
    end;

    SB.AppendLine('    <tr class="summary"><td colspan="3">Всего производителей: ' +
      IntToStr(DM.Q_ReportMfg.RecordCount) + '</td><td class="num">' +
      IntToStr(TotalWeapons) + '</td><td colspan="3"></td></tr>');
    SB.AppendLine('  </tbody></table>');

    SaveAndOpenHtml('report_manufacturers.html', 'Сводка по производителям', SB.ToString, '');
  finally
    SB.Free;
  end;
end;

procedure ShowCompareReport(WeaponID1, WeaponID2: Integer);
type
  TRec = record
    Name, WType, Mfg, Country, Caliber, Action, Status: string;
    Year, LenMm, BarrelMm, RangeM, FireRate, MagCap: Integer;
    WeightKg: Double;
  end;

  function Fetch(WID: Integer): TRec;
  begin
    DM.Q_Exec.Close;
    DM.Q_Exec.SQL.Text := 'SELECT * FROM view_weapons_catalog WHERE IDweapon = ' + IntToStr(WID);
    DM.Q_Exec.Open;
    Result.Name := DM.Q_Exec.FieldByName('wName').AsString;
    Result.WType := DM.Q_Exec.FieldByName('wtName').AsString;
    Result.Mfg := DM.Q_Exec.FieldByName('mName').AsString;
    Result.Country := DM.Q_Exec.FieldByName('cName').AsString;
    Result.Caliber := DM.Q_Exec.FieldByName('calName').AsString;
    Result.Action := DM.Q_Exec.FieldByName('aName').AsString;
    Result.Year := DM.Q_Exec.FieldByName('wYear').AsInteger;
    Result.WeightKg := DM.Q_Exec.FieldByName('wWeightKg').AsFloat;
    Result.LenMm := DM.Q_Exec.FieldByName('wLengthMm').AsInteger;
    Result.BarrelMm := DM.Q_Exec.FieldByName('wBarrelMm').AsInteger;
    Result.RangeM := DM.Q_Exec.FieldByName('wRangeM').AsInteger;
    Result.FireRate := DM.Q_Exec.FieldByName('wFireRate').AsInteger;
    Result.MagCap := DM.Q_Exec.FieldByName('wMagCapacity').AsInteger;
    Result.Status := DM.Q_Exec.FieldByName('wServiceText').AsString;
    DM.Q_Exec.Close;
  end;

  procedure AddRow(SB: TStringBuilder; const LabelTxt, V1, V2: string; WinCol: Integer = 0);
  var
    C1, C2: string;
  begin
    if WinCol = 1 then C1 := ' class="better"' else C1 := '';
    if WinCol = 2 then C2 := ' class="better"' else C2 := '';
    SB.AppendLine('<tr><th>' + HtmlEscape(LabelTxt) + '</th><td' + C1 + '>' +
      HtmlEscape(V1) + '</td><td' + C2 + '>' + HtmlEscape(V2) + '</td></tr>');
  end;

var
  R1, R2: TRec;
  SB: TStringBuilder;
  WWeight, WRange, WRate, WMag: Integer;
begin
  R1 := Fetch(WeaponID1);
  R2 := Fetch(WeaponID2);

  WWeight := 0;
  if R1.WeightKg < R2.WeightKg then WWeight := 1 else if R2.WeightKg < R1.WeightKg then WWeight := 2;
  WRange := 0;
  if R1.RangeM > R2.RangeM then WRange := 1 else if R2.RangeM > R1.RangeM then WRange := 2;
  WRate := 0;
  if R1.FireRate > R2.FireRate then WRate := 1 else if R2.FireRate > R1.FireRate then WRate := 2;
  WMag := 0;
  if R1.MagCap > R2.MagCap then WMag := 1 else if R2.MagCap > R1.MagCap then WMag := 2;

  SB := TStringBuilder.Create;
  try
    SB.AppendLine('<h1>Сравнительная ведомость тактико-технических характеристик</h1>');
    SB.AppendLine('<table>');
    SB.AppendLine('<thead><tr><th style="width:30%;">Характеристика</th><th style="width:35%;">' +
      HtmlEscape(R1.Name) + '</th><th style="width:35%;">' + HtmlEscape(R2.Name) + '</th></tr></thead><tbody>');
    AddRow(SB, 'Тип оружия', R1.WType, R2.WType);
    AddRow(SB, 'Производитель', R1.Mfg, R2.Mfg);
    AddRow(SB, 'Страна', R1.Country, R2.Country);
    AddRow(SB, 'Калибр', R1.Caliber, R2.Caliber);
    AddRow(SB, 'Принцип автоматики', R1.Action, R2.Action);
    AddRow(SB, 'Год разработки', IntToStr(R1.Year), IntToStr(R2.Year));
    AddRow(SB, 'Масса, кг', FormatFloat('0.##', R1.WeightKg), FormatFloat('0.##', R2.WeightKg), WWeight);
    AddRow(SB, 'Общая длина, мм', IntToStr(R1.LenMm), IntToStr(R2.LenMm));
    AddRow(SB, 'Длина ствола, мм', IntToStr(R1.BarrelMm), IntToStr(R2.BarrelMm));
    AddRow(SB, 'Прицельная дальность, м', IntToStr(R1.RangeM), IntToStr(R2.RangeM), WRange);
    AddRow(SB, 'Темп стрельбы, выстр/мин', IntToStr(R1.FireRate), IntToStr(R2.FireRate), WRate);
    AddRow(SB, 'Ёмкость магазина, патр.', IntToStr(R1.MagCap), IntToStr(R2.MagCap), WMag);
    AddRow(SB, 'Статус', R1.Status, R2.Status);
    SB.AppendLine('</tbody></table>');

    SaveAndOpenHtml('report_compare_weapons.html', 'Сравнительная ведомость', SB.ToString, '');
  finally
    SB.Free;
  end;
end;

end.

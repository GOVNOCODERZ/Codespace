unit Unit7;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.ShellAPI, System.SysUtils, System.Variants,
  System.Classes, System.IOUtils, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB;

type
  TForm7 = class(TForm)
  private
    function HtmlEscape(const S: string): string;
    procedure SaveAndOpenHtml(const FileName, Title, BodyHtml, ExtraCss: string);
  public
    procedure ShowGoodsReport;
    procedure ShowLabelsReport;
    procedure ShowOperationsReport;
    procedure ShowStorageReport;
  end;

var
  Form7: TForm7;

implementation

{$R *.dfm}

uses Unit2;

function TForm7.HtmlEscape(const S: string): string;
begin
  Result := StringReplace(S, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
end;

procedure TForm7.SaveAndOpenHtml(const FileName, Title, BodyHtml, ExtraCss: string);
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
    SL.Add('    body { font-family: "Segoe UI", Arial, sans-serif; margin: 24px; color: #222; }');
    SL.Add('    h1 { text-align: center; font-size: 22px; margin-bottom: 18px; }');
    SL.Add('    table { width: 100%; border-collapse: collapse; margin-bottom: 16px; }');
    SL.Add('    th, td { border: 1px solid #888; padding: 6px 10px; text-align: left; }');
    SL.Add('    th { background: #e9ecef; font-weight: 600; }');
    SL.Add('    .num { text-align: right; white-space: nowrap; }');
    SL.Add('    @media print { body { margin: 10mm; } .no-print { display: none; } }');
    SL.Add(ExtraCss);
    SL.Add('  </style>');
    SL.Add('</head>');
    SL.Add('<body>');
    SL.Add(BodyHtml);
    SL.Add('</body>');
    SL.Add('</html>');
    SL.SaveToFile(FullPath, TEncoding.UTF8);
  finally
    SL.Free;
  end;
  ShellExecute(0, 'open', PChar(FullPath), nil, nil, SW_SHOWNORMAL);
end;

procedure TForm7.ShowGoodsReport;
var
  SB: TStringBuilder;
  DS: TDataSet;
  BM: TBookmark;
begin
  DS := DataModule2.Q_v_goods_catalog;
  SB := TStringBuilder.Create;
  try
    SB.AppendLine('<h1>Список товаров</h1>');
    SB.AppendLine('<table>');
    SB.AppendLine('  <thead><tr><th>Название</th><th>Тип товара</th><th class="num">Стоимость</th></tr></thead>');
    SB.AppendLine('  <tbody>');

    DS.DisableControls;
    BM := DS.GetBookmark;
    try
      DS.First;
      while not DS.Eof do
      begin
        SB.AppendLine('    <tr>');
        SB.AppendLine('      <td>' + HtmlEscape(DS.FieldByName('gcName').AsString) + '</td>');
        SB.AppendLine('      <td>' + HtmlEscape(DS.FieldByName('tgName').AsString) + '</td>');
        SB.AppendLine('      <td class="num">' + HtmlEscape(DS.FieldByName('gcCost').DisplayText) + '</td>');
        SB.AppendLine('    </tr>');
        DS.Next;
      end;
    finally
      if DS.BookmarkValid(BM) then
        DS.GotoBookmark(BM);
      DS.FreeBookmark(BM);
      DS.EnableControls;
    end;

    SB.AppendLine('  </tbody>');
    SB.AppendLine('</table>');
    SaveAndOpenHtml('report_goods.html', 'Список товаров', SB.ToString, '');
  finally
    SB.Free;
  end;
end;

procedure TForm7.ShowLabelsReport;
var
  SB: TStringBuilder;
  DS: TDataSet;
  BM: TBookmark;
  Css: string;
begin
  Css :=
    '    .labels-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }' + sLineBreak +
    '    .label-card { border: 1px solid #555; padding: 10px 12px; display: flex; flex-direction: column; justify-content: space-between; break-inside: avoid; }' + sLineBreak +
    '    .label-row { margin-bottom: 6px; font-size: 13px; }' + sLineBreak +
    '    .label-title { font-weight: 700; display: inline-block; min-width: 82px; }' + sLineBreak +
    '    .label-cost { border-top: 1px solid #999; padding-top: 6px; margin-top: 8px; font-weight: 700; font-size: 14px; }';

  DS := DataModule2.Q_v_goods_catalog;
  SB := TStringBuilder.Create;
  try
    SB.AppendLine('<h1>Этикетки товаров</h1>');
    SB.AppendLine('<div class="labels-grid">');

    DS.DisableControls;
    BM := DS.GetBookmark;
    try
      DS.First;
      while not DS.Eof do
      begin
        SB.AppendLine('  <div class="label-card">');
        SB.AppendLine('    <div>');
        SB.AppendLine('      <div class="label-row"><span class="label-title">Артикул:</span> ' + HtmlEscape(DS.FieldByName('IDgc').AsString) + '</div>');
        SB.AppendLine('      <div class="label-row"><span class="label-title">Товар:</span> ' + HtmlEscape(DS.FieldByName('gcName').AsString) + '</div>');
        SB.AppendLine('      <div class="label-row"><span class="label-title">Описание:</span> ' + HtmlEscape(DS.FieldByName('gcDescription').AsString) + '</div>');
        SB.AppendLine('    </div>');
        SB.AppendLine('    <div class="label-cost"><span class="label-title">Стоимость:</span> ' + HtmlEscape(DS.FieldByName('gcCost').DisplayText) + '</div>');
        SB.AppendLine('  </div>');
        DS.Next;
      end;
    finally
      if DS.BookmarkValid(BM) then
        DS.GotoBookmark(BM);
      DS.FreeBookmark(BM);
      DS.EnableControls;
    end;

    SB.AppendLine('</div>');
    SaveAndOpenHtml('report_labels.html', 'Этикетки товаров', SB.ToString, Css);
  finally
    SB.Free;
  end;
end;

procedure TForm7.ShowOperationsReport;
var
  SB: TStringBuilder;
  MasterDS, DetailDS: TDataSet;
  BM: TBookmark;
  Css: string;
begin
  Css :=
    '    .op-block { margin-bottom: 18px; break-inside: avoid; }' + sLineBreak +
    '    .op-header { background: #e8e8c8; border: 1px solid #888; padding: 7px 10px; font-weight: 600; display: flex; justify-content: space-between; gap: 12px; }';

  MasterDS := DataModule2.Q_v_goods_operations;
  DetailDS := DataModule2.Q_v_operation_goods_list;
  SB := TStringBuilder.Create;
  try
    SB.AppendLine('<h1>Сведения об операциях</h1>');

    MasterDS.DisableControls;
    DetailDS.DisableControls;
    BM := MasterDS.GetBookmark;
    try
      MasterDS.First;
      while not MasterDS.Eof do
      begin
        SB.AppendLine('  <div class="op-block">');
        SB.AppendLine('    <div class="op-header">');
        SB.AppendLine('      <span>Время операции: ' + HtmlEscape(MasterDS.FieldByName('oDateTime').AsString) + '</span>');
        SB.AppendLine('      <span>Тип: ' + HtmlEscape(MasterDS.FieldByName('opType').AsString) + '</span>');
        if not MasterDS.FieldByName('scName').IsNull then
          SB.AppendLine('      <span>Поставщик: ' + HtmlEscape(MasterDS.FieldByName('scName').AsString) + '</span>');
        SB.AppendLine('      <span>Итого: ' + HtmlEscape(MasterDS.FieldByName('oFullCost').AsString) + '</span>');
        SB.AppendLine('    </div>');
        SB.AppendLine('    <table>');
        SB.AppendLine('      <thead><tr><th>Тип товара</th><th>Название</th><th class="num">Кол-во</th><th class="num">Цена ед.</th><th class="num">Стоимость</th></tr></thead>');
        SB.AppendLine('      <tbody>');

        DetailDS.First;
        while not DetailDS.Eof do
        begin
          SB.AppendLine('        <tr>');
          SB.AppendLine('          <td>' + HtmlEscape(DetailDS.FieldByName('tgName').AsString) + '</td>');
          SB.AppendLine('          <td>' + HtmlEscape(DetailDS.FieldByName('gcName').AsString) + '</td>');
          SB.AppendLine('          <td class="num">' + HtmlEscape(DetailDS.FieldByName('ocCount').AsString) + '</td>');
          SB.AppendLine('          <td class="num">' + HtmlEscape(DetailDS.FieldByName('gcCost').AsString) + '</td>');
          SB.AppendLine('          <td class="num">' + HtmlEscape(DetailDS.FieldByName('ogcFCost').AsString) + '</td>');
          SB.AppendLine('        </tr>');
          DetailDS.Next;
        end;

        SB.AppendLine('      </tbody>');
        SB.AppendLine('    </table>');
        SB.AppendLine('  </div>');
        MasterDS.Next;
      end;
    finally
      if MasterDS.BookmarkValid(BM) then
        MasterDS.GotoBookmark(BM);
      MasterDS.FreeBookmark(BM);
      DetailDS.EnableControls;
      MasterDS.EnableControls;
    end;

    SaveAndOpenHtml('report_operations.html', 'Сведения об операциях', SB.ToString, Css);
  finally
    SB.Free;
  end;
end;

procedure TForm7.ShowStorageReport;
var
  SB: TStringBuilder;
  CurrentGroup, RowGroup: string;
  GroupSum, ItemCount: Integer;
  BM: TBookmark;
  Css: string;
begin
  Css :=
    '    .grp-header { background: #e8e8c8; font-weight: 700; }' + sLineBreak +
    '    .grp-footer { background: #f8f9fa; font-weight: 700; text-align: right; }' + sLineBreak +
    '    .low-stock { background: #ffd6d6; color: #900; font-weight: 600; }';

  SB := TStringBuilder.Create;
  try
    SB.AppendLine('<h1>Отчёт о складских запасах</h1>');
    SB.AppendLine('<table>');
    SB.AppendLine('  <thead><tr><th>Наименование товара</th><th class="num">Количество, шт.</th></tr></thead>');
    SB.AppendLine('  <tbody>');

    DataModule2.Q_v_storage.DisableControls;
    BM := DataModule2.Q_v_storage.GetBookmark;
    try
      DataModule2.Q_v_storage.Sort := 'tgName ASC';
      DataModule2.Q_v_storage.First;
      CurrentGroup := '';
      GroupSum := 0;

      while not DataModule2.Q_v_storage.Eof do
      begin
        RowGroup := DataModule2.Q_v_storage.FieldByName('tgName').AsString;
        if RowGroup <> CurrentGroup then
        begin
          if CurrentGroup <> '' then
            SB.AppendLine('    <tr><td colspan="2" class="grp-footer">Всего: ' + IntToStr(GroupSum) + ' ед.</td></tr>');
          CurrentGroup := RowGroup;
          GroupSum := 0;
          SB.AppendLine('    <tr><td colspan="2" class="grp-header">' + HtmlEscape(CurrentGroup) + '</td></tr>');
        end;

        ItemCount := DataModule2.Q_v_storage.FieldByName('sCount').AsInteger;
        Inc(GroupSum, ItemCount);

        if ItemCount < 6 then
          SB.AppendLine('    <tr class="low-stock">')
        else
          SB.AppendLine('    <tr>');
        SB.AppendLine('      <td>' + HtmlEscape(DataModule2.Q_v_storage.FieldByName('gcName').AsString) + '</td>');
        SB.AppendLine('      <td class="num">' + IntToStr(ItemCount) + '</td>');
        SB.AppendLine('    </tr>');

        DataModule2.Q_v_storage.Next;
      end;

      if CurrentGroup <> '' then
        SB.AppendLine('    <tr><td colspan="2" class="grp-footer">Всего: ' + IntToStr(GroupSum) + ' ед.</td></tr>');
    finally
      DataModule2.Q_v_storage.Sort := '';
      if DataModule2.Q_v_storage.BookmarkValid(BM) then
        DataModule2.Q_v_storage.GotoBookmark(BM);
      DataModule2.Q_v_storage.FreeBookmark(BM);
      DataModule2.Q_v_storage.EnableControls;
    end;

    SB.AppendLine('  </tbody>');
    SB.AppendLine('</table>');
    SaveAndOpenHtml('report_storage.html', 'Отчёт о складских запасах', SB.ToString, Css);
  finally
    SB.Free;
  end;
end;

end.

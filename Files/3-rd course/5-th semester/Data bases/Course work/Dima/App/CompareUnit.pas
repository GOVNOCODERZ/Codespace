unit CompareUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, System.UITypes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Grids, Data.DB;

type
  TCompareForm = class(TForm)
    P_Top: TPanel;
    Lbl_Weapon1: TLabel;
    CB_Weapon1: TComboBox;
    Lbl_Weapon2: TLabel;
    CB_Weapon2: TComboBox;
    Btn_Report: TButton;
    SG_Compare: TStringGrid;
    P_Bottom: TPanel;
    Lbl_Legend: TLabel;
    Btn_Close: TButton;
    procedure FormCreate(Sender: TObject);
    procedure CB_WeaponChange(Sender: TObject);
    procedure SG_CompareDrawCell(Sender: TObject; ACol, ARow: LongInt;
      Rect: TRect; State: TGridDrawState);
    procedure Btn_ReportClick(Sender: TObject);
  private
    FWinnerRow: array[0..13] of Integer; // 0=tie/na, 1=col1 better, 2=col2 better
    procedure FillWeaponLists(PreselectID: Integer);
    procedure RefreshComparison;
    function SelectedWeaponID(CB: TComboBox): Integer;
  public
    procedure PrepareAndShow(PreselectWeaponID: Integer);
  end;

var
  CompareForm: TCompareForm;

implementation

{$R *.dfm}

uses DMUnit, ReportUnit;

procedure TCompareForm.FormCreate(Sender: TObject);
begin
  Caption := 'Сравнение тактико-технических характеристик';
  Lbl_Weapon1.Caption := 'Образец 1:';
  Lbl_Weapon2.Caption := 'Образец 2:';
  Btn_Report.Caption := 'Отчёт сравнения (HTML)';
  Lbl_Legend.Caption := 'Зелёной заливкой выделены более высокие (или меньшие по массе) показатели.';
  Btn_Close.Caption := 'Закрыть';

  SG_Compare.ColWidths[0] := 240;
  SG_Compare.ColWidths[1] := 295;
  SG_Compare.ColWidths[2] := 295;
end;

function TCompareForm.SelectedWeaponID(CB: TComboBox): Integer;
begin
  if (CB.ItemIndex >= 0) and (CB.ItemIndex < CB.Items.Count) then
    Result := Integer(NativeInt(CB.Items.Objects[CB.ItemIndex]))
  else
    Result := 0;
end;

procedure TCompareForm.FillWeaponLists(PreselectID: Integer);
var
  Idx, Sel1, Sel2, WID: Integer;
  WName: string;
begin
  CB_Weapon1.Items.BeginUpdate;
  CB_Weapon2.Items.BeginUpdate;
  try
    CB_Weapon1.Items.Clear;
    CB_Weapon2.Items.Clear;
    Sel1 := 0;
    Sel2 := 0;

    DM.Q_Exec.Close;
    DM.Q_Exec.SQL.Text := 'SELECT IDweapon, wName FROM weapons ORDER BY wName ASC';
    DM.Q_Exec.Open;
    while not DM.Q_Exec.Eof do
    begin
      WID := DM.Q_Exec.FieldByName('IDweapon').AsInteger;
      WName := DM.Q_Exec.FieldByName('wName').AsString;
      Idx := CB_Weapon1.Items.AddObject(WName, TObject(NativeInt(WID)));
      CB_Weapon2.Items.AddObject(WName, TObject(NativeInt(WID)));
      if WID = PreselectID then
        Sel1 := Idx;
      DM.Q_Exec.Next;
    end;
    DM.Q_Exec.Close;

    if CB_Weapon1.Items.Count > 0 then
    begin
      CB_Weapon1.ItemIndex := Sel1;
      if CB_Weapon2.Items.Count > 1 then
      begin
        if Sel1 = 0 then Sel2 := 1 else Sel2 := 0;
      end;
      CB_Weapon2.ItemIndex := Sel2;
    end;
  finally
    CB_Weapon1.Items.EndUpdate;
    CB_Weapon2.Items.EndUpdate;
  end;
end;

procedure TCompareForm.PrepareAndShow(PreselectWeaponID: Integer);
begin
  FillWeaponLists(PreselectWeaponID);
  RefreshComparison;
  ShowModal;
end;

procedure TCompareForm.CB_WeaponChange(Sender: TObject);
begin
  RefreshComparison;
end;

procedure TCompareForm.RefreshComparison;
type
  TWeaponRec = record
    Name, WType, Mfg, Country, Caliber, Action, Status: string;
    Year, LenMm, BarrelMm, RangeM, FireRate, MagCap: Integer;
    WeightKg: Double;
    Valid: Boolean;
  end;

  function LoadRec(WID: Integer): TWeaponRec;
  begin
    Result.Valid := False;
    if WID <= 0 then Exit;
    DM.Q_Exec.Close;
    DM.Q_Exec.SQL.Text := 'SELECT * FROM view_weapons_catalog WHERE IDweapon = ' + IntToStr(WID);
    DM.Q_Exec.Open;
    if not DM.Q_Exec.IsEmpty then
    begin
      Result.Valid := True;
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
    end;
    DM.Q_Exec.Close;
  end;

var
  R1, R2: TWeaponRec;
  I: Integer;
begin
  for I := Low(FWinnerRow) to High(FWinnerRow) do
    FWinnerRow[I] := 0;

  R1 := LoadRec(SelectedWeaponID(CB_Weapon1));
  R2 := LoadRec(SelectedWeaponID(CB_Weapon2));

  SG_Compare.Cells[0, 0] := 'Характеристика';
  SG_Compare.Cells[1, 0] := R1.Name;
  SG_Compare.Cells[2, 0] := R2.Name;

  SG_Compare.Cells[0, 1] := 'Тип оружия';
  SG_Compare.Cells[0, 2] := 'Производитель';
  SG_Compare.Cells[0, 3] := 'Страна-производитель';
  SG_Compare.Cells[0, 4] := 'Калибр / патрон';
  SG_Compare.Cells[0, 5] := 'Принцип автоматики';
  SG_Compare.Cells[0, 6] := 'Год разработки';
  SG_Compare.Cells[0, 7] := 'Масса без патронов, кг';
  SG_Compare.Cells[0, 8] := 'Общая длина, мм';
  SG_Compare.Cells[0, 9] := 'Длина ствола, мм';
  SG_Compare.Cells[0, 10] := 'Прицельная дальность, м';
  SG_Compare.Cells[0, 11] := 'Темп стрельбы, выстр/мин';
  SG_Compare.Cells[0, 12] := 'Ёмкость магазина, патр.';
  SG_Compare.Cells[0, 13] := 'Статус эксплуатации';

  if not (R1.Valid and R2.Valid) then
    Exit;

  SG_Compare.Cells[1, 1] := R1.WType;         SG_Compare.Cells[2, 1] := R2.WType;
  SG_Compare.Cells[1, 2] := R1.Mfg;           SG_Compare.Cells[2, 2] := R2.Mfg;
  SG_Compare.Cells[1, 3] := R1.Country;       SG_Compare.Cells[2, 3] := R2.Country;
  SG_Compare.Cells[1, 4] := R1.Caliber;       SG_Compare.Cells[2, 4] := R2.Caliber;
  SG_Compare.Cells[1, 5] := R1.Action;        SG_Compare.Cells[2, 5] := R2.Action;
  SG_Compare.Cells[1, 6] := IntToStr(R1.Year); SG_Compare.Cells[2, 6] := IntToStr(R2.Year);
  SG_Compare.Cells[1, 7] := FormatFloat('0.##', R1.WeightKg);
  SG_Compare.Cells[2, 7] := FormatFloat('0.##', R2.WeightKg);
  SG_Compare.Cells[1, 8] := IntToStr(R1.LenMm);    SG_Compare.Cells[2, 8] := IntToStr(R2.LenMm);
  SG_Compare.Cells[1, 9] := IntToStr(R1.BarrelMm); SG_Compare.Cells[2, 9] := IntToStr(R2.BarrelMm);
  SG_Compare.Cells[1, 10] := IntToStr(R1.RangeM);  SG_Compare.Cells[2, 10] := IntToStr(R2.RangeM);
  SG_Compare.Cells[1, 11] := IntToStr(R1.FireRate);SG_Compare.Cells[2, 11] := IntToStr(R2.FireRate);
  SG_Compare.Cells[1, 12] := IntToStr(R1.MagCap);  SG_Compare.Cells[2, 12] := IntToStr(R2.MagCap);
  SG_Compare.Cells[1, 13] := R1.Status;            SG_Compare.Cells[2, 13] := R2.Status;

  // Меньшая масса лучше
  if R1.WeightKg < R2.WeightKg then FWinnerRow[7] := 1
  else if R2.WeightKg < R1.WeightKg then FWinnerRow[7] := 2;

  // Большая прицельная дальность лучше
  if R1.RangeM > R2.RangeM then FWinnerRow[10] := 1
  else if R2.RangeM > R1.RangeM then FWinnerRow[10] := 2;

  // Высокий темп стрельбы лучше
  if R1.FireRate > R2.FireRate then FWinnerRow[11] := 1
  else if R2.FireRate > R1.FireRate then FWinnerRow[11] := 2;

  // Большая ёмкость магазина лучше
  if R1.MagCap > R2.MagCap then FWinnerRow[12] := 1
  else if R2.MagCap > R1.MagCap then FWinnerRow[12] := 2;

  SG_Compare.Invalidate;
end;

procedure TCompareForm.SG_CompareDrawCell(Sender: TObject; ACol, ARow: LongInt;
  Rect: TRect; State: TGridDrawState);
var
  S: string;
begin
  if (ARow >= 1) and (ARow <= 13) and (ACol in [1, 2]) then
  begin
    if FWinnerRow[ARow] = ACol then
      SG_Compare.Canvas.Brush.Color := $00E6F9E6
    else
      SG_Compare.Canvas.Brush.Color := clWindow;

    SG_Compare.Canvas.Font.Color := clWindowText;
    SG_Compare.Canvas.FillRect(Rect);
    S := SG_Compare.Cells[ACol, ARow];
    SG_Compare.Canvas.TextRect(Rect, Rect.Left + 6, Rect.Top + 6, S);
  end;
end;

procedure TCompareForm.Btn_ReportClick(Sender: TObject);
var
  ID1, ID2: Integer;
begin
  ID1 := SelectedWeaponID(CB_Weapon1);
  ID2 := SelectedWeaponID(CB_Weapon2);
  if (ID1 <= 0) or (ID2 <= 0) then
  begin
    MessageDlg('Выберите два образца для сравнения.', mtWarning, [mbOK], 0);
    Exit;
  end;
  ShowCompareReport(ID1, ID2);
end;

end.

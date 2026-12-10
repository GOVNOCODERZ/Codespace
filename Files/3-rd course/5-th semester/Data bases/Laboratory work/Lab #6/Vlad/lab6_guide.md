# Пошаговая инструкция к выполнению лабораторной работы №6 (БД)

**Тема:** Управление отображением данных в приложении (BLOB-изображения в `TDBImage`, сортировка в `TDBGrid` по `OnTitleClick`, условная и динамическая подсветка строк).  
**Источник:** [Лабораторная работа 6.pdf](file:///E:/Codespace/Files/3-rd%20course/5-th%20semester/Data%20bases/Laboratory%20work/Lab%20%236/Лабораторная%20работа%206.pdf).

> [!TIP]
> Инструкция полностью **автономная**: учтены все подводные камни современных версий Delphi (поддержка JPG/PNG в `TDBImage`, `ParentBackground = False` для цветных `TPanel`, защита от падения `SpinEdit1` при стирании цифры, обязательный Fields Editor для `gcPhoto` и `sCount`).

---

## Шаг 0. Подготовка проекта и БД

1. Скопируй папку с готовым проектом из 5-й лабораторной в новую папку (например, `C:\BD lab 6`) и удали из неё скрытую папку `__history`, если она есть.
2. **Проверь тип столбца `gcPhoto` в MySQL (dbForge):**
   - Если в 1-й лабе поле `gcPhoto` таблицы `goods_catalog` создавалось как обычный `BLOB`, туда влезут только картинки до **64 КБ** (при загрузке обычного фото будет ошибка `Data too long for column 'gcPhoto'`).
   - Чтобы можно было загружать любые нормальные картинки (до 16 МБ), выполни один раз в dbForge (`Новый SQL` → `F5`):
     ```sql
     ALTER TABLE goods_catalog MODIFY gcPhoto MEDIUMBLOB;
     ```
3. **Проверь поля в `DataModule2` (`Unit2`) через Fields Editor:**
   > [!IMPORTANT]
   > В 6-й лабе код напрямую обращается к `T_goods_cataloggcPhoto` и `Q_v_storagesCount`. Открой `Unit2` (`DataModule2`) и проверь (ПКМ → **Fields Editor...** → ПКМ → **Add all fields**, если чего-то не хватает):
   > - У **`T_goods_catalog`** должно быть добавлено поле **`gcPhoto`** (`T_goods_cataloggcPhoto`).
   > - У **`Q_v_storage`** должны быть добавлены все поля, в том числе **`sCount`** (`Q_v_storagesCount`).

---

## Шаг 1. Работа с изображениями товаров (BLOB-поле `gcPhoto` на `Form4`)

Перейди на **`Unit4` (`Form4`)**, вкладка **`TabSheet1`** (каталог товаров).

### 1.1. Подключение поддержки JPG и PNG
Открой код **`Unit4.pas`** (`F12`) и в верхний блок **`uses`** (раздел `interface`) допиши:
```pascal
Vcl.Imaging.jpeg, Vcl.Imaging.pngimage
```
*(Без этих модулей `TDBImage` понимает только `.bmp` и падает с `Bitmap image is not valid` при выборе `.jpg` или `.png`! То же самое желательно дописать в `uses` файла `Unit2.pas`.)*

### 1.2. Размещение компонентов на `Form4` (`TabSheet1`)
1. **Правая панель для фото:** помести на `TabSheet1` новый компонент **`TPanel`**:
   - `Align = alRight`, `Caption = ''`, подбери удобную ширину (примерно `220–260` px).
2. **Внутрь** этой правой панели помести **`TDBImage`** (палитра **Data Controls**) и настрой свойства:
   | Свойство | Значение |
   |---|---|
   | `Name` | `Goods_Image` |
   | `Align` | `alTop` *(задай высоту примерно `200–240` px)* |
   | `AlignWithMargins` | `True` |
   | `DataSource` | `DataModule2.DS_T_goods_catalog` |
   | `DataField` | `gcPhoto` |
   | `Center` | `True` |
   | `Stretch` | `True` |
   | `Proportional` | `True` *(в методичке опечатка `Propotional`)* |
3. **Кнопки управления картинкой:** увеличь высоту панели **`PanelToInputValues`** (если нужно) и добавь на неё две кнопки **`TButton`** (слева от *Запомнить* и *Отменить*):
   - `Name = B_SetImage`, `Caption = Назначить картинку`
   - `Name = B_ClearImage`, `Caption = Очистить картинку`
4. **Диалог выбора файла:** брось на `Form4` невизуальный компонент **`TOpenPictureDialog`** (палитра **Dialogs**, имя `OpenPictureDialog1`).

### 1.3. Программный код для работы с фото (`Unit4.pas`)
1. Создай обработчик **`OnClick`** для **`B_SetImage`**:
   ```pascal
   procedure TForm4.B_SetImageClick(Sender: TObject);
   begin
     // Открываем диалог выбора картинки
     if OpenPictureDialog1.Execute then
       // Проверяем, что выбранный файл существует
       if FileExists(OpenPictureDialog1.FileName) then
       begin
         // Показываем картинку в компоненте Goods_Image
         Goods_Image.Picture.LoadFromFile(OpenPictureDialog1.FileName);
         // Загружаем файл в BLOB-поле gcPhoto текущей записи
         DataModule2.T_goods_cataloggcPhoto.LoadFromFile(OpenPictureDialog1.FileName);
       end;
   end;
   ```
2. Создай обработчик **`OnClick`** для **`B_ClearImage`**:
   ```pascal
   procedure TForm4.B_ClearImageClick(Sender: TObject);
   begin
     // Очищаем BLOB-поле в БД
     DataModule2.T_goods_cataloggcPhoto.Clear;
     // Очищаем картинку на экране
     Goods_Image.Picture := nil;
   end;
   ```
3. **Дополни уже существующий обработчик `InsertButtonClick`** (добавь в начало блока `begin` строчку `Goods_Image.Picture := nil;`, чтобы при добавлении нового товара не оставалась фотография предыдущего):
   ```pascal
   procedure TForm4.InsertButtonClick(Sender: TObject);
   begin
     if DataModule2.T_goods_catalog.State = dsBrowse then
     begin
       // Очищаем отображаемую картинку
       Goods_Image.Picture := nil;
       DBGrid1.Enabled := False;
       InsertEditDeletePanel.Visible := False;
       PanelToInputValues.Visible := True;
       DataModule2.T_goods_catalog.Append;
     end;
   end;
   ```
*(Запусти `F9`, зайди в «Управление товарами» → выбери товар → «Изменить» → «Назначить картинку» → «Запомнить». После добавления фото к нескольким товарам при переключении строк в таблице фотография справа будет меняться.)*

---

## Шаг 2. Сортировка в `TDBGrid` по клику на заголовок (`OnTitleClick`)

Перейди на **`Unit1` (`Form1`)**. Реализуем **два разных способа сортировки**:
- Для **`DBGrid1`** (вкладка «Состояние склада») — через **SQL `ORDER BY`**.
- Для **`DBGrid2`** (вкладка «Операции») — через ADO-свойство **`.Sort`**.

В обоих случаях схема кликов по заголовку столбца одинаковая:
1-й клик → сортировка по возрастанию (**зелёный жирный** заголовок) → 2-й клик → по убыванию (**синий жирный**) → 3-й клик → сортировка сбрасывается (**обычный чёрный**).

### 2.1. Глобальные переменные в `Unit1.pas`
В файле `Unit1.pas` в блоке **`var`** (сразу под `Form1: TForm1;`) добавь 3 переменные:
```pascal
var
  Form1: TForm1;
  CSort_st: Integer = -1; // индекс отсортированного столбца в DBGrid1 (-1 = нет сортировки)
  OrderBy_field: string;  // строка поля и направления для ORDER BY
  CSort_op: Integer = -1; // индекс отсортированного столбца в DBGrid2 (-1 = нет сортировки)
```

### 2.2. Сортировка склада через SQL (`DBGrid1`, вкладка «Состояние склада»)
1. **Модифицируй существующий обработчик `E_FilterChange`** в `Unit1.pas`, чтобы фильтр учитывал выбранную сортировку `OrderBy_field`:
   ```pascal
   procedure TForm1.E_FilterChange(Sender: TObject);
   var
     baseSQL, filter_s, orderBy_s: string;
   begin
     DataModule2.Q_v_storage.DisableControls;
     DataModule2.Q_v_storage.Active := False;

     baseSQL := 'SELECT * FROM view_storage ';
     filter_s := '';
     orderBy_s := '';

     if Length(E_Filter.Text) > 0 then
       filter_s := 'WHERE tgName LIKE ' + QuotedStr('%' + E_Filter.Text + '%') +
                   ' OR gcName LIKE ' + QuotedStr('%' + E_Filter.Text + '%');

     // Добавляем ORDER BY, если задано поле сортировки
     if Length(OrderBy_field) > 0 then
       orderBy_s := ' ORDER BY ' + OrderBy_field;

     DataModule2.Q_v_storage.SQL.Text := baseSQL + filter_s + orderBy_s;
     DataModule2.Q_v_storage.Active := True;
     DataModule2.Q_v_storage.EnableControls;
   end;
   ```
2. Выдели **`DBGrid1`** (на вкладке «Состояние склада») → `Object Inspector` → вкладка **Events** → создай обработчик **`OnTitleClick`**:
   ```pascal
   procedure TForm1.DBGrid1TitleClick(Column: TColumn);
   var
     sorttype: string;
   begin
     // Сбрасываем оформление заголовка предыдущего столбца
     if CSort_st >= 0 then
     begin
       DBGrid1.Columns[CSort_st].Title.Font.Color := clBlack;
       DBGrid1.Columns[CSort_st].Title.Font.Style :=
         DBGrid1.Columns[CSort_st].Title.Font.Style - [fsBold];
     end;

     sorttype := '';
     CSort_st := Column.Index;

     // Проверяем, не была ли уже сортировка по убыванию для этого поля
     if OrderBy_field <> Column.FieldName + ' DESC' then
     begin
       // Если уже была по возрастанию — переключаем на убывание (пробел перед DESC обязателен!)
       if OrderBy_field = Column.FieldName then
         sorttype := ' DESC';

       Column.Title.Font.Style := Column.Title.Font.Style + [fsBold];
       if sorttype = '' then
         Column.Title.Font.Color := clGreen  // По возрастанию
       else
         Column.Title.Font.Color := clBlue;  // По убыванию

       OrderBy_field := Column.FieldName + sorttype;
     end
     else
       // 3-й клик — отключаем сортировку
       OrderBy_field := '';

     // Перезапускаем запрос через обработчик фильтра
     E_FilterChange(Self);
   end;
   ```

### 2.3. Сортировка операций через ADO `.Sort` (`DBGrid2`, вкладка «Операции»)
*(Проверь в `DataModule2`, что у `Q_v_goods_operations` свойство `CursorLocation = clUseClient` — по умолчанию оно уже такое.)*

Выдели **`DBGrid2`** (на вкладке «Операции») → вкладка **Events** → создай обработчик **`OnTitleClick`**:
```pascal
procedure TForm1.DBGrid2TitleClick(Column: TColumn);
var
  sorttype: string;
begin
  // Сбрасываем оформление предыдущего столбца
  if CSort_op >= 0 then
  begin
    DBGrid2.Columns[CSort_op].Title.Font.Color := clBlack;
    DBGrid2.Columns[CSort_op].Title.Font.Style :=
      DBGrid2.Columns[CSort_op].Title.Font.Style - [fsBold];
  end;

  sorttype := '';
  CSort_op := Column.Index;

  if DataModule2.Q_v_goods_operations.Sort <> Column.FieldName + ' DESC' then
  begin
    if DataModule2.Q_v_goods_operations.Sort = Column.FieldName then
      sorttype := ' DESC';

    Column.Title.Font.Style := Column.Title.Font.Style + [fsBold];
    if sorttype = '' then
      Column.Title.Font.Color := clGreen // По возрастанию
    else
      Column.Title.Font.Color := clBlue; // По убыванию

    DataModule2.Q_v_goods_operations.Sort := Column.FieldName + sorttype;
  end
  else
    DataModule2.Q_v_goods_operations.Sort := '';
end;
```

---

## Шаг 3. Условная подсветка записей и динамическая настройка цветов/шрифта (`Form1`)

На вкладке **`TabSheet1` («Состояние склада»)** формы **`Form1`** будем подсвечивать товары, остаток которых на складе (`sCount`) меньше или равен порогу, заданному пользователем — с возможностью на лету менять цвет фона и шрифт для обычных и выделенных строк.

### 3.1. Настройка `DBGrid1` и размещение компонентов на верхней панели
1. Проверь у **`DBGrid1`** (на вкладке «Состояние склада»):
   - **`DefaultDrawing = True`** (по умолчанию `True`).
   - **`Options → dgRowSelect = True`** (чтобы выделение было на всю строку целиком).
2. Увеличь высоту верхней панели (`TPanel` с `Align = alTop`, где уже лежит `E_Filter`) примерно до `130–145` px, чтобы поместились ещё две строки элементов:
   - **Строка 2 (порог подсветки):**
     - **`TLabel`**: `Caption = Подсветка цветом значений меньше либо равных`
     - **`TSpinEdit`** *(вкладка **Samples**)*: `Name = SpinEdit1`, `MinValue = 1`, `MaxValue = 1000`, `Value = 1`.
   - **Строка 3 (два `TGroupBox` рядом слева направо):**
     - **Левый `TGroupBox`**: `Caption = Настройка подсветки записей`
       - **`TButton`**: `Name = B_NA_ColorSel`, `Caption = Выбор цвета`
       - **`TButton`**: `Name = B_NA_FontSel`, `Caption = Выбор шрифта`
       - **`TPanel`** *(образец обычной подсвеченной строки)*:
         | Свойство | Значение |
         |---|---|
         | `Name` | `p_NA_record` |
         | `BevelInner` | `bvLowered` |
         | `Caption` | `текст записи` |
         | **`ParentBackground`** | **`False`** *(обязательно! Иначе в Windows 10/11 панель останется серой!)* |
         | **`ParentColor`** | **`False`** |
         | **`ParentFont`** | **`False`** |
         | `Color` | `clRed` |
         | `Font.Color` | `clWhite` |
     - **Правый `TGroupBox`**: `Caption = Настройка подсветки выделенной(выбранной) записи`
       - **`TButton`**: `Name = B_A_ColorSel`, `Caption = Выбор цвета`
       - **`TButton`**: `Name = B_A_FontSel`, `Caption = Выбор шрифта`
       - **`TPanel`** *(образец выделенной курсором строки)*: всё то же самое, что у `p_NA_record`, но **`Name = p_A_record`** и **`Color = clMaroon`** (`ParentBackground = False`, `ParentColor = False`, `ParentFont = False`, `Font.Color = clWhite`, `BevelInner = bvLowered`, `Caption = текст записи`).
3. Брось на `Form1` два невизуальных диалога (палитра **Dialogs**):
   - **`TColorDialog`** (`ColorDialog1`)
   - **`TFontDialog`** (`FontDialog1`)

### 3.2. Программный код подсветки и диалогов (`Unit1.pas`)

1. **Перерисовка таблицы при смене порога (`SpinEdit1` → `OnChange`):**
   ```pascal
   procedure TForm1.SpinEdit1Change(Sender: TObject);
   begin
     DBGrid1.Invalidate;
   end;
   ```

2. **Обработчики 4 кнопок выбора цвета и шрифта (`OnClick`):**
   ```pascal
   procedure TForm1.B_NA_ColorSelClick(Sender: TObject);
   begin
     ColorDialog1.Color := p_NA_record.Color;
     if ColorDialog1.Execute then
       p_NA_record.Color := ColorDialog1.Color;
     DBGrid1.Invalidate;
   end;

   procedure TForm1.B_NA_FontSelClick(Sender: TObject);
   begin
     FontDialog1.Font := p_NA_record.Font;
     if FontDialog1.Execute then
       p_NA_record.Font := FontDialog1.Font;
     DBGrid1.Invalidate;
   end;

   procedure TForm1.B_A_ColorSelClick(Sender: TObject);
   begin
     ColorDialog1.Color := p_A_record.Color;
     if ColorDialog1.Execute then
       p_A_record.Color := ColorDialog1.Color;
     DBGrid1.Invalidate;
   end;

   procedure TForm1.B_A_FontSelClick(Sender: TObject);
   begin
     FontDialog1.Font := p_A_record.Font;
     if FontDialog1.Execute then
       p_A_record.Font := FontDialog1.Font;
     DBGrid1.Invalidate;
   end;
   ```

3. **Отрисовка строк (`DBGrid1` → вкладка Events → `OnDrawColumnCell`):**
   ```pascal
   procedure TForm1.DBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
     DataCol: Integer; Column: TColumn; State: TGridDrawState);
   begin
     with DBGrid1.Canvas do
     begin
       // Защита от пустого набора данных и пустого текста в SpinEdit1
       if (not DataModule2.Q_v_storage.IsEmpty) and (SpinEdit1.Text <> '') and
          (DataModule2.Q_v_storagesCount.Value <= SpinEdit1.Value) then
       begin
         // Стиль обычной подсвеченной записи берём с панели p_NA_record
         Font := p_NA_record.Font;
         Brush.Color := p_NA_record.Color;

         // Если строка сейчас выделена курсором — берём стиль с p_A_record
         if (gdSelected in State) then
         begin
           Font := p_A_record.Font;
           Brush.Color := p_A_record.Color;
         end;
       end;
     end;
     // Выполняем стандартную отрисовку ячейки с заданными выше цветами/шрифтом
     DBGrid1.DefaultDrawColumnCell(Rect, DataCol, Column, State);
   end;
   ```

> [!TIP]
> **Если на защите попросят подсвечивать не всю строку, а только ячейку «Количество» (как на рис. 6.5 методички):** просто добавь в условие `if` проверку `and (Column.FieldName = 'sCount')`!

---

## Шаг 4. Сборка и чек-лист проверки 6-й лабораторной

Нажми **File → Save All**, затем **Run → Run (`F9`)** и прогони все пункты:

1. **Изображения товаров (`Form4`):**
   - Выбери товар → *Изменить* → *Назначить картинку* → выбери `.jpg`/`.png`/`.bmp` → *Запомнить*. Картинка сохраняется в БД и отображается справа при выборе товара.
   - Кнопка *Очистить картинку* удаляет фото; кнопка *Вставить* очищает область `Goods_Image` перед вводом нового товара.
2. **Сортировка склада (`Form1`, `DBGrid1`):**
   - Клик по заголовку любого столбца: 1-й клик — сортировка по возрастанию (**зелёный жирный**), 2-й клик — по убыванию (**синий жирный**), 3-й клик — сброс (чёрный обычный).
   - Проверь, что сортировка работает **совместно** с текстовым фильтром `E_Filter`.
3. **Сортировка операций (`Form1`, `DBGrid2`):**
   - Те же 3 состояния по клику на заголовки (зелёный / синий / сброс) через свойство `.Sort`.
4. **Подсветка и её настройка (`Form1`, `DBGrid1`):**
   - Увеличь число в `SpinEdit1` (например, до `6` или `8`) — все строки с `sCount <= SpinEdit1.Value` сразу краснеют белым текстом, а текущая выделенная из них становится бордовой.
   - Нажми *Выбор цвета* и *Выбор шрифта* в обоих блоках — сразу меняются и панели-образцы (`p_NA_record`, `p_A_record`), и строки в `DBGrid1`.

> [!WARNING]
> **Если возникла ошибка — 4 самые частые причины:**
> 1. `Bitmap image is not valid` при выборе `.jpg`/`.png` — не добавлены `Vcl.Imaging.jpeg, Vcl.Imaging.pngimage` в `uses` `Unit4.pas` (Шаг 1.1).
> 2. `Data too long for column 'gcPhoto'` — поле `gcPhoto` имеет тип `BLOB` (до 64 КБ); выполни `ALTER TABLE goods_catalog MODIFY gcPhoto MEDIUMBLOB;` (Шаг 0).
> 3. Панели `p_NA_record` / `p_A_record` остаются серыми, несмотря на `Color = clRed` — поставь им **`ParentBackground = False`** и **`ParentColor = False`** (Шаг 3.1).
> 4. `Undeclared identifier: 'Q_v_storagesCount'` или `'T_goods_cataloggcPhoto'` — не сделан **Fields Editor → Add all fields** в `DataModule2` (Шаг 0).

# Пошаговая инструкция к выполнению лабораторной работы №5 (БД)

**Тема:** Графическое представление данных (`TDBChart`) и формирование отчётов (`FastReport`).  
**Источник:** [Лабораторная работа 5.pdf](file:///E:/Codespace/Files/3-rd%20course/5-th%20semester/Data%20bases/Laboratory%20work/Lab%20%235/Лабораторная%20работа%205.pdf).

> [!TIP]
> Инструкция полностью **автономная**: расписаны все действия с прошлыми механизмами (`TADOQuery`, `Use Unit`, `TPageControl`, `MainMenu`), добавлен способ установки **FastReport** в Delphi Community Edition и исправлены мелкие ловушки методички (ошибка с `null` без `System.Variants`, перепутанные подписи на рис. 5.6, сортировка групп и проверка `IDtg` в `view_storage`).

---

## Шаг 0. Подготовка проекта

1. Скопируй папку с готовым проектом из 4-й лабораторной в новую папку (например, `C:\BD lab 5`) и, если скопировалась скрытая папка `__history`, удали её.
2. Убедись, что сервер **MySQL** запущен, а в `DataModule2` у `ADOConnection1` включено `Connected = True`.
3. **Установи FastReport** (понадобится начиная с Шага 4, но лучше проверить сразу, чтобы не перезапускать IDE посреди работы):
   - Открой в Delphi **Tools → GetIt Package Manager**.
   - В поиске введи **`FastReport`** → выбери бесплатный пакет **FastReport VCL** (Embarcadero Edition) → нажми **Install** → следуй мастеру и перезапусти Delphi.
   - *(Если GetIt недоступен — скачай инсталлятор **FastReport Embarcadero Edition** с https://www.fastreport.ru/ru/fastreport-embarcadero-edition/ и установи при закрытой Delphi.)*
   - После установки в палитре **Palette** появится вкладка **FastReport** с компонентами `TfrxReport` и `TfrxDBDataset`.

---

## Шаг 1. Добавление SQL-запросов для графиков в `DataModule2`

Перейди на **`Unit2` (`DataModule2`)**.  
Нам нужно **3 новых компонента `TADOQuery`** (палитра **Palette → вкладка dbGO**).  
*(Для графиков `TDBChart` отдельные `TDataSource` создавать **не нужно** — график подключается напрямую к `TADOQuery`.)*

Для каждого из трёх компонентов задай свойства `Name`, `Connection = ADOConnection1`, впиши `SQL` (нажав `...` у свойства `SQL`) и **включи `Active = True`** *(если не включить `Active = True`, в редакторе графиков не появятся имена полей!)*:

### 1.1. `Q_avg_cost_by_type` — средняя цена по категориям
```sql
SELECT
  view_goods_catalog.tgName,
  AVG(view_goods_catalog.gcCost) AS avgCost
FROM view_goods_catalog
GROUP BY view_goods_catalog.tgName
```

### 1.2. `Q_sales_by_days` — сумма продаж по дням
Функция `CAST(... AS date)` отбрасывает время, чтобы продажи за один день склеились в одну точку графика.
```sql
SELECT
  CAST(view_goods_operations.oDateTime AS date) AS oSaleDate,
  SUM(view_goods_operations.oFullCost) AS oDayCost
FROM view_goods_operations
WHERE view_goods_operations.oIsSale = 1
GROUP BY oSaleDate
```

### 1.3. `Q_storage_count` — количество товаров на складе (для графика с фильтром)
```sql
SELECT *
FROM view_storage
```

> [!WARNING]
> **Проверь столбцы `view_storage` в dbForge!** На Шаге 2.4 график будет фильтроваться условием `WHERE IDtg = ...`. Убедись, что в твоём представлении `view_storage` в MySQL есть столбец **`IDtg`** (из `goods_catalog.IDtg`). Если его нет — либо добавь `goods_catalog.IDtg` в `SELECT` представления `view_storage` в dbForge, либо на Шаге 2.4 используй альтернативную строку фильтра по `tgName` (она указана ниже).

---

## Шаг 2. Форма с графиками `Form6` (`TDBChart`)

### 2.1. Создание формы и вкладок
1. **File → New → VCL Form - Delphi** → появится **`Form6`** (`Unit6.pas`). Сохрани проект (**File → Save All**).
2. **Свяжи `Form6` с `DataModule2`:** на активной вкладке `Unit6` выбери **File → Use Unit...** → выдели **`Unit2.pas`** → **Add to: Implementation** → **`OK`**.
3. Открой код `Unit6.pas` (`F12`) и в верхний блок **`uses`** (раздел `interface`) допиши **`System.Variants`** *(нужен для безопасной проверки `VarIsNull` и работы с `KeyValue = Null` на 3-й вкладке)*.
4. Вернись на дизайнер `Form6` и брось компонент **`TPageControl`** (вкладка *Win32*):
   - `Align = alClient`.
   - Правый клик по `PageControl1` → **New Page** — повтори **3 раза** (`TabSheet1`, `TabSheet2`, `TabSheet3`).
   - *(По желанию задай понятные `Caption` вкладкам, например: «Средняя цена», «Продажи по дням», «Склад».)*

---

### 2.2. Вкладка 1 (`TabSheet1`): столбчатый график средней цены (`DBChart1`)
1. Помести на `TabSheet1` компонент **`TDBChart`** *(в палитре набери `TDBChart` или ищи на вкладке **TeeChart Std**)* → задай **`Align = alClient`**.
2. Открой редактор графика: **двойной клик** по `DBChart1` (или ПКМ → **Edit Chart...**).
3. В дереве слева выбери **`Series`** → нажми кнопку **`Add...`** → выбери тип **`Bar`** → **`OK`**.
4. В дереве слева раскрой `Series` и выдели созданную **`Series1`**:
   - Вкладка **`Data Source`**:
     - В верхнем выпадающем списке выбери **`Dataset`**.
     - `Dataset`: **`DataModule2.Q_avg_cost_by_type`**.
     - `Labels`: **`tgName`**.
     - `Bar`: **`avgCost`**.
     - Нажми **`Apply`**.
   - Вкладка **`Marks`** → подвкладка **`Style`** → **`Style:`** выбери **`Value`** *(чтобы над столбиками писались числа цены, а не дублировались названия категорий)*.
5. Убери лишнюю легенду:
   - В дереве слева выбери **`Chart → Legend`** (или *Series1 → General → Legend*) → сними галочку **`Visible`**.
   - *(Примечание: в методичке на рис. 5.6 подписи «а» и «б» перепутаны местами — ориентируйся на названия вкладок выше.)*
6. Нажми **`Close`**. На графике сразу должны появиться столбики с числами сверху.

---

### 2.3. Вкладка 2 (`TabSheet2`): линейный график продаж по датам (`DBChart2`)
1. Помести на `TabSheet2` компонент **`TDBChart`** (`DBChart2`) → **`Align = alClient`**.
2. Открой редактор (двойной клик) → **`Series` → `Add...`** → выбери тип **`Line`** → **`OK`**.
3. Выдели **`Series1`** (или `Series2`) в дереве слева → вкладка **`Data Source`**:
   - Тип источника: **`Dataset`**.
   - `Dataset`: **`DataModule2.Q_sales_by_days`**.
   - `X`: **`oSaleDate`** и **обязательно поставь галочку `DateTime`** справа от поля `X`!
   - `Y`: **`oDayCost`** (галочку `DateTime` не ставить).
   - Нажми **`Apply`**.
4. Настрой начало вертикальной оси от нуля:
   - В дереве слева раскрой **`Chart → Axis`** → выдели **`Left Axis`**.
   - Вкладка **`Scales`** → подвкладка **`Minimum`** → сними галочку **`Auto`** → впиши **`0`** (или нажми `Change...` и введи `0`).
5. Нажми **`Close`**.

---

### 2.4. Вкладка 3 (`TabSheet3`): горизонтальный график склада с фильтром (`DBChart3`)
1. Помести на `TabSheet3`:
   - **`TPanel`**: `Align = alTop`, `Caption = ''`.
   - **`TDBChart`** (`DBChart3`): `Align = alClient`.
2. Внутри верхней панели размести слева направо:
   - **`TLabel`**: `Caption = Укажите тип товара`
   - **`TDBLookupComboBox`** (`DBLookupComboBox1`, вкладка *Data Controls*):
     | Свойство | Значение |
     |---|---|
     | `ListSource` | `DataModule2.DS_T_type_goods` |
     | `ListField` | `tgName` |
     | `KeyField` | `IDtg` |
     *(Свойства `DataSource` и `DataField` оставь пустыми — мы не редактируем таблицу, а просто выбираем значение для фильтра!)*
   - **`TButton`** (`Button1`): `Caption = Сбросить фильтр`.
3. Настрой **`DBChart3`** (двойной клик):
   - **`Series` → `Add...`** → выбери **`Horizontal Bar`** → **`OK`**.
   - Выдели созданную серию → вкладка **`Data Source`**:
     - Тип: **`Dataset`**, `Dataset`: **`DataModule2.Q_storage_count`**.
     - `Labels`: **`gcName`**.
     - `Bar`: **`sCount`**.
     - Нажми **`Apply`**.
   - Вкладка **`Marks` → `Style`** → выбери **`Value`** (чтобы сбоку от полосок писалось количество), а в **`Chart → Legend`** сними **`Visible`**.
   - **Заголовок графика:** в дереве слева выбери **`Chart → Titles → Title`** → вкладка **`Text`** → замени `TDBChart` на **`Количество товара на складе`**.
   - **Подписи осей:**
     - `Chart → Axis → Left Axis` → вкладка **`Title`** → `Title`: **`Наименование товара`** (`Angle = 90`, `Visible = True`).
     - `Chart → Axis → Bottom Axis` → вкладка **`Title`** → `Title`: **`Количество, шт.`**.
   - Нажми **`Close`**.
4. Напиши 2 обработчика в **`Unit6.pas`**:
   - У **`DBLookupComboBox1`** создай событие **`OnCloseUp`** (вкладка *Events*):
     ```pascal
     procedure TForm6.DBLookupComboBox1CloseUp(Sender: TObject);
     var
       baseSQL, filter_s: string;
     begin
       baseSQL := 'SELECT * FROM view_storage ';
       filter_s := '';

       if not VarIsNull(DBLookupComboBox1.KeyValue) then
         filter_s := 'WHERE IDtg = ' + IntToStr(DBLookupComboBox1.KeyValue);
         // Если в твоём view_storage нет столбца IDtg, замени строку выше на:
         // filter_s := 'WHERE tgName = ' + QuotedStr(DBLookupComboBox1.Text);

       DataModule2.Q_storage_count.Active := False;
       DataModule2.Q_storage_count.SQL.Text := baseSQL + filter_s;
       DataModule2.Q_storage_count.Active := True;
       DBChart3.RefreshData;
     end;
     ```
   - У **`Button1`** («Сбросить фильтр») создай событие **`OnClick`**:
     ```pascal
     procedure TForm6.Button1Click(Sender: TObject);
     begin
       // Сбрасываем выбор на пустое значение
       DBLookupComboBox1.KeyValue := Null;
       // Обновляем график
       DBLookupComboBox1CloseUp(nil);
     end;
     ```
   - *(Полезный бонус)* У самой формы **`Form6`** можно добавить событие **`OnShow`**, чтобы при повторном открытии графики подхватывали свежие продажи/поставки:
     ```pascal
     procedure TForm6.FormShow(Sender: TObject);
     begin
       DataModule2.Q_avg_cost_by_type.Requery;
       DataModule2.Q_sales_by_days.Requery;
       DataModule2.Q_storage_count.Requery;
       DBChart1.RefreshData;
       DBChart2.RefreshData;
       DBChart3.RefreshData;
     end;
     ```

---

## Шаг 3. Создание 4 отчётов в `FastReport` (`DataModule2`)

Все компоненты `FastReport` кладём в **`Unit2` (`DataModule2`)** с вкладки палитры **FastReport**.

> [!IMPORTANT]
> **Общий порядок для КАЖДОГО отчёта `TfrxReport`:**
> 1. Дважды щёлкни по `frxReportN` → откроется дизайнер **FastReport**.
> 2. В дизайнере выбери **File → New report** (создадутся базовые бэнды `ReportTitle`, `MasterData`, `PageFooter`).
> 3. **Обязательно разреши источники данных:** меню **Report → Data...** → поставь галочку напротив нужного `frxDBDataset` → **`OK`**. Без этого поля БД не появятся!
> 4. Привяжи бэнд **`MasterData1`** к источнику данных: дважды щёлкни по оранжевой полоске `MasterData1` → выбери нужный `frxDBDataset` → **`OK`**.
> 5. Проверить отчёт можно прямо внутри дизайнера клавишей **`F9`** (или **File → Preview**).
> 6. После закрытия дизайнера **сохрани `Unit2` (`Ctrl+S`)** — шаблон отчёта сохраняется внутри `Unit2.dfm`.

---

### 3.1. Отчёт 1 (`frxReport1`) — Простой список товаров
1. Брось на `DataModule2`:
   - **`TfrxDBDataset`** (`frxDBDataset1`) → свойство **`DataSet`** = **`Q_v_goods_catalog`**.
   - **`TfrxReport`** (`frxReport1`).
2. Дважды щёлкни по **`frxReport1`** → **File → New report**.
3. **Report → Data...** → поставь галочку на **`frxDBDataset1`** → `OK`.
4. На бэнд **`ReportTitle1`** помести объект **Text** (кнопка `A` на левой панели) и напиши: **`Список товаров`**.
5. Привяжи **`MasterData1`** к **`frxDBDataset1`** (двойной клик по полоске `MasterData1`).
6. Из панели **Data** (справа) перетащи мышью (или добавь 3 объекта **Text**) на **`MasterData1`** три поля в одну строку:
   - `[frxDBDataset1."gcName"]` *(название)*
   - `[frxDBDataset1."tgName"]` *(тип товара)*
   - `[frxDBDataset1."gcCost"]` *(цена)*
7. Нажми **`F9`** для проверки → закрой дизайнер → сохрани `Unit2`.

---

### 3.2. Отчёт 2 (`frxReport2`) — «Этикетка» (2 колонки + растягивание + `Child`-бэнд)
Используем уже имеющийся **`frxDBDataset1`** (`Q_v_goods_catalog`).
1. Брось на `DataModule2` второй **`TfrxReport`** (`frxReport2`) → двойной клик → **File → New report**.
2. **Report → Data...** → поставь галочку на **`frxDBDataset1`** → `OK`.
3. Удали лишние `ReportTitle1` и `PageFooter1` (выдели и нажми `Del`), чтобы на листе остался только `MasterData1`.
4. **Разбей страницу на 2 колонки:** дважды щёлкни по пустому белому месту страницы (откроется **Page Options**) → вкладка **`Other options`** → блок **Columns**: **`Number = 2`** (ширина `Width` и `Positions` рассчитаются автоматически, примерно `9,50 cm`) → **`OK`**.
5. Привяжи **`MasterData1`** к **`frxDBDataset1`**.
6. Размести внутри **`MasterData1`** (в пределах ширины первой колонки) 3 строки из объектов **Text**:
   - Строка 1: `Артикул:` | `[frxDBDataset1."IDgc"]`
   - Строка 2: `Товар:` | `[frxDBDataset1."gcName"]`
   - Строка 3: `Описание:` | `[frxDBDataset1."gcDescription"]`
7. **Настрой растягивание длинного описания:**
   - Выдели объект Text с `[frxDBDataset1."gcDescription"]` → в Object Inspector (слева в дизайнере) установи **`StretchMode = smActualHeight`** (и убедись, что `WordWrap = True`).
   - Выдели сам бэнд **`MasterData1`** → установи **`Stretched = True`**.
8. **Добавь дочерний `Child`-бэнд для стоимости** *(чтобы слово «Стоимость:» сдвигалось вниз синхронно с ценой, когда описание растягивается на несколько строк)*:
   - На левой панели нажми кнопку **Insert Band** (иконка полосок) → выбери **`Child`** → щёлкни ниже `MasterData1` (появится **`Child1`**).
   - Помести внутрь **`Child1`** два объекта **Text** (можно включить им рамку кнопкой границ на верхней панели, как на рис. 5.25):
     - `Стоимость:` | `[frxDBDataset1."gcCost"]`
   - **Свяжи `MasterData1` с `Child1`:** выдели бэнд **`MasterData1`** → в Object Inspector задай:
     - **`Child = Child1`**
     - **`KeepChild = True`** *(запрещает отрывать стоимость на следующую страницу отдельно от этикетки)*.
9. Нажми **`F9`** для проверки (этикетки в 2 колонки, описание переносится полностью, «Стоимость» не наезжает на текст) → закрой дизайнер → сохрани `Unit2`.

---

### 3.3. Отчёт 3 (`frxReport3`) — Двухуровневый отчёт `Master–Detail` по операциям
Связь Master–Detail между `Q_v_goods_operations` и `Q_v_operation_goods_list` уже настроена в 3-й лабе — просто подключаем их к отчёту.
1. Брось на `DataModule2` **два `TfrxDBDataset`** и **один `TfrxReport`** (`frxReport3`):
   - Первый `TfrxDBDataset`:
     - **`Name = op_master`**
     - **`UserName = op_master`** *(обязательно поменяй оба свойства!)*
     - **`DataSet = Q_v_goods_operations`**
   - Второй `TfrxDBDataset`:
     - **`Name = op_detail`**
     - **`UserName = op_detail`**
     - **`DataSet = Q_v_operation_goods_list`**
2. Дважды щёлкни по **`frxReport3`** → **File → New report**.
3. **Report → Data...** → поставь галочки на **ОБА** источника: **`op_master`** и **`op_detail`** → `OK`.
4. На `ReportTitle1` добавь Text **`Сведения об операциях`**.
5. Привяжи **`MasterData1`** к **`op_master`**. Помести на него (можно залить жёлтым фоном для наглядности):
   - `Время операции:` | `[op_master."oDateTime"]` | `Тип операции:` | `[op_master."opType"]`
6. Добавь бэнд **`DetailData`**: кнопка **Insert Band** слева → **`Detail Data`** → выбери **`op_detail`** → расположи **СТРОГО НИЖЕ** `MasterData1`!
7. Помести на **`DetailData1`** в одну строку (с границами, как таблицу) 5 полей:
   - `[op_detail."tgName"]`
   - `[op_detail."gcName"]`
   - `[op_detail."ocCount"]`
   - `[op_detail."gcCost"]`
   - `[op_detail."ogcFCost"]`
8. Нажми **`F9`** → проверь, что под каждой операцией выводятся именно её товары → закрой дизайнер → сохрани `Unit2`.

---

### 3.4. Отчёт 4 (`frxReport4`) — Складские запасы (группировка + `SUM` + `DrillDown` + условная подсветка)
> [!TIP]
> **Важно про сортировку!** В FastReport группы объединяют только **идущие подряд** одинаковые значения `tgName`. Если при предпросмотре появятся две отдельные группы «Ноутбуки», открой в `DataModule2` свойство `SQL` у `Q_v_storage` и допиши в конец `ORDER BY tgName` (а также добавь `ORDER BY tgName` в `E_FilterChange` на `Form1`, если используешь фильтр).

1. Брось на `DataModule2`:
   - **`TfrxDBDataset`** (`frxDBDataset2`) → **`DataSet = Q_v_storage`**.
   - **`TfrxReport`** (`frxReport4`).
2. Дважды щёлкни по **`frxReport4`** → **File → New report**.
3. **Report → Data...** → поставь галочку на **`frxDBDataset2`** → `OK`.
4. **Добавь заголовок группы (`GroupHeader1`):**
   - Кнопка **Insert Band** слева → **`Group Header`** → щёлкни **ВЫШЕ** `MasterData1`.
   - В появившемся окне **Group**: блок **Break on** → **`Data field`** → выбери **`frxDBDataset2`** и поле **`tgName`** → **`OK`**.
   - Помести на `GroupHeader1` поле **`[frxDBDataset2."tgName"]`** (можно залить светло-жёлтым цветом и включить рамку).
   - Выдели сам бэнд **`GroupHeader1`** и в Object Inspector включи полезные свойства:
     - **`DrillDown = True`** *(позволит кликать по группе в предпросмотре, сворачивая/разворачивая её)*
     - **`ReprintOnNewPage = True`** *(повтор заголовка группы при переносе на новую страницу)*
     - **`KeepTogether = True`** *(не разрывать группу пополам между страницами)*
5. **Настрой `MasterData1`:**
   - Привяжи **`MasterData1`** к **`frxDBDataset2`**.
   - Помести в строку 2 поля (с границами): **`[frxDBDataset2."gcName"]`** и **`[frxDBDataset2."sCount"]`**.
6. **Добавь подвал группы (`GroupFooter1`) с суммой `SUM`:**
   - Кнопка **Insert Band** → **`Group Footer`** → щёлкни **НИЖЕ** `MasterData1`.
   - Помести на `GroupFooter1` объект **Text**, открой его редактор (двойной клик) и впиши *(либо вставь формулу кнопкой **`Σ`** `Insert Aggregate` → `Function: SUM`, `Data band: MasterData1`, `DataSet: frxDBDataset2`, `DataField: sCount`)*:
     ```text
     Всего: [SUM(<frxDBDataset2."sCount">,MasterData1)] ед.
     ```
7. **Настрой условное выделение (красный фон, если остаток `< 6`):**
   - На бэнде `MasterData1` выдели (через `Shift` или по очереди) оба объекта **`[frxDBDataset2."gcName"]`** и **`[frxDBDataset2."sCount"]`**.
   - На верхней панели дизайнера нажми кнопку **`Highlight`** (условное выделение, либо в Object Inspector нажми `...` у свойства `Highlight`).
   - Нажми **`Add`**, введи условие:
     ```text
     <frxDBDataset2."sCount"> < 6
     ```
   - Справа в блоке **Style** поставь галочку **`Fill`**, нажми на кнопку **`Fill`** и выбери светло-красный / розовый цвет заливки → **`OK`**.
8. Нажми **`F9`** → проверь:
   - Товары сгруппированы по типу, внизу каждой группы выводится `Всего: N ед.`.
   - Строки с количеством `< 6` подсвечены красным оттенком.
   - При клике по заголовку группы она сворачивается/разворачивается (`DrillDown`).
9. Закрой дизайнер и сохрани `Unit2`.

---

## Шаг 4. Подключение графиков и отчётов к главному меню `Form1`

Перейди на **`Unit1` (`Form1`)**.

1. **Свяжи `Form1` с `Form6`:** в главном меню Delphi выбери **File → Use Unit...** → выдели **`Unit6.pas`** → **Add to: Implementation** → **`OK`**.
2. Открой дизайнер меню (как во 2-й лабе): дважды щёлкни по **`MainMenu1`** на `Form1`.
3. В верхней строке меню справа от *«Управление товарами»* добавь новый пункт с `Caption`: **`Аналитические данные`**.
4. Выдели пустую строку **под** *«Аналитические данные»* и создай **5 подпунктов** (двойной клик по каждому пункту сразу создаст его обработчик `OnClick` в `Unit1.pas`):

| Подпункт (`Caption`) | Код внутри обработчика `OnClick` |
|---|---|
| `Графики` | `Form6.ShowModal;` |
| `Отчет "Каталог товаров"` | `DataModule2.frxReport1.ShowReport();` |
| `Отчет "Этикетка"` | `DataModule2.frxReport2.ShowReport();` |
| `Отчет по операциям` | `DataModule2.frxReport3.ShowReport();` |
| `Отчет о складских запасах` | `DataModule2.frxReport4.ShowReport();` |

---

## Шаг 5. Сборка и чек-лист проверки 5-й лабораторной

Нажми **File → Save All**, затем **Run → Run (`F9`)** и проверь:

1. **Меню `Аналитические данные → Графики`:**
   - Вкладка 1: столбцы по категориям товаров, сверху значения средней цены, легенды нет.
   - Вкладка 2: линейный график суммарных продаж по дням, ось Y начинается от `0`.
   - Вкладка 3: горизонтальные столбцы остатков на складе с заголовком и подписями осей; выбор типа товара в `DBLookupComboBox1` фильтрует график, кнопка *Сбросить фильтр* возвращает все товары.
2. **Меню `Аналитические данные → Отчет "Каталог товаров"`:** открывается окно предпросмотра с таблицей товаров и ценами.
3. **Меню `Аналитические данные → Отчет "Этикетка"`:** 2 колонки, длинное описание переносится на несколько строк, блок «Стоимость» сдвигается вниз вместе с ценой и не наезжает на текст.
4. **Меню `Аналитические данные → Отчет по операциям`:** под каждой операцией выводится ровно её список товаров (`Master–Detail`).
5. **Меню `Аналитические данные → Отчет о складских запасах`:** товары сгруппированы по типу, внизу каждой группы посчитана сумма `Всего: N ед.`, товары с остатком `< 6` залиты красным, клик по заголовку группы сворачивает/разворачивает её. *(Заодно проверь: если на вкладке «Состояние склада» ввести фильтр в `E_Filter`, то отчёт автоматически построится только по отфильтрованным товарам!)*

> [!WARNING]
> **Если возникла ошибка — 4 самые частые причины:**
> 1. `Undeclared identifier: 'Null'` / `'VarIsNull'` в `Unit6` — не добавлен `System.Variants` в `uses` файла `Unit6.pas` (Шаг 2.1).
> 2. `Undeclared identifier: 'Form6'` в `Unit1` — не связан `Unit1` с `Unit6` через **File → Use Unit...** (Шаг 4).
> 3. `Unknown column 'IDtg' in 'where clause'` на 3-й вкладке `Form6` — в представлении `view_storage` нет поля `IDtg` (см. альтернативу с `tgName` в Шаге 2.4).
> 4. В `frxReport4` одна и та же категория товаров (например, «Ноутбуки») выводится 2 раза — добавь `ORDER BY tgName` в SQL запроса `Q_v_storage`.

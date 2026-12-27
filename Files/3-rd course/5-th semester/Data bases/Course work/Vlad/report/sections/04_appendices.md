# ПРИЛОЖЕНИЕ А

**ТЕХНИЧЕСКОЕ ЗАДАНИЕ НА РАЗРАБОТКУ**

### Введение

Для упорядоченного учёта товарно-материальных ценностей, обработки заявок подразделений, сопровождения закупок и контроля складских остатков необходим единый программный комплекс. В связи с этим разработка базы данных и клиентского приложения «Отдел снабжения» является целесообразной.

### Общие положения

Полное наименование: Информационная система «Отдел снабжения».

Краткое наименование: ИС «Отдел снабжения».

Вид разработки: клиент-серверное настольное приложение для операционной системы *Windows*.

### Основание для разработки

Разработка программного продукта ведётся на основании учебного плана СибГУ им. М.Ф. Решетнева по дисциплине «Базы данных» с учётом требований ГОСТ 34.602–2020 [2].

### Плановые сроки начала и окончания выполнения работы

Плановый срок выполнения работ по курсовому проекту – с 1 по 14 учебную неделю осеннего семестра 2026 года.

### Назначение разработки

Разрабатываемый программный продукт предназначен для централизованного хранения, поиска, фильтрации, редактирования и аналитической обработки сведений о материалах и остатках, подразделениях, поставщиках, внутренних заявках, заказах поставщикам и складских операциях.

### Требования к программе

*Требования к функциональным характеристикам.* В программе должна быть предусмотрена серверная реляционная база данных не менее чем на восемь сущностей и не менее восьмидесяти записей. Программа должна:
– обеспечить пользователю авторизацию с разграничением прав по ролям администратора, менеджера и кладовщика;
– позволять выполнять поиск не менее чем по трём полям и комбинированную фильтрацию не менее чем по трём параметрам;
– осуществлять добавление, редактирование и удаление данных с контролем ограничений целостности;
– поддерживать подсветку дефицитных позиций, автоматическое формирование заказа поставщику и ведение галереи фотографий материалов;
– строить не менее трёх аналитических графиков, формировать не менее трёх отчётов и печатать первичные накладные.

Ввод данных должен выполняться через экранные формы с проверкой допустимых диапазонов. Вывод информации должен выполняться в табличном виде, в карточке материала с фотографиями, в виде графиков, накладных и печатных *HTML*-отчётов.

*Требования к надёжности.* В программе должен быть обеспечен контроль корректности вводимых значений на стороне клиента и сервера баз данных. Возникновение ошибок или отклонение операции триггером не должно приводить к потере данных. Для защиты от несанкционированного доступа должно использоваться хеширование паролей по алгоритму *SHA-256*.

### Условия эксплуатации и требования к техническим средствам

Приложение рассчитано на эксплуатацию на персональных компьютерах под управлением *Windows 10/11* с оперативной памятью не менее 4 ГБ, не менее 300 МБ свободного дискового пространства, установленным сервером *MySQL 5.7*, средой выполнения *.NET 10* и веб-браузером для печати отчётов и накладных.

### Требования к информационной и программной совместимости

Обмен с электронными таблицами ведётся через *CSV* (*UTF-8* с *BOM*, разделитель «;»), отчёты и накладные формируются в *HTML* с печатью в *PDF*, а резервная копия сохраняется в виде *SQL*-дампа *MySQL 5.7*.

### Порядок контроля и приёмки

Приёмка системы проводится тестированием на эталонной БД: проверяются импорт дампа, компиляция из исходников, права трёх ролей, триггеры, процедуры, отчёты, графики и накладные.

### Состав и содержание работ по выполнению курсовой работы

Календарный план-график выполнения стадий и этапов разработки курсовой работы приведён в таблице А.1.

Таблица А.1 – Календарный план-график выполнения стадий и этапов разработки

<!-- cols: 12.5, 4.5 -->
| Наименование работ | Сроки выполнения |
|---|---|
| Анализ предметной области и обзор программного обеспечения | 1–2 неделя |
| Концептуальное и логическое проектирование базы данных | 3–4 неделя |
| Выбор целевой системы управления базами данных | 5–6 неделя |
| Физическое проектирование и наполнение базы данных | 6–7 неделя |
| Разработка архитектуры и интерфейса приложения на *C#* | 8–9 неделя |
| Реализация заявок, заказов, галереи фото и накладных | 10–11 неделя |
| Реализация отчётов, графиков и резервного копирования | 12 неделя |
| Тестирование и оформление пояснительной записки | 13–14 неделя |

Все этапы календарного плана (таблица А.1) выполнены в полном объёме в установленные сроки.

# ПРИЛОЖЕНИЕ Б

**Образцы листингов схемы, представлений и конфигурации**

Ниже приведены фрагмент скрипта создания таблиц *materials* и *material_photos* (листинг Б.1), представления для помесячного анализа и печати накладных (листинг Б.2), а также конфигурация `appsettings.json` и метод формирования накладной (листинг Б.3).

Листинг Б.1 – Фрагмент скрипта создания таблиц *materials* и *material_photos*

```sql
CREATE TABLE materials (
    id_material INT NOT NULL AUTO_INCREMENT, sku VARCHAR(30) NOT NULL,
    material_name VARCHAR(150) NOT NULL, id_category INT NOT NULL,
    unit VARCHAR(20) NOT NULL, min_stock DECIMAL(12,3) NOT NULL DEFAULT 0.000,
    current_stock DECIMAL(12,3) NOT NULL DEFAULT 0.000,
    unit_price DECIMAL(12,2) NOT NULL DEFAULT 0.00, description VARCHAR(255) NULL,
    PRIMARY KEY (id_material), UNIQUE KEY uq_materials_sku (sku),
    KEY idx_materials_name (material_name),
    KEY idx_materials_cat_name (id_category, material_name),
    CONSTRAINT fk_materials_category FOREIGN KEY (id_category)
        REFERENCES material_categories (id_category)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE material_photos (
    id_photo INT NOT NULL AUTO_INCREMENT, id_material INT NOT NULL,
    file_path VARCHAR(255) NOT NULL, original_name VARCHAR(255) NULL,
    mime_type VARCHAR(50) NOT NULL, file_size INT NOT NULL DEFAULT 0,
    width_px INT NULL, height_px INT NULL, caption VARCHAR(150) NULL,
    sort_order INT NOT NULL DEFAULT 0, is_primary TINYINT(1) NOT NULL DEFAULT 0,
    uploaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, id_user INT NULL,
    PRIMARY KEY (id_photo), UNIQUE KEY uq_material_photos_path (file_path),
    KEY idx_mp_material_order (id_material, sort_order), KEY idx_mp_user (id_user),
    CONSTRAINT fk_mp_material FOREIGN KEY (id_material)
        REFERENCES materials (id_material) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_mp_user FOREIGN KEY (id_user)
        REFERENCES users (id_user) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

Представленные определения таблиц (листинг Б.1) демонстрируют использование ограничений *PRIMARY KEY*, *UNIQUE KEY*, составных индексов и внешних ключей с каскадными правилами *CASCADE*, *RESTRICT* и *SET NULL* для поддержания ссылочной целостности.

Листинг Б.2 – Представления *v_report_monthly_spend* и *v_movement_invoice_lines*

```sql
CREATE SQL SECURITY INVOKER VIEW v_report_monthly_spend AS
SELECT DATE_FORMAT(po.order_date, '%Y-%m') AS month_key,
       YEAR(po.order_date) AS order_year, MONTH(po.order_date) AS order_month,
       COUNT(po.id_order) AS orders_count,
       COUNT(DISTINCT po.id_supplier) AS suppliers_count,
       COALESCE(SUM(po.total_amount), 0.00) AS total_spend,
       COALESCE(ROUND(AVG(po.total_amount), 2), 0.00) AS avg_order_amount
  FROM purchase_orders po WHERE po.status <> 'Отменён'
 GROUP BY DATE_FORMAT(po.order_date, '%Y-%m'), YEAR(po.order_date), MONTH(po.order_date);

CREATE SQL SECURITY INVOKER VIEW v_movement_invoice_lines AS
SELECT sm.id_movement, sm.doc_number, sm.movement_type, sm.movement_date,
       m.sku, m.material_name, m.unit, sm.quantity, sm.unit_price,
       ROUND(sm.quantity * sm.unit_price, 2) AS line_amount,
       po.order_number, s.supplier_name, s.inn AS supplier_inn,
       d.dept_name, d.head_name AS dept_head_name, sr.request_number,
       u.full_name AS user_name, sm.notes
  FROM stock_movements sm
  INNER JOIN materials m ON m.id_material = sm.id_material
  INNER JOIN users u ON u.id_user = sm.id_user
  LEFT JOIN purchase_orders po ON po.id_order = sm.id_order
  LEFT JOIN suppliers s ON s.id_supplier = po.id_supplier
  LEFT JOIN departments d ON d.id_department = sm.id_department
  LEFT JOIN supply_requests sr ON sr.id_request = sm.id_request;
```

Представления (листинг Б.2) выполнены с учётом ограничений *MySQL 5.7* без использования общих табличных выражений и оконных функций; отбор по месяцам исключает отменённые заказы, а объединения *LEFT JOIN* корректно обслуживают как приходные, так и расходные накладные.

Листинг Б.3 – Конфигурация `appsettings.json` и метод *InvoiceBuilderService.Build*

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Port=3306;Database=supply_department;User ID=root;Password=;CharSet=utf8mb4;"
  }
}
```

```csharp
public InvoiceDocument Build(string docNumber, string movementType)
{
    if (string.IsNullOrWhiteSpace(docNumber))
        throw new ArgumentException("Укажите номер накладной.", nameof(docNumber));
    var lines = _movementRepo.GetInvoiceLines(docNumber, movementType);
    if (lines.Count == 0)
        throw new InvalidOperationException($"Накладная {docNumber.Trim()} не найдена.");
    var first = lines[0];
    var total = lines.Sum(l => l.LineAmount);
    return new InvoiceDocument {
        DocNumber = first.DocNumber, MovementType = first.MovementType,
        DocDate = lines.Min(l => l.MovementDate),
        IsIncome = string.Equals(first.MovementType, "Приход", StringComparison.OrdinalIgnoreCase),
        SupplierName = lines.Select(l => l.SupplierName).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
        SupplierInn = lines.Select(l => l.SupplierInn).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
        DeptName = lines.Select(l => l.DeptName).FirstOrDefault(s => !string.IsNullOrWhiteSpace(s)),
        ResponsibleName = first.UserName, Lines = lines,
        TotalAmount = total, TotalAmountInWords = RussianMoneyWords.ToWords(total),
        GeneratedAt = DateTime.Now
    };
}
```

Полный текст скрипта создания и наполнения базы данных размещён в файле `supply_department_dump.sql` в составе программного комплекта. Дополнительно модульные скрипты `01_schema.sql`, `02_routines_triggers.sql` и `03_seed.sql` позволяют пошагово развернуть структуру таблиц, программные объекты и начальный набор из 445 записей на новом сервере *MySQL 5.7*.

Приведённый метод *InvoiceBuilderService.Build* (листинг Б.3) формирует объект печатной накладной на основании строк представления *v_movement_invoice_lines*, вычисляет общую сумму документа и преобразует её в текстовое представление прописью с помощью вспомогательного класса *RussianMoneyWords*. Конфигурационный файл `appsettings.json` хранит строку подключения отдельно от скомпилированного кода, что позволяет изменять адрес сервера, порт и учётные данные без пересборки приложения.

# ПРИЛОЖЕНИЕ В

**Примеры формируемых отчётов и аналитических графиков**

Образец печатного *HTML*-отчёта «Закупки по поставщикам за период» показан на рисунке В.1, а столбчатая диаграмма объёма закупок по поставщикам — на рисунке В.2.

<!-- img: max_w=17.0, max_h=4.0 -->
![Образец печатного HTML-отчёта](../../diagram/img/report_sample.png)

Рисунок В.1 – Образец печатного *HTML*-отчёта «Закупки по поставщикам за период»

<!-- img: max_w=17.0, max_h=9.6 -->
![Диаграмма объёма закупок по поставщикам](../../diagram/img/chart_01_supplier_procurement.png)

Рисунок В.2 – Столбчатая диаграмма «Объём закупок по поставщикам»

Печатный отчёт (рисунок В.1) включает заголовок, выбранный период, дату формирования, ФИО ответственного сотрудника, таблицу показателей, итоговую строку и место для подписи; столбчатая диаграмма (рисунок В.2) позволяет быстро выделить основных поставщиков по сумме закупок.

График динамики ежемесячных затрат представлен на рисунке В.3, а круговая диаграмма распределения стоимости складских запасов по категориям материалов — на рисунке В.4.

<!-- img: max_w=17.0, max_h=9.6 -->
![График динамики затрат по месяцам](../../diagram/img/chart_02_monthly_spend.png)

Рисунок В.3 – График «Динамика затрат на закупки по месяцам»

<!-- img: max_w=17.0, max_h=9.6 -->
![Диаграмма распределения запасов по категориям](../../diagram/img/chart_03_stock_by_category.png)

Рисунок В.4 – Круговая диаграмма «Распределение стоимости складских запасов по категориям»

Представленные на рисунках В.3 и В.4 диаграммы строятся автоматически по актуальным данным базы и могут сохраняться в виде изображений *PNG* для отчётов и презентаций.

Пример накладной по операции в *HTML*-виде «Расходная накладная РН-ЦЕХ-021» показан на рисунке В.5.

<!-- img: max_w=16.8, max_h=14.4 -->
![Образец накладной по движению товара в HTML-виде](../../diagram/img/invoice_sample.png)

Рисунок В.5 – Образец накладной по движению товара в *HTML*-виде

Накладная (рисунок В.5) формируется автоматически на основе данных выбранной складской операции и включает номер и дату документа, отправителя и получателя, фамилию руководителя подразделения, основание и примечание, табличную часть с артикулами, наименованиями, единицами измерения, количеством, ценами и итоговой суммой. Значение суммы прописью генерируется автоматически, а нижний блок содержит поля для подписей ответственных сотрудников и кнопку печати или сохранения в *PDF*.

# ПРИЛОЖЕНИЕ Г

**Проверка на оригинальность**

Проверка осуществлялась с помощью сервиса https://ap-vuz.ru.

<!-- img: max_w=17.0, max_h=12.0 -->
![Отчёт о проверке на заимствования](../../diagram/img/antiplagiat_report.png)

# Диаграммы проекта «Отдел снабжения»

## Структура каталога

- `src/` — исходный код диаграмм в форматах **Mermaid** (`.mmd`) и **PlantUML** (`.puml`):
  - `01_er_conceptual.mmd` — концептуальная ER-модель (для п. 1.2 ПЗ);
  - `02_logical_model.mmd` — логическая модель БД в 3НФ (для п. 1.3 ПЗ);
  - `03_physical_model.mmd` — физическая модель БД MySQL 5.7 (резервный вариант к скриншоту из dbForge Studio для п. 1.5 ПЗ);
  - `04_system_architecture.mmd` — структурная схема программной системы (для п. 2.1 ПЗ);
  - `05_use_case.puml` — UML-диаграмма прецедентов для 3 ролей (для п. 2.2 ПЗ);
  - `06_activity_procurement.puml` — UML-диаграмма активности процесса закупки и выдачи ТМЦ (для п. 2.2 ПЗ).
- `img/` — готовые PNG-изображения высокого разрешения (включая `03_physical_model.png` из dbForge Studio).

## Автоматический рендеринг в PNG

Для повторной генерации PNG через сервис Kroki (`https://kroki.io`) выполните из корня репозитория:

```powershell
python scripts/render_diagrams.py
```

Файл `diagrams/img/03_physical_model.png` (скриншот из dbForge Studio) защищён от перезаписи по умолчанию. Чтобы принудительно перерендерить и его из `03_physical_model.mmd`, передайте флаг `--force-protected`.

## Ручное редактирование и экспорт

### Диаграммы Mermaid (`.mmd`)
- **Онлайн-редактор:** откройте [mermaid.live](https://mermaid.live), вставьте содержимое `.mmd`-файла в левую панель и экспортируйте в PNG/SVG.
- **draw.io (diagrams.net):** в меню выберите **Arrange → Insert → Advanced → Mermaid...**, вставьте код из `.mmd`-файла и нажмите **Insert**.

### Диаграммы PlantUML (`.puml`)
- **Онлайн-редактор:** откройте [plantuml.com/plantuml](https://www.plantuml.com/plantuml/), вставьте содержимое `.puml`-файла и скачайте PNG/SVG.
- **draw.io (diagrams.net):** в меню выберите **Arrange → Insert → Advanced → PlantUML...**, вставьте код из `.puml`-файла и нажмите **Insert**.

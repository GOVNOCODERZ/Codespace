ИНСТРУКЦИЯ ПО РАЗВЁРТЫВАНИЮ БАЗЫ ДАННЫХ И ЗАПУСКУ ПРИЛОЖЕНИЯ «ОТДЕЛ СНАБЖЕНИЯ»
Курсовая работа по дисциплине «Базы данных»
Выполнил: студент группы БПИ24-02 Гордов В.Т.

1. СИСТЕМНЫЕ ТРЕБОВАНИЯ
- ОС: Windows 10 / 11 (x64).
- СУБД: MySQL 5.7 (или совместимая MySQL 5.7+ с поддержкой InnoDB и utf8mb4).
- Для запуска готового приложения: .NET 10 Desktop Runtime (x64).
- Для компиляции из исходных кодов: .NET 10 SDK (пакеты NuGet: MySqlConnector 3.0.0, ScottPlot.WinForms 5.1.59).

2. РАЗВЁРТЫВАНИЕ БАЗЫ ДАННЫХ
Вариант А (из итогового дампа):
  1) Запустите сервер MySQL 5.7.
  2) Создайте базу данных и импортируйте дамп из папки «Программа\База данных\»:
     mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS supply_department CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
     mysql -u root -p supply_department < "Программа\База данных\supply_department_dump.sql"

Вариант Б (пошагово из модульных скриптов в «Программа\База данных\»):
  1) mysql -u root -p < "Программа\База данных\01_schema.sql"
  2) mysql -u root -p supply_department < "Программа\База данных\02_routines_triggers.sql"
  3) mysql -u root -p supply_department < "Программа\База данных\03_seed.sql"

3. ЗАПУСК ГОТОВОГО ПРИЛОЖЕНИЯ
1) Откройте папку «Программа\» и запустите файл SupplyDepartment.App.exe.
2) На форме авторизации при необходимости нажмите кнопку «Настройка подключения» и укажите параметры MySQL (хост, порт 3306, база данных supply_department, логин и пароль СУБД).
3) Учётные записи пользователей системы (таблица users):
   - admin        (роль «Администратор» — полный доступ ко всем разделам, пользователям и резервному копированию);
   - manager      (роль «Менеджер по снабжению» — справочники, заявки, заказы поставщикам, отчёты);
   - storekeeper  (роль «Кладовщик» — просмотр ТМЦ, приёмка по заказам, выдача по заявкам, журнал движений).

4. КОМПИЛЯЦИЯ ИЗ ИСХОДНЫХ КОДОВ
1) Перейдите в папку «Исходные коды\».
2) Выполните сборку в конфигурации Release:
   dotnet restore SupplyDepartment.sln
   dotnet build SupplyDepartment.sln -c Release
   dotnet test SupplyDepartment.Tests\SupplyDepartment.Tests.csproj -c Release
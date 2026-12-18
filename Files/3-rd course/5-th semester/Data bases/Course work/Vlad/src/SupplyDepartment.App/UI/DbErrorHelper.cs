using MySqlConnector;

namespace SupplyDepartment.App.UI;

/// <summary>
/// Преобразование исключений MySQL и бизнес-логики в понятные сообщения для пользователя.
/// </summary>
public static class DbErrorHelper
{
    public static string FormatException(Exception ex)
    {
        if (ex is MySqlException mysqlEx)
        {
            if (string.Equals(mysqlEx.SqlState, "45000", StringComparison.Ordinal))
            {
                return mysqlEx.Message;
            }

            return mysqlEx.ErrorCode switch
            {
                MySqlErrorCode.DuplicateKeyEntry => FormatDuplicateKey(mysqlEx.Message),
                MySqlErrorCode.RowIsReferenced or MySqlErrorCode.RowIsReferenced2 =>
                    "Невозможно удалить запись, так как она используется в связанных документах или справочниках.",
                MySqlErrorCode.NoReferencedRow or MySqlErrorCode.NoReferencedRow2 =>
                    "Указана несуществующая связанная запись.",
                MySqlErrorCode.DataTooLong =>
                    "Превышена максимально допустимая длина текстового поля.",
                MySqlErrorCode.UnableToConnectToHost or MySqlErrorCode.ConnectionCountError =>
                    "Не удалось подключиться к серверу MySQL. Проверьте, что сервер запущен и настройки подключения верны.",
                MySqlErrorCode.AccessDenied =>
                    "Доступ к базе данных отклонён. Проверьте логин и пароль подключения к MySQL.",
                _ => $"Ошибка базы данных ({mysqlEx.Number}): {mysqlEx.Message}"
            };
        }

        if (ex is InvalidOperationException)
        {
            return ex.Message;
        }

        return ex.Message;
    }

    public static void ShowError(IWin32Window? owner, Exception ex, string title = "Ошибка")
    {
        var isBusinessRule = ex is MySqlException mysqlEx &&
                             string.Equals(mysqlEx.SqlState, "45000", StringComparison.Ordinal);

        var caption = isBusinessRule ? "Ограничение / бизнес-правило" : title;
        var icon = isBusinessRule ? MessageBoxIcon.Warning : MessageBoxIcon.Error;
        var message = FormatException(ex);

        MessageBox.Show(owner, message, caption, MessageBoxButtons.OK, icon);
    }

    private static string FormatDuplicateKey(string rawMessage)
    {
        if (rawMessage.Contains("uq_materials_sku", StringComparison.OrdinalIgnoreCase))
            return "Материал с таким артикулом уже существует.";
        if (rawMessage.Contains("uq_categories_name", StringComparison.OrdinalIgnoreCase))
            return "Категория с таким наименованием уже существует.";
        if (rawMessage.Contains("uq_suppliers_inn", StringComparison.OrdinalIgnoreCase))
            return "Поставщик с таким ИНН уже существует.";
        if (rawMessage.Contains("uq_suppliers_name", StringComparison.OrdinalIgnoreCase))
            return "Поставщик с таким наименованием уже существует.";
        if (rawMessage.Contains("uq_departments_name", StringComparison.OrdinalIgnoreCase))
            return "Подразделение с таким наименованием уже существует.";
        if (rawMessage.Contains("uq_requests_number", StringComparison.OrdinalIgnoreCase))
            return "Заявка с таким номером уже существует.";
        if (rawMessage.Contains("uq_orders_number", StringComparison.OrdinalIgnoreCase))
            return "Заказ с таким номером уже существует.";
        if (rawMessage.Contains("uq_request_material", StringComparison.OrdinalIgnoreCase))
            return "Выбранный материал уже добавлен в эту заявку.";
        if (rawMessage.Contains("uq_order_material", StringComparison.OrdinalIgnoreCase))
            return "Выбранный материал уже добавлен в этот заказ.";
        if (rawMessage.Contains("uq_users_login", StringComparison.OrdinalIgnoreCase))
            return "Пользователь с таким логином уже существует.";

        return "Запись с таким уникальным значением уже существует.";
    }
}

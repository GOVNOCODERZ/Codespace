using System.Text.RegularExpressions;
using SupplyDepartment.App.Models;

namespace SupplyDepartment.App.Services;

/// <summary>
/// Результат клиентской валидации вводимых данных.
/// </summary>
public readonly record struct ValidationResult(bool IsValid, string Error)
{
    public static ValidationResult Ok() => new(true, string.Empty);
    public static ValidationResult Fail(string error) => new(false, error);
}

/// <summary>
/// Валидация сущностей и документов перед отправкой в БД.
/// </summary>
public static partial class InputValidator
{
    [GeneratedRegex(@"^\d{10}$|^\d{12}$")]
    private static partial Regex InnRegex();

    [GeneratedRegex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$")]
    private static partial Regex EmailRegex();

    [GeneratedRegex(@"^[a-zA-Z0-9_.-]{3,50}$")]
    private static partial Regex LoginRegex();

    public static string? NullIfWhiteSpace(string? value) =>
        string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    public static bool IsValidInn(string? inn)
    {
        if (string.IsNullOrWhiteSpace(inn))
        {
            return false;
        }

        return InnRegex().IsMatch(inn.Trim());
    }

    public static bool IsValidEmail(string? email)
    {
        if (string.IsNullOrWhiteSpace(email))
        {
            return true;
        }

        var trimmed = email.Trim();
        return trimmed.Length <= 100 && EmailRegex().IsMatch(trimmed);
    }

    public static bool IsValidRating(decimal rating) =>
        rating >= 1.00m && rating <= 5.00m;

    public static ValidationResult ValidateCategory(MaterialCategory category)
    {
        if (string.IsNullOrWhiteSpace(category.CategoryName))
            return ValidationResult.Fail("Укажите наименование категории.");
        if (category.CategoryName.Trim().Length > 80)
            return ValidationResult.Fail("Наименование категории не должно превышать 80 символов.");
        if (category.Description?.Trim().Length > 255)
            return ValidationResult.Fail("Описание категории не должно превышать 255 символов.");
        return ValidationResult.Ok();
    }

    public static ValidationResult ValidateMaterial(Material material)
    {
        if (string.IsNullOrWhiteSpace(material.Sku))
            return ValidationResult.Fail("Укажите артикул материала.");
        if (material.Sku.Trim().Length > 30)
            return ValidationResult.Fail("Артикул не должен превышать 30 символов.");
        if (string.IsNullOrWhiteSpace(material.MaterialName))
            return ValidationResult.Fail("Укажите наименование материала.");
        if (material.MaterialName.Trim().Length > 150)
            return ValidationResult.Fail("Наименование материала не должно превышать 150 символов.");
        if (material.IdCategory <= 0)
            return ValidationResult.Fail("Выберите категорию ТМЦ.");
        if (string.IsNullOrWhiteSpace(material.Unit))
            return ValidationResult.Fail("Укажите единицу измерения.");
        if (material.Unit.Trim().Length > 20)
            return ValidationResult.Fail("Единица измерения не должна превышать 20 символов.");
        if (material.MinStock < 0)
            return ValidationResult.Fail("Минимальный остаток не может быть отрицательным.");
        if (material.CurrentStock < 0)
            return ValidationResult.Fail("Текущий остаток не может быть отрицательным.");
        if (material.UnitPrice < 0)
            return ValidationResult.Fail("Цена за единицу не может быть отрицательной.");
        if (material.Description?.Trim().Length > 255)
            return ValidationResult.Fail("Описание не должно превышать 255 символов.");

        return ValidationResult.Ok();
    }

    public static ValidationResult ValidateSupplier(Supplier supplier)
    {
        if (string.IsNullOrWhiteSpace(supplier.SupplierName))
            return ValidationResult.Fail("Укажите наименование поставщика.");
        if (supplier.SupplierName.Trim().Length > 150)
            return ValidationResult.Fail("Наименование поставщика не должно превышать 150 символов.");
        if (!IsValidInn(supplier.Inn))
            return ValidationResult.Fail("ИНН должен содержать ровно 10 цифр (юрлицо) или 12 цифр (ИП).");
        if (!IsValidRating(supplier.Rating))
            return ValidationResult.Fail("Рейтинг поставщика должен быть от 1,00 до 5,00.");
        if (!IsValidEmail(supplier.Email))
            return ValidationResult.Fail("Указан некорректный адрес электронной почты.");
        if (supplier.Phone?.Trim().Length > 30)
            return ValidationResult.Fail("Телефон не должен превышать 30 символов.");
        if (supplier.ContactPerson?.Trim().Length > 120)
            return ValidationResult.Fail("ФИО контактного лица не должно превышать 120 символов.");
        if (supplier.Address?.Trim().Length > 200)
            return ValidationResult.Fail("Адрес не должен превышать 200 символов.");

        return ValidationResult.Ok();
    }

    public static ValidationResult ValidateDepartment(Department department)
    {
        if (string.IsNullOrWhiteSpace(department.DeptName))
            return ValidationResult.Fail("Укажите наименование подразделения.");
        if (department.DeptName.Trim().Length > 100)
            return ValidationResult.Fail("Наименование подразделения не должно превышать 100 символов.");
        if (string.IsNullOrWhiteSpace(department.HeadName))
            return ValidationResult.Fail("Укажите ФИО руководителя подразделения.");
        if (department.HeadName.Trim().Length > 120)
            return ValidationResult.Fail("ФИО руководителя не должно превышать 120 символов.");
        if (department.Phone?.Trim().Length > 30)
            return ValidationResult.Fail("Телефон не должен превышать 30 символов.");
        if (department.MonthlyBudget < 0)
            return ValidationResult.Fail("Месячный бюджет не может быть отрицательным.");

        return ValidationResult.Ok();
    }

    public static ValidationResult ValidateRequest(SupplyRequest request, IReadOnlyCollection<RequestItem> items)
    {
        if (string.IsNullOrWhiteSpace(request.RequestNumber))
            return ValidationResult.Fail("Укажите номер заявки.");
        if (request.RequestNumber.Trim().Length > 30)
            return ValidationResult.Fail("Номер заявки не должен превышать 30 символов.");
        if (request.IdDepartment <= 0)
            return ValidationResult.Fail("Выберите подразделение-заказчика.");
        if (request.NeededDate.Date < request.RequestDate.Date)
            return ValidationResult.Fail("Требуемая дата не может быть раньше даты заявки.");
        if (items.Count == 0)
            return ValidationResult.Fail("Добавьте хотя бы одну позицию в заявку.");

        foreach (var item in items)
        {
            if (item.IdMaterial <= 0)
                return ValidationResult.Fail("В позициях заявки указан некорректный материал.");
            if (item.QtyRequested <= 0)
                return ValidationResult.Fail("Запрашиваемое количество по каждой позиции должно быть больше нуля.");
            if (item.QtyIssued < 0 || item.QtyIssued > item.QtyRequested)
                return ValidationResult.Fail("Запрашиваемое количество не может быть меньше уже выданного.");
        }

        return ValidationResult.Ok();
    }

    public static ValidationResult ValidateOrder(PurchaseOrder order, IReadOnlyCollection<OrderItem> items)
    {
        if (string.IsNullOrWhiteSpace(order.OrderNumber))
            return ValidationResult.Fail("Укажите номер заказа.");
        if (order.OrderNumber.Trim().Length > 30)
            return ValidationResult.Fail("Номер заказа не должен превышать 30 символов.");
        if (order.IdSupplier <= 0)
            return ValidationResult.Fail("Выберите поставщика.");
        if (order.ExpectedDate.Date < order.OrderDate.Date)
            return ValidationResult.Fail("Плановая дата поставки не может быть раньше даты заказа.");
        if (items.Count == 0)
            return ValidationResult.Fail("Добавьте хотя бы одну позицию в заказ.");

        foreach (var item in items)
        {
            if (item.IdMaterial <= 0)
                return ValidationResult.Fail("В позициях заказа указан некорректный материал.");
            if (item.QtyOrdered <= 0)
                return ValidationResult.Fail("Заказываемое количество по каждой позиции должно быть больше нуля.");
            if (item.UnitPrice <= 0)
                return ValidationResult.Fail("Цена за единицу в заказе должна быть больше нуля.");
            if (item.QtyReceived < 0 || item.QtyReceived > item.QtyOrdered)
                return ValidationResult.Fail("Заказываемое количество не может быть меньше уже принятого.");
        }

        return ValidationResult.Ok();
    }

    public static ValidationResult ValidateMovement(StockMovement movement)
    {
        if (string.IsNullOrWhiteSpace(movement.DocNumber))
            return ValidationResult.Fail("Укажите номер первичного документа (накладной).");
        if (movement.DocNumber.Trim().Length > 40)
            return ValidationResult.Fail("Номер накладной не должен превышать 40 символов.");
        if (movement.MovementType is not ("Приход" or "Расход"))
            return ValidationResult.Fail("Тип операции должен быть «Приход» или «Расход».");
        if (movement.IdMaterial <= 0)
            return ValidationResult.Fail("Выберите материал.");
        if (movement.Quantity <= 0)
            return ValidationResult.Fail("Количество по операции должно быть больше нуля.");
        if (movement.UnitPrice < 0)
            return ValidationResult.Fail("Цена по операции не может быть отрицательной.");
        if (movement.Notes?.Trim().Length > 255)
            return ValidationResult.Fail("Примечание не должно превышать 255 символов.");

        return ValidationResult.Ok();
    }

    public static ValidationResult ValidatePassword(string? plainPassword)
    {
        if (string.IsNullOrEmpty(plainPassword))
            return ValidationResult.Fail("Укажите пароль.");
        if (plainPassword.Length < 6)
            return ValidationResult.Fail("Пароль должен содержать не менее 6 символов.");
        if (plainPassword.Length > 100)
            return ValidationResult.Fail("Пароль не должен превышать 100 символов.");
        return ValidationResult.Ok();
    }

    public static ValidationResult ValidateUser(User user, string? plainPassword, bool requirePassword)
    {
        if (string.IsNullOrWhiteSpace(user.Login))
            return ValidationResult.Fail("Укажите логин пользователя.");
        var login = user.Login.Trim();
        if (!LoginRegex().IsMatch(login))
            return ValidationResult.Fail("Логин должен содержать от 3 до 50 символов (латинские буквы, цифры, '_', '-', '.').");
        if (string.IsNullOrWhiteSpace(user.FullName))
            return ValidationResult.Fail("Укажите ФИО пользователя.");
        if (user.FullName.Trim().Length > 120)
            return ValidationResult.Fail("ФИО пользователя не должно превышать 120 символов.");
        if (user.IdRole <= 0)
            return ValidationResult.Fail("Выберите роль пользователя.");

        if (requirePassword || !string.IsNullOrEmpty(plainPassword))
        {
            return ValidatePassword(plainPassword);
        }

        return ValidationResult.Ok();
    }
}

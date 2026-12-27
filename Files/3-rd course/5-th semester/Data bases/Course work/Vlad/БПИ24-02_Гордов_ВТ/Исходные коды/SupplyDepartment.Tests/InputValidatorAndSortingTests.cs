using System.ComponentModel;
using MySqlConnector;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;
using Xunit;

namespace SupplyDepartment.Tests;

public sealed class InputValidatorAndSortingTests
{
    [Theory]
    [InlineData("7701234567", true)]
    [InlineData("246512345678", true)]
    [InlineData("123456789", false)]
    [InlineData("12345678901", false)]
    [InlineData("770123456A", false)]
    [InlineData("", false)]
    public void IsValidInn_Validates10And12DigitsOnly(string inn, bool expected)
    {
        Assert.Equal(expected, InputValidator.IsValidInn(inn));
    }

    [Theory]
    [InlineData(null, true)]
    [InlineData("", true)]
    [InlineData("supply@company.ru", true)]
    [InlineData("bad-email", false)]
    [InlineData("user@domain", false)]
    public void IsValidEmail_AllowsEmptyOrValidAddress(string? email, bool expected)
    {
        Assert.Equal(expected, InputValidator.IsValidEmail(email));
    }

    [Theory]
    [InlineData(1.00, true)]
    [InlineData(4.75, true)]
    [InlineData(5.00, true)]
    [InlineData(0.99, false)]
    [InlineData(5.01, false)]
    public void IsValidRating_EnforcesRange1To5(decimal rating, bool expected)
    {
        Assert.Equal(expected, InputValidator.IsValidRating(rating));
    }

    [Fact]
    public void SortableBindingList_SortsStringsAndDecimalsAscendingAndDescending()
    {
        var items = new SortableBindingList<MaterialStockView>(
        [
            new MaterialStockView { MaterialName = "Электрод МР-3", UnitPrice = 250m },
            new MaterialStockView { MaterialName = "Арматура А500С", UnitPrice = 62000m },
            new MaterialStockView { MaterialName = "Болт М12", UnitPrice = 45m }
        ]);

        var props = TypeDescriptor.GetProperties(typeof(MaterialStockView));
        var list = (IBindingList)items;

        list.ApplySort(props[nameof(MaterialStockView.MaterialName)]!, ListSortDirection.Ascending);
        Assert.Equal("Арматура А500С", items[0].MaterialName);
        Assert.Equal("Электрод МР-3", items[2].MaterialName);

        list.ApplySort(props[nameof(MaterialStockView.UnitPrice)]!, ListSortDirection.Descending);
        Assert.Equal(62000m, items[0].UnitPrice);
        Assert.Equal(45m, items[2].UnitPrice);
    }

    [Fact]
    public void BuildDeficitOrderItems_ProducesPositiveQuantitiesEvenAtMinBoundary()
    {
        var deficit = new List<MaterialStockView>
        {
            new()
            {
                IdMaterial = 1,
                Sku = "MAT-001",
                MaterialName = "Кабель",
                Unit = "м",
                MinStock = 100m,
                CurrentStock = 100m,
                IsDeficit = true,
                UnitPrice = 0m
            },
            new()
            {
                IdMaterial = 2,
                Sku = "MAT-002",
                MaterialName = "Перчатки",
                Unit = "шт",
                MinStock = 50m,
                CurrentStock = 10m,
                IsDeficit = true,
                UnitPrice = 120m
            }
        };

        var orderItems = OrderRepository.BuildDeficitOrderItems(deficit);

        Assert.Equal(2, orderItems.Count);
        Assert.Equal(50m, orderItems[0].QtyOrdered);
        Assert.Equal(1.00m, orderItems[0].UnitPrice);
        Assert.Equal(65m, orderItems[1].QtyOrdered);
        Assert.Equal(120m, orderItems[1].UnitPrice);
    }

    [Fact]
    public void DbErrorHelper_FormatException_PreservesInvalidOperationMessage()
    {
        var msg = DbErrorHelper.FormatException(new InvalidOperationException("Тестовое сообщение"));
        Assert.Equal("Тестовое сообщение", msg);
    }
}

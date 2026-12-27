namespace SupplyDepartment.App.UI;

/// <summary>
/// Элемент выпадающего списка ComboBox с типизированным значением и отображаемым текстом.
/// </summary>
public sealed class ComboItem<T>
{
    public T Value { get; }
    public string Text { get; }

    public ComboItem(T value, string text)
    {
        Value = value;
        Text = text;
    }

    public override string ToString() => Text;
}

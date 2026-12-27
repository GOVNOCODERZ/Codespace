using System.Collections;
using System.ComponentModel;

namespace SupplyDepartment.App.UI;

/// <summary>
/// Коллекция с поддержкой сортировки по клику на заголовок столбца DataGridView.
/// </summary>
public sealed class SortableBindingList<T> : BindingList<T>
{
    private bool _isSorted;
    private ListSortDirection _sortDirection = ListSortDirection.Ascending;
    private PropertyDescriptor? _sortProperty;

    public SortableBindingList()
    {
    }

    public SortableBindingList(IEnumerable<T> items)
        : base(items.ToList())
    {
    }

    protected override bool SupportsSortingCore => true;
    protected override bool IsSortedCore => _isSorted;
    protected override ListSortDirection SortDirectionCore => _sortDirection;
    protected override PropertyDescriptor? SortPropertyCore => _sortProperty;

    protected override void ApplySortCore(PropertyDescriptor prop, ListSortDirection direction)
    {
        if (Items is not List<T> list)
        {
            return;
        }

        list.Sort((x, y) =>
        {
            var xVal = prop.GetValue(x);
            var yVal = prop.GetValue(y);
            var result = CompareValues(xVal, yVal);
            return direction == ListSortDirection.Ascending ? result : -result;
        });

        _sortProperty = prop;
        _sortDirection = direction;
        _isSorted = true;

        OnListChanged(new ListChangedEventArgs(ListChangedType.Reset, -1));
    }

    protected override void RemoveSortCore()
    {
        _isSorted = false;
        _sortProperty = null;
    }

    private static int CompareValues(object? x, object? y)
    {
        if (ReferenceEquals(x, y))
        {
            return 0;
        }

        if (x is null)
        {
            return -1;
        }

        if (y is null)
        {
            return 1;
        }

        if (x is string sx && y is string sy)
        {
            return StringComparer.CurrentCultureIgnoreCase.Compare(sx, sy);
        }

        if (x is IComparable comparable)
        {
            return comparable.CompareTo(y);
        }

        return Comparer.Default.Compare(x.ToString(), y.ToString());
    }
}

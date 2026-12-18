using System.Reflection;

namespace SupplyDepartment.App.UI;

/// <summary>
/// Единые цвета, стили таблиц и фабричные методы элементов интерфейса.
/// </summary>
public static class UiHelper
{
    public static readonly Color PrimaryBlue = Color.FromArgb(37, 99, 235);
    public static readonly Color SuccessGreen = Color.FromArgb(22, 163, 74);
    public static readonly Color WarningAmber = Color.FromArgb(217, 119, 6);
    public static readonly Color DangerRed = Color.FromArgb(220, 38, 38);
    public static readonly Color SecondaryBg = Color.FromArgb(241, 245, 249);
    public static readonly Color CanvasBg = Color.FromArgb(248, 250, 252);
    public static readonly Color BorderColor = Color.FromArgb(226, 232, 240);
    public static readonly Color DarkSlate = Color.FromArgb(30, 41, 59);
    public static readonly Color MutedText = Color.FromArgb(71, 85, 105);

    public static readonly Color DeficitCriticalBack = Color.FromArgb(254, 226, 226);
    public static readonly Color DeficitCriticalFore = Color.FromArgb(153, 27, 27);
    public static readonly Color DeficitWarningBack = Color.FromArgb(254, 243, 199);
    public static readonly Color DeficitWarningFore = Color.FromArgb(146, 64, 14);

    public static void ConfigureGrid(DataGridView grid)
    {
        grid.AutoGenerateColumns = false;
        grid.AllowUserToAddRows = false;
        grid.AllowUserToDeleteRows = false;
        grid.AllowUserToResizeRows = false;
        grid.ReadOnly = true;
        grid.SelectionMode = DataGridViewSelectionMode.FullRowSelect;
        grid.MultiSelect = false;
        grid.RowHeadersVisible = false;
        grid.BackgroundColor = Color.White;
        grid.BorderStyle = BorderStyle.FixedSingle;
        grid.CellBorderStyle = DataGridViewCellBorderStyle.SingleHorizontal;
        grid.GridColor = BorderColor;
        grid.EnableHeadersVisualStyles = false;
        grid.ColumnHeadersBorderStyle = DataGridViewHeaderBorderStyle.Single;
        grid.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing;
        grid.ColumnHeadersHeight = 34;
        grid.RowTemplate.Height = 28;

        grid.ColumnHeadersDefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = SecondaryBg,
            ForeColor = DarkSlate,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold),
            SelectionBackColor = SecondaryBg,
            SelectionForeColor = DarkSlate,
            Padding = new Padding(6, 0, 6, 0)
        };

        grid.DefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = Color.White,
            ForeColor = DarkSlate,
            SelectionBackColor = Color.FromArgb(219, 234, 254),
            SelectionForeColor = DarkSlate,
            Padding = new Padding(6, 0, 6, 0)
        };

        grid.AlternatingRowsDefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = Color.FromArgb(248, 250, 252),
            ForeColor = DarkSlate,
            SelectionBackColor = Color.FromArgb(219, 234, 254),
            SelectionForeColor = DarkSlate,
            Padding = new Padding(6, 0, 6, 0)
        };

        typeof(DataGridView)
            .GetProperty("DoubleBuffered", BindingFlags.Instance | BindingFlags.NonPublic)
            ?.SetValue(grid, true);

        grid.DataError += (_, e) => { e.ThrowException = false; };
    }

    public static DataGridViewTextBoxColumn AddColumn(
        DataGridView grid,
        string propertyName,
        string headerText,
        int width,
        DataGridViewContentAlignment alignment = DataGridViewContentAlignment.MiddleLeft,
        string? format = null,
        bool fill = false)
    {
        var col = new DataGridViewTextBoxColumn
        {
            DataPropertyName = propertyName,
            Name = propertyName,
            HeaderText = headerText,
            Width = width,
            MinimumWidth = Math.Min(width, 60),
            SortMode = DataGridViewColumnSortMode.Automatic,
            AutoSizeMode = fill ? DataGridViewAutoSizeColumnMode.Fill : DataGridViewAutoSizeColumnMode.None,
            DefaultCellStyle = new DataGridViewCellStyle
            {
                Alignment = alignment,
                Format = format ?? string.Empty
            }
        };

        grid.Columns.Add(col);
        return col;
    }

    public static Button CreateButton(
        string text,
        Color backColor,
        Color foreColor,
        int width = 130,
        int height = 32)
    {
        var btn = new Button
        {
            Text = text,
            Size = new Size(width, height),
            BackColor = backColor,
            ForeColor = foreColor,
            FlatStyle = FlatStyle.Flat,
            Cursor = Cursors.Hand,
            Font = new Font("Segoe UI", 9f, FontStyle.Regular)
        };
        btn.FlatAppearance.BorderSize = 0;
        return btn;
    }

    public static Button CreateSecondaryButton(string text, int width = 115, int height = 32)
    {
        var btn = new Button
        {
            Text = text,
            Size = new Size(width, height),
            BackColor = SecondaryBg,
            ForeColor = DarkSlate,
            FlatStyle = FlatStyle.Flat,
            Cursor = Cursors.Hand,
            Font = new Font("Segoe UI", 9f, FontStyle.Regular)
        };
        btn.FlatAppearance.BorderColor = Color.FromArgb(203, 213, 225);
        btn.FlatAppearance.BorderSize = 1;
        return btn;
    }

    public static void SetNumericValue(NumericUpDown control, decimal value)
    {
        var clamped = Math.Clamp(value, control.Minimum, control.Maximum);
        control.Value = clamped;
    }

    public static void ApplyStatusCellStyle(DataGridViewCellStyle style, string? status)
    {
        if (string.IsNullOrWhiteSpace(status))
        {
            return;
        }

        switch (status)
        {
            case "Выполнена":
            case "Поставлен":
            case "Приход":
                style.BackColor = Color.FromArgb(220, 252, 231);
                style.ForeColor = Color.FromArgb(22, 101, 52);
                style.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
                break;

            case "Согласована":
            case "Отправлен":
                style.BackColor = Color.FromArgb(219, 234, 254);
                style.ForeColor = Color.FromArgb(30, 64, 175);
                style.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
                break;

            case "В закупке":
            case "Частично поставлен":
                style.BackColor = DeficitWarningBack;
                style.ForeColor = DeficitWarningFore;
                style.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
                break;

            case "Отклонена":
            case "Отменён":
            case "Расход":
                style.BackColor = DeficitCriticalBack;
                style.ForeColor = DeficitCriticalFore;
                style.Font = new Font("Segoe UI", 9f, FontStyle.Bold);
                break;
        }
    }
}

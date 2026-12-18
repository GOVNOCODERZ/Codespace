using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Диалог управления справочником категорий ТМЦ.
/// </summary>
public sealed class CategoriesForm : Form
{
    private readonly MaterialRepository _repo;
    private readonly DataGridView _grid;
    private readonly TextBox _txtName;
    private readonly TextBox _txtDescription;
    private readonly Button _btnAdd;
    private readonly Button _btnUpdate;
    private readonly Button _btnDelete;
    private readonly Button _btnClear;
    private readonly Button _btnClose;

    private int? _selectedId;
    private bool _isBinding;

    public CategoriesForm(DbConnectionFactory factory)
    {
        _repo = new MaterialRepository(factory);

        Text = "Справочник категорий ТМЦ";
        Size = new Size(720, 480);
        MinimumSize = new Size(640, 420);
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.Sizable;
        Font = new Font("Segoe UI", 9.5f);
        BackColor = Color.White;

        _grid = new DataGridView { Dock = DockStyle.Fill };
        UiHelper.ConfigureGrid(_grid);
        UiHelper.AddColumn(_grid, nameof(MaterialCategory.IdCategory), "ID", 55, DataGridViewContentAlignment.MiddleRight);
        UiHelper.AddColumn(_grid, nameof(MaterialCategory.CategoryName), "Наименование категории", 230);
        UiHelper.AddColumn(_grid, nameof(MaterialCategory.Description), "Описание", 300, fill: true);
        _grid.SelectionChanged += Grid_SelectionChanged;

        var editPanel = new Panel
        {
            Dock = DockStyle.Bottom,
            Height = 155,
            Padding = new Padding(14, 10, 14, 10),
            BackColor = UiHelper.CanvasBg
        };

        var lblName = new Label { Text = "Наименование *:", Location = new Point(14, 14), Size = new Size(130, 22) };
        _txtName = new TextBox { Location = new Point(150, 11), Width = 530, MaxLength = 80, Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right };

        var lblDesc = new Label { Text = "Описание:", Location = new Point(14, 48), Size = new Size(130, 22) };
        _txtDescription = new TextBox
        {
            Location = new Point(150, 45),
            Size = new Size(530, 48),
            Multiline = true,
            MaxLength = 255,
            Anchor = AnchorStyles.Top | AnchorStyles.Left | AnchorStyles.Right
        };

        _btnAdd = UiHelper.CreateButton("Добавить", UiHelper.SuccessGreen, Color.White, 110);
        _btnAdd.Location = new Point(14, 106);
        _btnAdd.Click += BtnAdd_Click;

        _btnUpdate = UiHelper.CreateButton("Сохранить", UiHelper.PrimaryBlue, Color.White, 115);
        _btnUpdate.Location = new Point(132, 106);
        _btnUpdate.Click += BtnUpdate_Click;

        _btnDelete = UiHelper.CreateButton("Удалить", UiHelper.DangerRed, Color.White, 105);
        _btnDelete.Location = new Point(255, 106);
        _btnDelete.Click += BtnDelete_Click;

        _btnClear = UiHelper.CreateSecondaryButton("Очистить", 100);
        _btnClear.Location = new Point(368, 106);
        _btnClear.Click += (_, _) => ClearSelection();

        _btnClose = UiHelper.CreateSecondaryButton("Закрыть", 100);
        _btnClose.Location = new Point(580, 106);
        _btnClose.Anchor = AnchorStyles.Top | AnchorStyles.Right;
        _btnClose.DialogResult = DialogResult.OK;

        editPanel.Controls.AddRange(
        [
            lblName, _txtName,
            lblDesc, _txtDescription,
            _btnAdd, _btnUpdate, _btnDelete, _btnClear, _btnClose
        ]);

        Controls.Add(_grid);
        Controls.Add(editPanel);

        CancelButton = _btnClose;
        LoadCategories();
    }

    private void LoadCategories(int? selectId = null)
    {
        try
        {
            _isBinding = true;
            var list = _repo.GetCategories();
            _grid.DataSource = new SortableBindingList<MaterialCategory>(list);

            if (selectId.HasValue)
            {
                foreach (DataGridViewRow row in _grid.Rows)
                {
                    if (row.DataBoundItem is MaterialCategory cat && cat.IdCategory == selectId.Value)
                    {
                        row.Selected = true;
                        break;
                    }
                }
            }
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка загрузки категорий");
        }
        finally
        {
            _isBinding = false;
            SyncSelectionToInputs();
        }
    }

    private void Grid_SelectionChanged(object? sender, EventArgs e)
    {
        if (!_isBinding)
        {
            SyncSelectionToInputs();
        }
    }

    private void SyncSelectionToInputs()
    {
        if (_grid.CurrentRow?.DataBoundItem is MaterialCategory cat)
        {
            _selectedId = cat.IdCategory;
            _txtName.Text = cat.CategoryName;
            _txtDescription.Text = cat.Description ?? string.Empty;
            _btnUpdate.Enabled = true;
            _btnDelete.Enabled = true;
        }
        else
        {
            _selectedId = null;
            _btnUpdate.Enabled = false;
            _btnDelete.Enabled = false;
        }
    }

    private void ClearSelection()
    {
        _grid.ClearSelection();
        _selectedId = null;
        _txtName.Clear();
        _txtDescription.Clear();
        _btnUpdate.Enabled = false;
        _btnDelete.Enabled = false;
        _txtName.Focus();
    }

    private void BtnAdd_Click(object? sender, EventArgs e)
    {
        var category = new MaterialCategory
        {
            CategoryName = _txtName.Text.Trim(),
            Description = InputValidator.NullIfWhiteSpace(_txtDescription.Text)
        };

        var validation = InputValidator.ValidateCategory(category);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            var newId = _repo.CreateCategory(category);
            LoadCategories(newId);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка добавления категории");
        }
    }

    private void BtnUpdate_Click(object? sender, EventArgs e)
    {
        if (!_selectedId.HasValue)
        {
            return;
        }

        var category = new MaterialCategory
        {
            IdCategory = _selectedId.Value,
            CategoryName = _txtName.Text.Trim(),
            Description = InputValidator.NullIfWhiteSpace(_txtDescription.Text)
        };

        var validation = InputValidator.ValidateCategory(category);
        if (!validation.IsValid)
        {
            MessageBox.Show(this, validation.Error, "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            _repo.UpdateCategory(category);
            LoadCategories(category.IdCategory);
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка обновления категории");
        }
    }

    private void BtnDelete_Click(object? sender, EventArgs e)
    {
        if (_grid.CurrentRow?.DataBoundItem is not MaterialCategory cat)
        {
            return;
        }

        var confirm = MessageBox.Show(
            this,
            $"Удалить категорию «{cat.CategoryName}»?",
            "Подтверждение удаления",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question);

        if (confirm != DialogResult.Yes)
        {
            return;
        }

        try
        {
            _repo.DeleteCategory(cat.IdCategory);
            ClearSelection();
            LoadCategories();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка удаления категории");
        }
    }
}

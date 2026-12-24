using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог выдачи ТМЦ со склада по позиции заявки (вызов sp_issue_material_for_request).
/// </summary>
public sealed class IssueMaterialForm : Form
{
    private readonly DbConnectionFactory _factory;
    private readonly RequestRepository _repo;
    private readonly RequestItem _item;
    private readonly int _idUser;

    private readonly NumericUpDown _numQty;
    private readonly TextBox _txtDocNumber;
    private readonly TextBox _txtNotes;
    private readonly CheckBox _chkOpenInvoice;
    private readonly Button _btnIssue;
    private readonly Button _btnCancel;

    public IssueMaterialForm(
        DbConnectionFactory factory,
        SupplyRequestFullView request,
        RequestItem item,
        int idUser)
    {
        _factory = factory;
        _repo = new RequestRepository(factory);
        _item = item;
        _idUser = idUser;

        Text = "Выдача ТМЦ со склада по заявке";
        Size = new Size(510, 421);
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        Font = new Font("Segoe UI", 9.5f);
        BackColor = Color.White;

        var infoPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 148,
            Padding = new Padding(16, 12, 16, 10),
            BackColor = UiHelper.CanvasBg
        };

        var lblHeader = new Label
        {
            Text = $"Заявка {request.RequestNumber} ({request.DeptName})",
            Font = new Font("Segoe UI", 10.5f, FontStyle.Bold),
            ForeColor = UiHelper.DarkSlate,
            Location = new Point(16, 10),
            Size = new Size(460, 24)
        };

        var lblMat = new Label
        {
            Text = $"Материал: [{item.MaterialSku}] {item.MaterialName} ({item.Unit})",
            Location = new Point(16, 40),
            Size = new Size(460, 22)
        };

        var lblReq = new Label
        {
            Text = $"Запрошено: {item.QtyRequested:N3}   |   Выдано: {item.QtyIssued:N3}   |   Осталось: {item.QtyRemaining:N3}",
            Location = new Point(16, 68),
            Size = new Size(460, 22)
        };

        var stockLow = item.CurrentStock < item.QtyRemaining;
        var lblStock = new Label
        {
            Text = $"Текущий остаток на складе: {item.CurrentStock:N3} {item.Unit}" +
                   (stockLow ? " (недостаточно для полной выдачи!)" : string.Empty),
            Location = new Point(16, 96),
            Size = new Size(460, 36),
            ForeColor = stockLow ? UiHelper.DeficitCriticalFore : UiHelper.SuccessGreen,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold)
        };

        infoPanel.Controls.AddRange([lblHeader, lblMat, lblReq, lblStock]);

        var formPanel = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 2,
            Padding = new Padding(16, 12, 16, 8)
        };
        formPanel.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 165));
        formPanel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));

        // Намеренно не ограничиваем Maximum текущим остатком, чтобы триггер БД tr_stock_movements_bi мог показать ошибку нехватки остатка.
        _numQty = new NumericUpDown
        {
            Dock = DockStyle.Fill,
            DecimalPlaces = 3,
            Minimum = 0.001m,
            Maximum = 999999999m,
            Increment = 1m
        };
        UiHelper.SetNumericValue(_numQty, item.QtyRemaining > 0 ? item.QtyRemaining : 1m);

        _txtDocNumber = new TextBox
        {
            Dock = DockStyle.Fill,
            MaxLength = 40,
            PlaceholderText = "Авто (если оставить пустым)"
        };

        _txtNotes = new TextBox
        {
            Dock = DockStyle.Fill,
            Multiline = true,
            Height = 52,
            MaxLength = 255,
            Text = $"Выдача по заявке {request.RequestNumber}"
        };

        _chkOpenInvoice = new CheckBox
        {
            Text = "Открыть накладную после проведения",
            Dock = DockStyle.Fill,
            Checked = true
        };

        AddRow(formPanel, 0, "Количество к выдаче *:", _numQty);
        AddRow(formPanel, 1, "Номер накладной:", _txtDocNumber);
        AddRow(formPanel, 2, "Примечание:", _txtNotes, 58);
        AddRow(formPanel, 3, string.Empty, _chkOpenInvoice, 30);

        var buttonsPanel = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 52,
            FlowDirection = FlowDirection.RightToLeft,
            Padding = new Padding(16, 8, 16, 10),
            BackColor = UiHelper.CanvasBg
        };

        _btnCancel = UiHelper.CreateSecondaryButton("Отмена", 110);
        _btnCancel.DialogResult = DialogResult.Cancel;

        _btnIssue = UiHelper.CreateButton("Выдать со склада", UiHelper.SuccessGreen, Color.White, 155);
        _btnIssue.Click += BtnIssue_Click;

        buttonsPanel.Controls.Add(_btnCancel);
        buttonsPanel.Controls.Add(_btnIssue);

        Controls.Add(formPanel);
        Controls.Add(infoPanel);
        Controls.Add(buttonsPanel);

        AcceptButton = _btnIssue;
        CancelButton = _btnCancel;
    }

    private void BtnIssue_Click(object? sender, EventArgs e)
    {
        if (_numQty.Value <= 0)
        {
            MessageBox.Show(this, "Выдаваемое количество должно быть больше нуля.", "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            _repo.IssueMaterialForRequest(
                _item.IdRequestItem,
                _numQty.Value,
                _idUser,
                _txtDocNumber.Text,
                _txtNotes.Text);

            if (_chkOpenInvoice.Checked)
            {
                var docNum = _txtDocNumber.Text.Trim();
                if (string.IsNullOrEmpty(docNum))
                {
                    docNum = new MovementRepository(_factory).GetLastDocNumberByUser(_idUser, "Расход") ?? string.Empty;
                }

                if (!string.IsNullOrEmpty(docNum))
                {
                    InvoiceLauncher.ShowInvoice(this, _factory, docNum, "Расход");
                }
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка выдачи со склада");
        }
    }

    private static void AddRow(TableLayoutPanel panel, int rowIndex, string labelText, Control control, int rowHeight = 36)
    {
        panel.RowStyles.Add(new RowStyle(SizeType.Absolute, rowHeight));
        var lbl = new Label
        {
            Text = labelText,
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = UiHelper.DarkSlate
        };
        panel.Controls.Add(lbl, 0, rowIndex);
        panel.Controls.Add(control, 1, rowIndex);
    }
}

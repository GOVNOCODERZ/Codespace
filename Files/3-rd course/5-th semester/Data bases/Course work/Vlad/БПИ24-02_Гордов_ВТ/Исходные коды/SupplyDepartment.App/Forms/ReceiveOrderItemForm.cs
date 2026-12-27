using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Модальный диалог приёмки поставки по позиции заказа (вызов sp_receive_order_item).
/// </summary>
public sealed class ReceiveOrderItemForm : Form
{
    private readonly DbConnectionFactory _factory;
    private readonly OrderRepository _repo;
    private readonly OrderItem _item;
    private readonly int _idUser;

    private readonly NumericUpDown _numQty;
    private readonly TextBox _txtDocNumber;
    private readonly TextBox _txtNotes;
    private readonly CheckBox _chkOpenInvoice;
    private readonly Button _btnReceive;
    private readonly Button _btnCancel;

    public ReceiveOrderItemForm(
        DbConnectionFactory factory,
        PurchaseOrderFullView order,
        OrderItem item,
        int idUser)
    {
        _factory = factory;
        _repo = new OrderRepository(factory);
        _item = item;
        _idUser = idUser;

        Text = "Приёмка поставки на склад";
        Size = new Size(510, 406);
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        Font = new Font("Segoe UI", 9.5f);
        BackColor = Color.White;

        var infoPanel = new Panel
        {
            Dock = DockStyle.Top,
            Height = 132,
            Padding = new Padding(16, 12, 16, 10),
            BackColor = UiHelper.CanvasBg
        };

        var lblHeader = new Label
        {
            Text = $"Заказ {order.OrderNumber} — {order.SupplierName}",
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

        var lblQtyInfo = new Label
        {
            Text = $"Заказано: {item.QtyOrdered:N3}   |   Принято: {item.QtyReceived:N3}   |   Осталось: {item.QtyRemaining:N3}",
            Location = new Point(16, 68),
            Size = new Size(460, 22),
            Font = new Font("Segoe UI", 9f, FontStyle.Bold),
            ForeColor = UiHelper.PrimaryBlue
        };

        var lblPrice = new Label
        {
            Text = $"Закупочная цена: {item.UnitPrice:N2} руб. / {item.Unit}",
            Location = new Point(16, 96),
            Size = new Size(460, 22),
            ForeColor = UiHelper.MutedText
        };

        infoPanel.Controls.AddRange([lblHeader, lblMat, lblQtyInfo, lblPrice]);

        var formPanel = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 2,
            Padding = new Padding(16, 12, 16, 8)
        };
        formPanel.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 165));
        formPanel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));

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
            Text = $"Приёмка поставки по заказу {order.OrderNumber}"
        };

        _chkOpenInvoice = new CheckBox
        {
            Text = "Открыть накладную после проведения",
            Dock = DockStyle.Fill,
            Checked = true
        };

        AddRow(formPanel, 0, "Количество к приёмке *:", _numQty);
        AddRow(formPanel, 1, "Номер приходной накл.:", _txtDocNumber);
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

        _btnReceive = UiHelper.CreateButton("Принять на склад", UiHelper.SuccessGreen, Color.White, 155);
        _btnReceive.Click += BtnReceive_Click;

        buttonsPanel.Controls.Add(_btnCancel);
        buttonsPanel.Controls.Add(_btnReceive);

        Controls.Add(formPanel);
        Controls.Add(infoPanel);
        Controls.Add(buttonsPanel);

        AcceptButton = _btnReceive;
        CancelButton = _btnCancel;
    }

    private void BtnReceive_Click(object? sender, EventArgs e)
    {
        if (_numQty.Value <= 0)
        {
            MessageBox.Show(this, "Принимаемое количество должно быть больше нуля.", "Проверка данных", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }

        try
        {
            _repo.ReceiveOrderItem(
                _item.IdOrderItem,
                _numQty.Value,
                _idUser,
                _txtDocNumber.Text,
                _txtNotes.Text);

            if (_chkOpenInvoice.Checked)
            {
                var docNum = _txtDocNumber.Text.Trim();
                if (string.IsNullOrEmpty(docNum))
                {
                    docNum = new MovementRepository(_factory).GetLastDocNumberByUser(_idUser, "Приход") ?? string.Empty;
                }

                if (!string.IsNullOrEmpty(docNum))
                {
                    InvoiceLauncher.ShowInvoice(this, _factory, docNum, "Приход");
                }
            }

            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            DbErrorHelper.ShowError(this, ex, "Ошибка приёмки поставки");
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

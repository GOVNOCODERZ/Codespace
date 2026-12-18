using SupplyDepartment.App.Data;
using SupplyDepartment.App.Services;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Форма настройки параметров подключения к MySQL 5.7 (сохранение в appsettings.json).
/// </summary>
public sealed class ConnectionSettingsForm : Form
{
    private readonly DbConnectionFactory _factory;

    private readonly TextBox _txtServer;
    private readonly NumericUpDown _numPort;
    private readonly TextBox _txtDatabase;
    private readonly TextBox _txtUser;
    private readonly TextBox _txtPassword;
    private readonly Label _lblStatus;
    private readonly Button _btnTest;
    private readonly Button _btnSave;
    private readonly Button _btnCancel;

    public ConnectionSettingsForm(DbConnectionFactory factory)
    {
        _factory = factory;

        Text = "Настройки подключения к MySQL";
        Size = new Size(460, 340);
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        Font = new Font("Segoe UI", 9.5f);

        var lblHeader = new Label
        {
            Text = "Параметры подключения к серверу MySQL 5.7",
            Font = new Font("Segoe UI", 11f, FontStyle.Bold),
            Location = new Point(20, 15),
            AutoSize = true
        };

        var lblServer = new Label { Text = "Сервер (Host):", Location = new Point(20, 55), Width = 130 };
        _txtServer = new TextBox { Location = new Point(160, 52), Width = 260 };

        var lblPort = new Label { Text = "Порт:", Location = new Point(20, 90), Width = 130 };
        _numPort = new NumericUpDown
        {
            Location = new Point(160, 87),
            Width = 100,
            Minimum = 1,
            Maximum = 65535,
            Value = 3306
        };

        var lblDatabase = new Label { Text = "База данных:", Location = new Point(20, 125), Width = 130 };
        _txtDatabase = new TextBox { Location = new Point(160, 122), Width = 260 };

        var lblUser = new Label { Text = "Пользователь:", Location = new Point(20, 160), Width = 130 };
        _txtUser = new TextBox { Location = new Point(160, 157), Width = 260 };

        var lblPassword = new Label { Text = "Пароль:", Location = new Point(20, 195), Width = 130 };
        _txtPassword = new TextBox { Location = new Point(160, 192), Width = 260, UseSystemPasswordChar = true };

        _lblStatus = new Label
        {
            Text = string.Empty,
            Location = new Point(20, 228),
            Size = new Size(400, 24),
            ForeColor = Color.DimGray
        };

        _btnTest = new Button
        {
            Text = "Проверить",
            Location = new Point(20, 260),
            Size = new Size(120, 32)
        };
        _btnTest.Click += BtnTest_Click;

        _btnSave = new Button
        {
            Text = "Сохранить",
            Location = new Point(210, 260),
            Size = new Size(100, 32),
            BackColor = Color.SteelBlue,
            ForeColor = Color.White,
            FlatStyle = FlatStyle.Flat
        };
        _btnSave.Click += BtnSave_Click;

        _btnCancel = new Button
        {
            Text = "Отмена",
            Location = new Point(320, 260),
            Size = new Size(100, 32),
            DialogResult = DialogResult.Cancel
        };

        AcceptButton = _btnSave;
        CancelButton = _btnCancel;

        Controls.AddRange(
        [
            lblHeader,
            lblServer, _txtServer,
            lblPort, _numPort,
            lblDatabase, _txtDatabase,
            lblUser, _txtUser,
            lblPassword, _txtPassword,
            _lblStatus,
            _btnTest, _btnSave, _btnCancel
        ]);

        LoadSettings();
    }

    private void LoadSettings()
    {
        var s = _factory.GetSettings();
        _txtServer.Text = s.Server;
        _numPort.Value = Math.Clamp(s.Port, 1, 65535);
        _txtDatabase.Text = s.Database;
        _txtUser.Text = s.UserId;
        _txtPassword.Text = s.Password;
    }

    private DbConnectionSettings BuildSettings() => new()
    {
        Server = _txtServer.Text.Trim(),
        Port = (uint)_numPort.Value,
        Database = _txtDatabase.Text.Trim(),
        UserId = _txtUser.Text.Trim(),
        Password = _txtPassword.Text,
        CharSet = "utf8mb4"
    };

    private bool ValidateInputs()
    {
        if (string.IsNullOrWhiteSpace(_txtServer.Text) ||
            string.IsNullOrWhiteSpace(_txtDatabase.Text) ||
            string.IsNullOrWhiteSpace(_txtUser.Text))
        {
            MessageBox.Show(
                "Заполните поля «Сервер», «База данных» и «Пользователь».",
                "Проверка данных",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
            return false;
        }

        return true;
    }

    private void BtnTest_Click(object? sender, EventArgs e)
    {
        if (!ValidateInputs())
        {
            return;
        }

        Cursor = Cursors.WaitCursor;
        try
        {
            var connStr = BuildSettings().ToConnectionString();
            var ok = DbConnectionFactory.TestConnection(connStr, out var message);
            _lblStatus.ForeColor = ok ? Color.ForestGreen : Color.Firebrick;
            _lblStatus.Text = message;
        }
        finally
        {
            Cursor = Cursors.Default;
        }
    }

    private void BtnSave_Click(object? sender, EventArgs e)
    {
        if (!ValidateInputs())
        {
            return;
        }

        try
        {
            _factory.SaveSettings(BuildSettings());
            DialogResult = DialogResult.OK;
            Close();
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                $"Не удалось сохранить настройки: {ex.Message}",
                "Ошибка сохранения",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
        }
    }
}

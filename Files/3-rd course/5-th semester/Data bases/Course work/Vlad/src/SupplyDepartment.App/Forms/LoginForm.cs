using MySqlConnector;
using SupplyDepartment.App.Data;
using SupplyDepartment.App.Models;
using SupplyDepartment.App.Services;

namespace SupplyDepartment.App.Forms;

/// <summary>
/// Форма авторизации пользователя с переходом к настройкам подключения к БД.
/// </summary>
public sealed class LoginForm : Form
{
    private readonly DbConnectionFactory _factory;

    private readonly TextBox _txtLogin;
    private readonly TextBox _txtPassword;
    private readonly CheckBox _chkShowPassword;
    private readonly Button _btnLogin;
    private readonly Button _btnSettings;
    private readonly Button _btnCancel;

    public User? AuthenticatedUser { get; private set; }

    public LoginForm(DbConnectionFactory factory)
    {
        _factory = factory;

        Text = "Отдел снабжения — Авторизация";
        Size = new Size(420, 290);
        StartPosition = FormStartPosition.CenterScreen;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = false;
        MinimizeBox = false;
        Font = new Font("Segoe UI", 9.5f);

        var lblTitle = new Label
        {
            Text = "Информационная система «Отдел снабжения»",
            Font = new Font("Segoe UI", 11.5f, FontStyle.Bold),
            TextAlign = ContentAlignment.MiddleCenter,
            Dock = DockStyle.Top,
            Height = 48
        };

        var lblSubtitle = new Label
        {
            Text = "Введите учётные данные для входа в систему",
            ForeColor = Color.DimGray,
            TextAlign = ContentAlignment.MiddleCenter,
            Location = new Point(20, 48),
            Size = new Size(365, 22)
        };

        var lblLogin = new Label { Text = "Логин:", Location = new Point(30, 86), Width = 80 };
        _txtLogin = new TextBox { Location = new Point(120, 83), Width = 250 };

        var lblPassword = new Label { Text = "Пароль:", Location = new Point(30, 122), Width = 80 };
        _txtPassword = new TextBox
        {
            Location = new Point(120, 119),
            Width = 250,
            UseSystemPasswordChar = true
        };

        _chkShowPassword = new CheckBox
        {
            Text = "Показать пароль",
            Location = new Point(120, 150),
            AutoSize = true
        };
        _chkShowPassword.CheckedChanged += (_, _) =>
        {
            _txtPassword.UseSystemPasswordChar = !_chkShowPassword.Checked;
        };

        _btnLogin = new Button
        {
            Text = "Войти",
            Location = new Point(120, 188),
            Size = new Size(120, 34),
            BackColor = Color.SteelBlue,
            ForeColor = Color.White,
            FlatStyle = FlatStyle.Flat
        };
        _btnLogin.Click += BtnLogin_Click;

        _btnCancel = new Button
        {
            Text = "Выход",
            Location = new Point(250, 188),
            Size = new Size(120, 34),
            DialogResult = DialogResult.Cancel
        };

        _btnSettings = new Button
        {
            Text = "Настройки БД...",
            Location = new Point(30, 188),
            Size = new Size(82, 34),
            Font = new Font("Segoe UI", 8.25f)
        };
        _btnSettings.Click += BtnSettings_Click;

        AcceptButton = _btnLogin;
        CancelButton = _btnCancel;

        Controls.AddRange(
        [
            lblTitle,
            lblSubtitle,
            lblLogin, _txtLogin,
            lblPassword, _txtPassword,
            _chkShowPassword,
            _btnSettings, _btnLogin, _btnCancel
        ]);
    }

    private void BtnSettings_Click(object? sender, EventArgs e)
    {
        using var form = new ConnectionSettingsForm(_factory);
        form.ShowDialog(this);
    }

    private void BtnLogin_Click(object? sender, EventArgs e)
    {
        var login = _txtLogin.Text.Trim();
        var password = _txtPassword.Text;

        if (string.IsNullOrWhiteSpace(login) || string.IsNullOrEmpty(password))
        {
            MessageBox.Show(
                "Введите логин и пароль.",
                "Авторизация",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
            return;
        }

        Cursor = Cursors.WaitCursor;
        try
        {
            var repo = new AuthRepository(_factory);
            var result = repo.AuthenticateDetailed(login, password);
            if (result.Status != AuthStatus.Success || result.User is null)
            {
                MessageBox.Show(
                    result.Message,
                    "Ошибка входа",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Warning);
                _txtPassword.SelectAll();
                _txtPassword.Focus();
                return;
            }

            AuthenticatedUser = result.User;
            DialogResult = DialogResult.OK;
            Close();
        }
        catch (MySqlException ex)
        {
            MessageBox.Show(
                $"Не удалось подключиться к базе данных MySQL.\n{ex.Message}\n\nПроверьте параметры в разделе «Настройки БД...».",
                "Ошибка подключения к БД",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                $"Непредвиденная ошибка при входе: {ex.Message}",
                "Ошибка",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
        }
        finally
        {
            Cursor = Cursors.Default;
        }
    }
}

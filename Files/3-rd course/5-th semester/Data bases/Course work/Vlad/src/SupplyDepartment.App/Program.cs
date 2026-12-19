using SupplyDepartment.App.Data;
using SupplyDepartment.App.Forms;
using SupplyDepartment.App.Services;
using SupplyDepartment.App.UI;

namespace SupplyDepartment.App;

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.ThreadException += (_, args) =>
            DbErrorHelper.ShowError(null, args.Exception, "Непредвиденная ошибка приложения");

        var connectionFactory = new DbConnectionFactory();

        while (true)
        {
            using var loginForm = new LoginForm(connectionFactory);
            if (loginForm.ShowDialog() != DialogResult.OK || loginForm.AuthenticatedUser is null)
            {
                break;
            }

            AppSession.CurrentUser = loginForm.AuthenticatedUser;

            using var mainForm = new MainForm(connectionFactory, loginForm.AuthenticatedUser);
            Application.Run(mainForm);

            AppSession.CurrentUser = null;

            if (!mainForm.SwitchUserRequested)
            {
                break;
            }
        }
    }
}

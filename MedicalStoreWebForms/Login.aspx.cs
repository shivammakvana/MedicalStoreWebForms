using System;
using System.Data.SqlClient;
using System.Web.Security;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms
{
    public partial class LoginPage : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (User.Identity != null && User.Identity.IsAuthenticated && Session["UserID"] != null)
                {
                    Response.Redirect("~/Dashboard.aspx", true);
                    return;
                }
                ToastHelper.ShowIfPending(this);
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string username = (txtUsername.Text ?? "").Trim();
            string password = txtPassword.Text ?? "";

            if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password))
            {
                ShowError("Please enter both your username and password.");
                return;
            }

            string hashed = AuthHelper.HashPassword(password);

            try
            {
                var row = DbHelper.GetSingleRow(
                    @"SELECT TOP 1 UserID, FullName, Role, Email, Phone, PasswordHash, IsActive
                      FROM Users
                      WHERE Username = @U",
                    new SqlParameter("@U", username)
                );

                if (row == null || !string.Equals(row["PasswordHash"]?.ToString() ?? "", hashed, StringComparison.OrdinalIgnoreCase))
                {
                    ShowError("Invalid username or password.");
                    return;
                }

                if (!Convert.ToBoolean(row["IsActive"]))
                {
                    ShowError("Your account has been deactivated. Please contact your administrator.");
                    return;
                }

                Session["UserID"] = Convert.ToInt32(row["UserID"]);
                Session["FullName"] = row["FullName"].ToString();
                Session["Role"] = row["Role"].ToString();
                Session["Email"] = row["Email"]?.ToString() ?? "";

                FormsAuthentication.SetAuthCookie(row["FullName"].ToString(), false);
                ToastHelper.Set($"Welcome back, {row["FullName"]}!", "success");
                Response.Redirect("~/Dashboard.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                ShowError("Unable to sign in right now: " + ex.Message);
            }
        }

        private void ShowError(string message)
        {
            litError.Text = Server.HtmlEncode(message);
            pnlError.Visible = true;
        }
    }
}

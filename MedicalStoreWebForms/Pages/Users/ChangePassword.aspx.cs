using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Users
{
    public partial class ChangePassword : Page
    {
        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            string currentPwd = txtCurrent.Text ?? "";
            string newPwd = txtNew.Text ?? "";
            string confirmPwd = txtConfirm.Text ?? "";

            if (string.IsNullOrEmpty(currentPwd) || string.IsNullOrEmpty(newPwd) || string.IsNullOrEmpty(confirmPwd))
            {
                ToastHelper.ShowNow(this, "Please fill in all password fields.", "warning");
                return;
            }

            if (newPwd.Length < 6)
            {
                ToastHelper.ShowNow(this, "New password must be at least 6 characters long.", "warning");
                return;
            }

            if (newPwd != confirmPwd)
            {
                ToastHelper.ShowNow(this, "New password and confirm password do not match.", "warning");
                return;
            }

            if (newPwd == currentPwd)
            {
                ToastHelper.ShowNow(this, "New password must be different from your current password.", "warning");
                return;
            }

            int userId = DbHelper.CurrentUserId();
            var row = DbHelper.GetSingleRow("SELECT PasswordHash FROM Users WHERE UserID = @ID",
                new SqlParameter("@ID", userId));

            if (row == null)
            {
                ToastHelper.ShowNow(this, "User account not found.", "error");
                return;
            }

            string storedHash = row["PasswordHash"]?.ToString() ?? "";
            if (!string.Equals(storedHash, AuthHelper.HashPassword(currentPwd), StringComparison.OrdinalIgnoreCase))
            {
                ToastHelper.ShowNow(this, "Current password is incorrect.", "error");
                return;
            }

            DbHelper.ExecuteNonQuery("UPDATE Users SET PasswordHash = @Hash WHERE UserID = @ID",
                new SqlParameter("@Hash", AuthHelper.HashPassword(newPwd)),
                new SqlParameter("@ID", userId));

            txtCurrent.Text = "";
            txtNew.Text = "";
            txtConfirm.Text = "";
            ToastHelper.ShowNow(this, "Password changed successfully.", "success");
        }
    }
}

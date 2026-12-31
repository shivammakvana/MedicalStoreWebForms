using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Users
{
    public partial class UserList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindData();
        }

        private void BindData()
        {
            var dt = DbHelper.GetDataTable("SELECT UserID, FullName, Username, Email, Phone, Role, IsVerified FROM Users WHERE IsActive = 1 ORDER BY FullName");
            rptUsers.DataSource = dt;
            rptUsers.DataBind();
            phEmpty.Visible = dt.Rows.Count == 0;
        }

        protected void rptUsers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteUser" && int.TryParse(e.CommandArgument.ToString(), out int id))
            {
                DbHelper.ExecuteNonQuery("UPDATE Users SET IsActive = 0 WHERE UserID = @ID", new SqlParameter("@ID", id));
                ToastHelper.ShowNow(this, "User deleted successfully.", "success");
                BindData();
            }
            else if (e.CommandName == "SendOtp")
            {
                var parts = e.CommandArgument.ToString().Split('|');
                int userId = int.Parse(parts[0]);
                string email = parts.Length > 1 ? parts[1] : "";
                string fullName = parts.Length > 2 ? parts[2] : "User";

                if (string.IsNullOrWhiteSpace(email))
                {
                    ToastHelper.ShowNow(this, "Please add an email address for this user before sending an OTP.", "warning");
                    return;
                }

                var otpRes = EmailOtpService.SendOtp(email, fullName);
                if (otpRes.Sent)
                    ToastHelper.Set($"A verification OTP email has been sent to {email}.", "info");
                else
                    ToastHelper.Set("Could not send email: " + otpRes.ErrorMessage, "warning");

                Response.Redirect($"VerifyOtp.aspx?userId={userId}&email={Server.UrlEncode(email)}", true);
            }
        }
    }
}

using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Users
{
    public partial class VerifyOtp : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                hfUserId.Value = Request.QueryString["userId"] ?? "0";
                string email = Request.QueryString["email"] ?? "";
                hfEmail.Value = email;
                litEmail.Text = Server.HtmlEncode(email);
            }
        }

        protected void btnVerify_Click(object sender, EventArgs e)
        {
            string email = hfEmail.Value;
            string otp = (txtOtp.Text ?? "").Trim();
            int userId = int.TryParse(hfUserId.Value, out int uid) ? uid : 0;

            if (!EmailOtpService.VerifyOtp(email, otp))
            {
                ToastHelper.ShowNow(this, "Invalid or expired OTP. Please try again.", "error");
                return;
            }

            if (userId > 0)
            {
                DbHelper.ExecuteNonQuery("UPDATE Users SET IsVerified = 1 WHERE UserID = @ID", new SqlParameter("@ID", userId));
            }

            ToastHelper.Set("Email verified successfully!", "success");
            Response.Redirect("UserList.aspx", true);
        }

        protected void lnkResend_Click(object sender, EventArgs e)
        {
            string email = hfEmail.Value;
            int userId = int.TryParse(hfUserId.Value, out int uid) ? uid : 0;
            string fullName = "User";

            if (userId > 0)
            {
                var r = DbHelper.GetSingleRow("SELECT FullName FROM Users WHERE UserID = @ID", new SqlParameter("@ID", userId));
                if (r != null) fullName = r["FullName"].ToString();
            }

            var res = EmailOtpService.SendOtp(email, fullName);
            if (res.Sent)
                ToastHelper.ShowNow(this, $"A new OTP email has been sent to {email}.", "info");
            else
                ToastHelper.ShowNow(this, "Could not resend OTP email: " + res.ErrorMessage, "error");
        }
    }
}

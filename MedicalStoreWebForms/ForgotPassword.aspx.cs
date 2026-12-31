using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms
{
    public partial class ForgotPasswordPage : Page
    {
        private void ShowAlert(string message, string bsType = "danger")
        {
            pnlAlert.Visible = true;
            pnlAlert.CssClass = $"alert alert-{bsType} d-flex align-items-center gap-2 py-2 px-3 small";
            litAlert.Text = Server.HtmlEncode(message);
        }

        private void ShowStep(int step)
        {
            pnlStepEmail.Visible = step == 1;
            pnlStepOtp.Visible = step == 2;
            pnlStepReset.Visible = step == 3;
        }

        protected void btnSendOtp_Click(object sender, EventArgs e)
        {
            string email = (txtEmail.Text ?? "").Trim();
            if (string.IsNullOrEmpty(email))
            {
                ShowAlert("Please enter your registered email address.", "warning");
                return;
            }

            var user = DbHelper.GetSingleRow(
                "SELECT TOP 1 UserID, FullName, Email, IsActive FROM Users WHERE LOWER(Email) = LOWER(@Email)",
                new SqlParameter("@Email", email));

            if (user == null)
            {
                ShowAlert("This email address is not registered in our system.", "danger");
                return;
            }

            if (!Convert.ToBoolean(user["IsActive"]))
            {
                ShowAlert("Your account has been deactivated. Please contact your administrator.", "danger");
                return;
            }

            int userId = Convert.ToInt32(user["UserID"]);
            string fullName = user["FullName"].ToString();
            var res = EmailOtpService.SendOtp(email, fullName);

            Session["ResetUserID"] = userId;
            Session["ResetEmail"] = email;
            Session["ResetFullName"] = fullName;
            Session["ResetVerified"] = false;

            litMaskedEmail.Text = Server.HtmlEncode(email);
            ShowStep(2);

            if (res.Sent)
                ShowAlert($"A 6-digit verification OTP has been sent to {email}.", "success");
            else
                ShowAlert("Unable to send OTP email: " + res.ErrorMessage, "warning");
        }

        protected void lnkResend_Click(object sender, EventArgs e)
        {
            string email = Session["ResetEmail"] as string ?? "";
            string fullName = Session["ResetFullName"] as string ?? "User";
            if (string.IsNullOrEmpty(email))
            {
                ShowStep(1);
                return;
            }
            var res = EmailOtpService.SendOtp(email, fullName);
            litMaskedEmail.Text = Server.HtmlEncode(email);
            ShowStep(2);
            if (res.Sent)
                ShowAlert($"A new OTP has been sent to {email}.", "info");
            else
                ShowAlert("Unable to resend OTP email: " + res.ErrorMessage, "danger");
        }

        protected void btnVerifyOtp_Click(object sender, EventArgs e)
        {
            string email = Session["ResetEmail"] as string ?? "";
            string otp = (txtOtp.Text ?? "").Trim();
            if (string.IsNullOrEmpty(email))
            {
                ShowStep(1);
                return;
            }

            if (!EmailOtpService.VerifyOtp(email, otp))
            {
                litMaskedEmail.Text = Server.HtmlEncode(email);
                ShowStep(2);
                ShowAlert("Invalid or expired OTP. Please try again.", "danger");
                return;
            }

            Session["ResetVerified"] = true;
            pnlAlert.Visible = false;
            ShowStep(3);
        }

        protected void btnResetPwd_Click(object sender, EventArgs e)
        {
            bool verified = Session["ResetVerified"] is bool b && b;
            int userId = Session["ResetUserID"] != null ? Convert.ToInt32(Session["ResetUserID"]) : 0;

            if (!verified || userId <= 0)
            {
                ShowStep(1);
                ShowAlert("Session expired. Please verify your email again.", "warning");
                return;
            }

            string newPwd = txtNewPwd.Text ?? "";
            string confirmPwd = txtConfirmPwd.Text ?? "";

            if (newPwd.Length < 6)
            {
                ShowStep(3);
                ShowAlert("Password must be at least 6 characters long.", "warning");
                return;
            }

            if (newPwd != confirmPwd)
            {
                ShowStep(3);
                ShowAlert("New password and confirm password do not match.", "warning");
                return;
            }

            DbHelper.ExecuteNonQuery(
                "UPDATE Users SET PasswordHash = @Hash WHERE UserID = @ID AND IsActive = 1",
                new SqlParameter("@Hash", AuthHelper.HashPassword(newPwd)),
                new SqlParameter("@ID", userId));

            Session.Remove("ResetUserID");
            Session.Remove("ResetEmail");
            Session.Remove("ResetFullName");
            Session.Remove("ResetVerified");

            ToastHelper.Set("Password reset successfully! Please sign in with your new password.", "success");
            Response.Redirect("~/Default.aspx", true);
        }
    }
}

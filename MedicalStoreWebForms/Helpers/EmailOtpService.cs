using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Net;
using System.Net.Mail;
using System.Web;

namespace MedicalStoreWebForms.Helpers
{
    public class EmailOtpResult
    {
        public bool Sent { get; set; }
        public string ErrorMessage { get; set; }
    }

    public static class EmailOtpService
    {
        public static EmailOtpResult SendOtp(string email, string fullName)
        {
            var result = new EmailOtpResult { Sent = false };
            if (string.IsNullOrWhiteSpace(email))
            {
                result.ErrorMessage = "Recipient email address is required.";
                return result;
            }

            var rng = new Random();
            string otp = rng.Next(100000, 999999).ToString();

            // Save OTP in database first (10-minute expiry)
            DbHelper.ExecuteNonQuery(
                @"INSERT INTO UserOTPs (Email, Phone, OTP, ExpiryTime, IsUsed, CreatedAt)
                  VALUES (@Email, '', @OTP, @ExpiryTime, 0, @CreatedAt)",
                new SqlParameter("@Email", email.Trim()),
                new SqlParameter("@OTP", otp),
                new SqlParameter("@ExpiryTime", DateTime.Now.AddMinutes(10)),
                new SqlParameter("@CreatedAt", DateTime.Now)
            );

            try
            {
                string host = ConfigurationManager.AppSettings["Smtp:Host"] ?? "smtp.gmail.com";
                int port = int.TryParse(ConfigurationManager.AppSettings["Smtp:Port"], out int p) ? p : 587;
                bool enableSsl = !string.Equals(ConfigurationManager.AppSettings["Smtp:EnableSsl"], "false", StringComparison.OrdinalIgnoreCase);
                string username = ConfigurationManager.AppSettings["Smtp:Username"] ?? "";
                string password = (ConfigurationManager.AppSettings["Smtp:Password"] ?? "").Replace(" ", "");
                string fromEmail = ConfigurationManager.AppSettings["Smtp:FromEmail"] ?? username;
                string fromName = ConfigurationManager.AppSettings["Smtp:FromName"] ?? "MediCare Pro";

                if (string.IsNullOrEmpty(username) || string.IsNullOrEmpty(password) || password.Contains("YOUR_"))
                {
                    result.ErrorMessage = "SMTP credentials are not configured in smtp.config.";
                    return result;
                }

                string spacedOtp = string.Join(" ", otp.ToCharArray());
                string templatePath = HttpContext.Current != null
                    ? HttpContext.Current.Server.MapPath("~/Templates/OtpEmailTemplate.html")
                    : Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Templates", "OtpEmailTemplate.html");

                string htmlBody = File.Exists(templatePath)
                    ? File.ReadAllText(templatePath)
                        .Replace("{{FULL_NAME}}", HttpUtility.HtmlEncode(string.IsNullOrWhiteSpace(fullName) ? "User" : fullName))
                        .Replace("{{OTP_CODE}}", spacedOtp)
                        .Replace("{{OTP_RAW}}", otp)
                        .Replace("{{YEAR}}", DateTime.Now.Year.ToString())
                    : $"<p>Hello {HttpUtility.HtmlEncode(fullName)},</p><p>Your MediCare Pro verification OTP is: <strong>{otp}</strong>. It expires in 10 minutes.</p>";

                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                using (var mail = new MailMessage())
                {
                    mail.From = new MailAddress(fromEmail, fromName);
                    mail.To.Add(email.Trim());
                    mail.Subject = "Your MediCare Pro Verification Code (OTP)";
                    mail.Body = htmlBody;
                    mail.IsBodyHtml = true;

                    using (var smtp = new SmtpClient(host, port))
                    {
                        smtp.EnableSsl = enableSsl;
                        smtp.UseDefaultCredentials = false;
                        smtp.Credentials = new NetworkCredential(username, password);
                        smtp.Timeout = 20000;
                        smtp.Send(mail);
                    }
                }

                result.Sent = true;
            }
            catch (Exception ex)
            {
                result.ErrorMessage = ex.Message;
            }

            return result;
        }

        public static bool VerifyOtp(string email, string otp)
        {
            if (string.IsNullOrWhiteSpace(email) || string.IsNullOrWhiteSpace(otp))
                return false;

            var row = DbHelper.GetSingleRow(
                @"SELECT TOP 1 OTPID FROM UserOTPs
                  WHERE Email = @Email AND OTP = @OTP AND IsUsed = 0 AND ExpiryTime > GETDATE()
                  ORDER BY OTPID DESC",
                new SqlParameter("@Email", email.Trim()),
                new SqlParameter("@OTP", otp.Trim())
            );

            if (row == null) return false;

            int otpId = Convert.ToInt32(row["OTPID"]);
            DbHelper.ExecuteNonQuery("UPDATE UserOTPs SET IsUsed = 1 WHERE OTPID = @OTPID",
                new SqlParameter("@OTPID", otpId));
            return true;
        }
    }
}

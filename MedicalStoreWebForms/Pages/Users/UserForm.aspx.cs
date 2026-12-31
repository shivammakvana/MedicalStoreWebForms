using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Users
{
    public partial class UserForm : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && int.TryParse(Request.QueryString["id"], out int id) && id > 0)
            {
                var r = DbHelper.GetSingleRow("SELECT * FROM Users WHERE UserID = @ID", new SqlParameter("@ID", id));
                if (r != null)
                {
                    hfId.Value = id.ToString();
                    litFormTitle.Text = "Edit User";
                    litPwdHint.Text = "(leave blank to keep current)";
                    litUsernameHint.Text = "(locked — cannot be updated)";
                    btnSave.Text = "Update User";
                    txtFullName.Text = r["FullName"].ToString();
                    txtUsername.Text = r["Username"]?.ToString() ?? "";
                    txtUsername.ReadOnly = true;
                    txtUsername.CssClass = "form-control bg-light";
                    txtEmail.Text = r["Email"]?.ToString() ?? "";
                    txtPhone.Text = r["Phone"]?.ToString() ?? "";
                    txtAddress.Text = r["Address"]?.ToString() ?? "";
                    if (r["Role"] != DBNull.Value) ddlRole.SelectedValue = r["Role"].ToString();
                }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string fullName = (txtFullName.Text ?? "").Trim();
            string username = (txtUsername.Text ?? "").Trim();
            string email = (txtEmail.Text ?? "").Trim();
            string phone = (txtPhone.Text ?? "").Trim();
            string password = txtPassword.Text ?? "";

            int id = int.TryParse(hfId.Value, out int pId) ? pId : 0;

            if (string.IsNullOrEmpty(fullName) || string.IsNullOrEmpty(email) || (id == 0 && string.IsNullOrEmpty(username)))
            {
                ToastHelper.ShowNow(this, "Full name, username, and email address are required.", "warning");
                return;
            }

            if (id == 0)
            {
                if (string.IsNullOrEmpty(password))
                {
                    ToastHelper.ShowNow(this, "Please enter a password for the new user.", "warning");
                    return;
                }

                // Unique Username check
                int usernameExists = Convert.ToInt32(DbHelper.ExecuteScalar(
                    "SELECT COUNT(*) FROM Users WHERE LOWER(Username) = LOWER(@U)",
                    new SqlParameter("@U", username)));
                if (usernameExists > 0)
                {
                    ToastHelper.ShowNow(this, "This username is already taken. Please choose a different username.", "error");
                    return;
                }

                // Unique Email check
                int emailExists = Convert.ToInt32(DbHelper.ExecuteScalar(
                    "SELECT COUNT(*) FROM Users WHERE LOWER(Email) = LOWER(@Email)",
                    new SqlParameter("@Email", email)));
                if (emailExists > 0)
                {
                    ToastHelper.ShowNow(this, "This email address is already registered.", "error");
                    return;
                }

                string hash = AuthHelper.HashPassword(password);
                int newUserId = Convert.ToInt32(DbHelper.ExecuteScalar(
                    @"INSERT INTO Users (Username, FullName, Phone, Email, PasswordHash, Address, Role, IsVerified, IsActive, CreatedAt)
                      OUTPUT INSERTED.UserID
                      VALUES (@Username, @FullName, @Phone, @Email, @Hash, @Address, @Role, 0, 1, @Now)",
                    new SqlParameter("@Username", username),
                    new SqlParameter("@FullName", fullName),
                    new SqlParameter("@Phone", phone),
                    new SqlParameter("@Email", email),
                    new SqlParameter("@Hash", hash),
                    new SqlParameter("@Address", DbHelper.DbNullIfEmpty(txtAddress.Text)),
                    new SqlParameter("@Role", ddlRole.SelectedValue),
                    new SqlParameter("@Now", DateTime.Now)));

                // Give new Staff user default Dashboard permission
                if (!string.Equals(ddlRole.SelectedValue, "Admin", StringComparison.OrdinalIgnoreCase))
                {
                    DbHelper.ExecuteNonQuery(
                        @"INSERT INTO UserMenuPermissions (UserID, MenuID, CanAccess, AssignedBy, AssignedAt)
                          SELECT @UID, MenuID, 1, @AdminID, @Now FROM Menus WHERE MenuKey = 'Dashboard'",
                        new SqlParameter("@UID", newUserId),
                        new SqlParameter("@AdminID", DbHelper.CurrentUserId()),
                        new SqlParameter("@Now", DateTime.Now));
                }

                var otpRes = EmailOtpService.SendOtp(email, fullName);
                if (otpRes.Sent)
                    ToastHelper.Set($"User created. A verification OTP has been sent to {email}.", "info");
                else
                    ToastHelper.Set("User created, but email delivery failed: " + otpRes.ErrorMessage, "warning");

                Response.Redirect($"VerifyOtp.aspx?userId={newUserId}&email={Server.UrlEncode(email)}", true);
            }
            else
            {
                // Username is intentionally NOT updated after creation
                if (!string.IsNullOrEmpty(password))
                {
                    DbHelper.ExecuteNonQuery(
                        @"UPDATE Users SET FullName=@F, Phone=@P, Email=@E, Address=@A, Role=@R, PasswordHash=@H WHERE UserID=@ID",
                        new SqlParameter("@ID", id),
                        new SqlParameter("@F", fullName),
                        new SqlParameter("@P", phone),
                        new SqlParameter("@E", email),
                        new SqlParameter("@A", DbHelper.DbNullIfEmpty(txtAddress.Text)),
                        new SqlParameter("@R", ddlRole.SelectedValue),
                        new SqlParameter("@H", AuthHelper.HashPassword(password)));
                }
                else
                {
                    DbHelper.ExecuteNonQuery(
                        @"UPDATE Users SET FullName=@F, Phone=@P, Email=@E, Address=@A, Role=@R WHERE UserID=@ID",
                        new SqlParameter("@ID", id),
                        new SqlParameter("@F", fullName),
                        new SqlParameter("@P", phone),
                        new SqlParameter("@E", email),
                        new SqlParameter("@A", DbHelper.DbNullIfEmpty(txtAddress.Text)),
                        new SqlParameter("@R", ddlRole.SelectedValue));
                }

                ToastHelper.Set("User updated successfully.", "success");
                Response.Redirect("UserList.aspx", true);
            }
        }
    }
}

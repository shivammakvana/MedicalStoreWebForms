using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Customers
{
    public partial class CustomerForm : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && int.TryParse(Request.QueryString["id"], out int id) && id > 0)
            {
                var r = DbHelper.GetSingleRow("SELECT * FROM Customers WHERE CustomerID = @ID", new SqlParameter("@ID", id));
                if (r != null)
                {
                    hfId.Value = id.ToString();
                    litFormTitle.Text = "Edit Customer";
                    ddlTitle.SelectedValue = r["Title"]?.ToString() ?? "";
                    txtFirstName.Text = r["FirstName"]?.ToString() ?? "";
                    txtLastName.Text = r["LastName"]?.ToString() ?? "";
                    txtPhone.Text = r["Phone"]?.ToString() ?? "";
                    txtEmail.Text = r["Email"]?.ToString() ?? "";
                    txtGSTIN.Text = r["GSTIN"]?.ToString() ?? "";
                    txtAddress.Text = r["Address"]?.ToString() ?? "";
                }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string first = (txtFirstName.Text ?? "").Trim();
            if (string.IsNullOrEmpty(first))
            {
                ToastHelper.ShowNow(this, "Please enter the customer's first name.", "warning");
                return;
            }

            int id = int.TryParse(hfId.Value, out int pId) ? pId : 0;
            if (id == 0)
            {
                DbHelper.ExecuteNonQuery(
                    @"INSERT INTO Customers (Title, FirstName, LastName, Phone, Email, GSTIN, Address, CreatedAt)
                      VALUES (@Title, @First, @Last, @Phone, @Email, @GSTIN, @Address, @Now)",
                    new SqlParameter("@Title", DbHelper.DbNullIfEmpty(ddlTitle.SelectedValue)),
                    new SqlParameter("@First", first),
                    new SqlParameter("@Last", DbHelper.DbNullIfEmpty(txtLastName.Text)),
                    new SqlParameter("@Phone", DbHelper.DbNullIfEmpty(txtPhone.Text)),
                    new SqlParameter("@Email", DbHelper.DbNullIfEmpty(txtEmail.Text)),
                    new SqlParameter("@GSTIN", DbHelper.DbNullIfEmpty(txtGSTIN.Text)),
                    new SqlParameter("@Address", DbHelper.DbNullIfEmpty(txtAddress.Text)),
                    new SqlParameter("@Now", DateTime.Now));
                ToastHelper.Set("Customer added successfully.", "success");
            }
            else
            {
                DbHelper.ExecuteNonQuery(
                    @"UPDATE Customers SET Title=@Title, FirstName=@First, LastName=@Last, Phone=@Phone, Email=@Email, GSTIN=@GSTIN, Address=@Address
                      WHERE CustomerID=@ID",
                    new SqlParameter("@ID", id),
                    new SqlParameter("@Title", DbHelper.DbNullIfEmpty(ddlTitle.SelectedValue)),
                    new SqlParameter("@First", first),
                    new SqlParameter("@Last", DbHelper.DbNullIfEmpty(txtLastName.Text)),
                    new SqlParameter("@Phone", DbHelper.DbNullIfEmpty(txtPhone.Text)),
                    new SqlParameter("@Email", DbHelper.DbNullIfEmpty(txtEmail.Text)),
                    new SqlParameter("@GSTIN", DbHelper.DbNullIfEmpty(txtGSTIN.Text)),
                    new SqlParameter("@Address", DbHelper.DbNullIfEmpty(txtAddress.Text)));
                ToastHelper.Set("Customer updated successfully.", "success");
            }
            Response.Redirect("CustomerList.aspx", true);
        }
    }
}

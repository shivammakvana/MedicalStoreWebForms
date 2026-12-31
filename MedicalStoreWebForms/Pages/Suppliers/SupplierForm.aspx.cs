using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Suppliers
{
    public partial class SupplierForm : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && int.TryParse(Request.QueryString["id"], out int id) && id > 0)
            {
                var r = DbHelper.GetSingleRow("SELECT * FROM Suppliers WHERE SupplierID = @ID", new SqlParameter("@ID", id));
                if (r != null)
                {
                    hfId.Value = id.ToString();
                    litFormTitle.Text = "Edit Supplier";
                    txtName.Text = r["SupplierName"].ToString();
                    txtContact.Text = r["ContactPerson"]?.ToString() ?? "";
                    txtPhone.Text = r["Phone"]?.ToString() ?? "";
                    txtEmail.Text = r["Email"]?.ToString() ?? "";
                    txtGSTIN.Text = r["GSTIN"]?.ToString() ?? "";
                    txtAddress.Text = r["Address"]?.ToString() ?? "";
                }
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string name = (txtName.Text ?? "").Trim();
            if (string.IsNullOrEmpty(name))
            {
                ToastHelper.ShowNow(this, "Please enter the supplier name.", "warning");
                return;
            }

            int id = int.TryParse(hfId.Value, out int pId) ? pId : 0;
            if (id == 0)
            {
                DbHelper.ExecuteNonQuery(
                    @"INSERT INTO Suppliers (SupplierName, ContactPerson, Phone, Email, GSTIN, Address, IsActive, CreatedAt)
                      VALUES (@Name, @Contact, @Phone, @Email, @GSTIN, @Address, 1, @Now)",
                    new SqlParameter("@Name", name),
                    new SqlParameter("@Contact", DbHelper.DbNullIfEmpty(txtContact.Text)),
                    new SqlParameter("@Phone", DbHelper.DbNullIfEmpty(txtPhone.Text)),
                    new SqlParameter("@Email", DbHelper.DbNullIfEmpty(txtEmail.Text)),
                    new SqlParameter("@GSTIN", DbHelper.DbNullIfEmpty(txtGSTIN.Text)),
                    new SqlParameter("@Address", DbHelper.DbNullIfEmpty(txtAddress.Text)),
                    new SqlParameter("@Now", DateTime.Now));
                ToastHelper.Set("Supplier added successfully.", "success");
            }
            else
            {
                DbHelper.ExecuteNonQuery(
                    @"UPDATE Suppliers SET SupplierName=@Name, ContactPerson=@Contact, Phone=@Phone, Email=@Email, GSTIN=@GSTIN, Address=@Address
                      WHERE SupplierID=@ID",
                    new SqlParameter("@ID", id),
                    new SqlParameter("@Name", name),
                    new SqlParameter("@Contact", DbHelper.DbNullIfEmpty(txtContact.Text)),
                    new SqlParameter("@Phone", DbHelper.DbNullIfEmpty(txtPhone.Text)),
                    new SqlParameter("@Email", DbHelper.DbNullIfEmpty(txtEmail.Text)),
                    new SqlParameter("@GSTIN", DbHelper.DbNullIfEmpty(txtGSTIN.Text)),
                    new SqlParameter("@Address", DbHelper.DbNullIfEmpty(txtAddress.Text)));
                ToastHelper.Set("Supplier updated successfully.", "success");
            }
            Response.Redirect("SupplierList.aspx", true);
        }
    }
}

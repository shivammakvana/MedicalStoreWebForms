using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Customers
{
    public partial class CustomerList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindData();
        }

        private void BindData()
        {
            var dt = DbHelper.GetDataTable("SELECT * FROM Customers ORDER BY FirstName");
            rptCustomers.DataSource = dt;
            rptCustomers.DataBind();
            phEmpty.Visible = dt.Rows.Count == 0;
        }

        protected void rptCustomers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteCustomer" && int.TryParse(e.CommandArgument.ToString(), out int id))
            {
                try
                {
                    DbHelper.ExecuteNonQuery("DELETE FROM Customers WHERE CustomerID = @ID", new SqlParameter("@ID", id));
                    ToastHelper.ShowNow(this, "Customer deleted successfully.", "success");
                }
                catch
                {
                    ToastHelper.ShowNow(this, "Cannot delete customer linked to existing sales bills.", "error");
                }
                BindData();
            }
        }
    }
}

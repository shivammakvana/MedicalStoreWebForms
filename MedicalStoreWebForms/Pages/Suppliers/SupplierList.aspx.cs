using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Suppliers
{
    public partial class SupplierList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindData();
        }

        private void BindData()
        {
            var dt = DbHelper.GetDataTable("SELECT * FROM Suppliers WHERE IsActive = 1 ORDER BY SupplierName");
            rptSuppliers.DataSource = dt;
            rptSuppliers.DataBind();
            phEmpty.Visible = dt.Rows.Count == 0;
        }

        protected void rptSuppliers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteSupplier" && int.TryParse(e.CommandArgument.ToString(), out int id))
            {
                DbHelper.ExecuteNonQuery("UPDATE Suppliers SET IsActive = 0 WHERE SupplierID = @ID", new SqlParameter("@ID", id));
                ToastHelper.ShowNow(this, "Supplier deleted successfully.", "success");
                BindData();
            }
        }
    }
}

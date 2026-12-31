using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Items
{
    public partial class ItemList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindData();
        }

        private void BindData()
        {
            var dt = DbHelper.GetDataTable(
                @"SELECT i.ItemId, i.ItemName, i.GenericName, i.CompanyName, i.PackSize, i.SaleType, i.GSTPercent,
                         ISNULL(c.CategoryName, '—') AS CategoryName
                  FROM Items i
                  LEFT JOIN Categories c ON c.CategoryID = i.CategoryID
                  WHERE i.IsActive = 1
                  ORDER BY i.ItemName");
            rptItems.DataSource = dt;
            rptItems.DataBind();
            phEmpty.Visible = dt.Rows.Count == 0;
        }

        protected void rptItems_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteItem" && int.TryParse(e.CommandArgument.ToString(), out int id))
            {
                DbHelper.ExecuteNonQuery("UPDATE Items SET IsActive = 0 WHERE ItemId = @ID", new SqlParameter("@ID", id));
                ToastHelper.ShowNow(this, "Medicine item deleted successfully.", "success");
                BindData();
            }
        }
    }
}

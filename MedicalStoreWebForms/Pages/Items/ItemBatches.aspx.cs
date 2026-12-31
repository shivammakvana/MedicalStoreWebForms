using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Items
{
    public partial class ItemBatches : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && int.TryParse(Request.QueryString["id"], out int id))
            {
                var item = DbHelper.GetSingleRow("SELECT ItemName FROM Items WHERE ItemId = @ID", new SqlParameter("@ID", id));
                litItemName.Text = item != null ? Server.HtmlEncode(item["ItemName"].ToString()) : "Item";

                var dt = DbHelper.GetDataTable(
                    "SELECT * FROM ItemBatches WHERE ItemId = @ID AND IsActive = 1 ORDER BY BatchId DESC",
                    new SqlParameter("@ID", id));
                rptBatches.DataSource = dt;
                rptBatches.DataBind();
                phEmpty.Visible = dt.Rows.Count == 0;
            }
        }
    }
}

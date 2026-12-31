using System;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.StockLedger
{
    public partial class ExpiryAlert : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var dt = DbHelper.GetDataTable(
                    @"SELECT i.ItemName, b.BatchNo, b.StripQty, b.LooseQty, b.ExpiryDate
                      FROM ItemBatches b
                      INNER JOIN Items i ON i.ItemId = b.ItemId
                      WHERE b.IsActive = 1 AND b.ExpiryDate IS NOT NULL AND b.ExpiryDate <= DATEADD(MONTH, 3, GETDATE())
                      ORDER BY b.ExpiryDate ASC");
                rptExpiry.DataSource = dt;
                rptExpiry.DataBind();
                phEmpty.Visible = dt.Rows.Count == 0;
            }
        }
    }
}

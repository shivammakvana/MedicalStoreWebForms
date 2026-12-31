using System;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.StockLedger
{
    public partial class StockList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var dt = DbHelper.GetDataTable(
                    @"SELECT i.ItemName, b.BatchNo, b.StripQty, b.LooseQty, b.MRP, b.ExpiryDate,
                             CASE WHEN b.StripQty = 0 AND b.LooseQty = 0 THEN 'Out of Stock'
                                  WHEN b.StripQty < 5 THEN 'Low Stock'
                                  ELSE 'In Stock' END AS StatusText,
                             CASE WHEN b.StripQty = 0 AND b.LooseQty = 0 THEN 'mc-badge-danger'
                                  WHEN b.StripQty < 5 THEN 'mc-badge-warning'
                                  ELSE 'mc-badge-success' END AS BadgeClass
                      FROM ItemBatches b
                      INNER JOIN Items i ON i.ItemId = b.ItemId
                      WHERE b.IsActive = 1
                      ORDER BY b.StripQty ASC, i.ItemName");
                rptStock.DataSource = dt;
                rptStock.DataBind();
                phEmpty.Visible = dt.Rows.Count == 0;
            }
        }
    }
}

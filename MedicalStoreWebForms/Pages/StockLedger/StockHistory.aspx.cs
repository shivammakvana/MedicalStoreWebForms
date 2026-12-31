using System;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.StockLedger
{
    public partial class StockHistory : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var dt = DbHelper.GetDataTable(
                    @"SELECT TOP 200 sl.TxnDate, i.ItemName, b.BatchNo, sl.TxnType, sl.SaleMode, sl.Quantity, sl.BalanceQty
                      FROM StockLedgers sl
                      INNER JOIN Items i ON i.ItemId = sl.ItemId
                      LEFT JOIN ItemBatches b ON b.BatchId = sl.BatchId
                      ORDER BY sl.LedgerID DESC");
                rptHistory.DataSource = dt;
                rptHistory.DataBind();
                phEmpty.Visible = dt.Rows.Count == 0;
            }
        }
    }
}

using System;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Reports
{
    public partial class DailySummary : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                rptDaily.DataSource = DbHelper.GetDataTable(
                    @"SELECT CAST(SaleDate AS DATE) AS SaleDay, COUNT(*) AS BillCount,
                             ISNULL(SUM(GSTAmount), 0) AS GST,
                             ISNULL(SUM(DiscountAmt), 0) AS Discount,
                             ISNULL(SUM(TotalAmount), 0) AS Total
                      FROM Sales
                      WHERE SaleDate >= DATEADD(DAY, -30, GETDATE())
                      GROUP BY CAST(SaleDate AS DATE)
                      ORDER BY SaleDay DESC");
                rptDaily.DataBind();
            }
        }
    }
}

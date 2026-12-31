using System;
using System.Collections.Generic;
using System.Data;
using System.Web.Script.Serialization;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms
{
    public partial class DashboardPage : Page
    {
        protected int LowStockPct { get; set; }
        protected int OutOfStockPct { get; set; }
        protected int ExpiringPct { get; set; }
        protected string ChartLabelsJson { get; set; } = "[]";
        protected string ChartTotalsJson { get; set; } = "[]";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDashboard();
            }
        }

        private void LoadDashboard()
        {
            var kpi = DbHelper.GetSingleRow(
                @"SELECT
                    (SELECT ISNULL(SUM(TotalAmount), 0) FROM Sales WHERE CAST(SaleDate AS DATE) = CAST(GETDATE() AS DATE)) AS TodaySales,
                    (SELECT COUNT(*) FROM Sales WHERE CAST(SaleDate AS DATE) = CAST(GETDATE() AS DATE)) AS TodayBills,
                    (SELECT COUNT(*) FROM Items WHERE IsActive = 1) AS TotalItems,
                    (SELECT COUNT(*) FROM ItemBatches WHERE IsActive = 1 AND StripQty < 5 AND StripQty > 0) AS LowStock,
                    (SELECT COUNT(*) FROM ItemBatches WHERE IsActive = 1 AND StripQty = 0 AND LooseQty = 0) AS OutOfStock,
                    (SELECT COUNT(*) FROM ItemBatches WHERE IsActive = 1 AND ExpiryDate IS NOT NULL AND ExpiryDate BETWEEN GETDATE() AND DATEADD(MONTH, 3, GETDATE())) AS ExpiringSoon");

            decimal todaySales = Convert.ToDecimal(kpi["TodaySales"]);
            int todayBills = Convert.ToInt32(kpi["TodayBills"]);
            int totalItems = Convert.ToInt32(kpi["TotalItems"]);
            int lowStock = Convert.ToInt32(kpi["LowStock"]);
            int outOfStock = Convert.ToInt32(kpi["OutOfStock"]);
            int expiringSoon = Convert.ToInt32(kpi["ExpiringSoon"]);

            litTodaySales.Text = todaySales.ToString("N0");
            litTodayBills.Text = todayBills.ToString();
            litTotalItems.Text = totalItems.ToString();
            litLowStock.Text = lowStock.ToString();
            litExpiringSoon.Text = expiringSoon.ToString();

            litHealthTotal.Text = totalItems.ToString();
            litHealthLow.Text = lowStock.ToString();
            litHealthOut.Text = outOfStock.ToString();
            litHealthExp.Text = expiringSoon.ToString();

            int denom = Math.Max(totalItems, 1);
            LowStockPct = Math.Min(100, Math.Max((int)Math.Round(lowStock * 100.0 / denom), lowStock > 0 ? 8 : 0));
            OutOfStockPct = Math.Min(100, Math.Max((int)Math.Round(outOfStock * 100.0 / denom), outOfStock > 0 ? 8 : 0));
            ExpiringPct = Math.Min(100, Math.Max((int)Math.Round(expiringSoon * 100.0 / denom), expiringSoon > 0 ? 8 : 0));

            // Monthly sales chart (last 6 months)
            var dtChart = DbHelper.GetDataTable(
                @"SELECT YEAR(SaleDate) AS Yr, MONTH(SaleDate) AS Mn, ISNULL(SUM(TotalAmount), 0) AS Total
                  FROM Sales
                  WHERE SaleDate >= DATEADD(MONTH, -6, GETDATE())
                  GROUP BY YEAR(SaleDate), MONTH(SaleDate)
                  ORDER BY Yr, Mn");

            string[] monthNames = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" };
            var labels = new List<string>();
            var totals = new List<decimal>();
            foreach (DataRow r in dtChart.Rows)
            {
                int mn = Convert.ToInt32(r["Mn"]);
                int yr = Convert.ToInt32(r["Yr"]);
                labels.Add(monthNames[mn - 1] + " " + yr);
                totals.Add(Convert.ToDecimal(r["Total"]));
            }

            var js = new JavaScriptSerializer();
            ChartLabelsJson = js.Serialize(labels);
            ChartTotalsJson = js.Serialize(totals);

            // Recent sales
            var dtSales = DbHelper.GetDataTable(
                @"SELECT TOP 5 s.SaleID, ISNULL(s.BillNo, '#' + CAST(s.SaleID AS VARCHAR)) AS BillNo,
                         ISNULL(NULLIF(LTRIM(RTRIM(ISNULL(c.FirstName,'') + ' ' + ISNULL(c.LastName,''))), ''), 'Walk-in Customer') AS CustomerName,
                         s.SaleDate, s.PaymentStatus, s.TotalAmount
                  FROM Sales s
                  LEFT JOIN Customers c ON c.CustomerID = s.CustomerID
                  ORDER BY s.SaleDate DESC");
            rptRecentSales.DataSource = dtSales;
            rptRecentSales.DataBind();
            phNoSales.Visible = dtSales.Rows.Count == 0;

            // Recent purchases
            var dtPurchases = DbHelper.GetDataTable(
                @"SELECT TOP 5 p.PurchaseID, ISNULL(p.InvoiceNo, '#' + CAST(p.PurchaseID AS VARCHAR)) AS InvoiceNo,
                         ISNULL(sp.SupplierName, '—') AS SupplierName, p.PurchaseDate, p.TotalAmount
                  FROM Purchases p
                  LEFT JOIN Suppliers sp ON sp.SupplierID = p.SupplierID
                  ORDER BY p.PurchaseDate DESC");
            rptRecentPurchases.DataSource = dtPurchases;
            rptRecentPurchases.DataBind();
            phNoPurchases.Visible = dtPurchases.Rows.Count == 0;
        }
    }
}

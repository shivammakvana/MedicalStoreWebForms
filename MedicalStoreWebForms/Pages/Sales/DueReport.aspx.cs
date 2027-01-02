using System;
using System.Data;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Sales
{
    public partial class DueReport : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindData();
        }

        private void BindData()
        {
            var dt = DbHelper.GetDataTable(
                @"SELECT s.SaleID,
                         ISNULL(s.BillNo, '#' + CAST(s.SaleID AS VARCHAR)) AS BillNo,
                         ISNULL(NULLIF(LTRIM(RTRIM(ISNULL(c.FirstName,'') + ' ' + ISNULL(c.LastName,''))), ''), 'Walk-in Customer') AS CustomerName,
                         s.SaleDate, s.PaymentStatus, s.TotalAmount,
                         ISNULL(p.PaidAmount, 0) AS PaidAmount,
                         CASE WHEN s.TotalAmount - ISNULL(p.PaidAmount, 0) > 0
                              THEN s.TotalAmount - ISNULL(p.PaidAmount, 0)
                              ELSE 0 END AS BalanceDue
                  FROM Sales s
                  LEFT JOIN Customers c ON c.CustomerID = s.CustomerID
                  LEFT JOIN (
                      SELECT SaleID, SUM(Amount) AS PaidAmount FROM SalePayments GROUP BY SaleID
                  ) p ON p.SaleID = s.SaleID
                  WHERE s.PaymentStatus IN ('Credit', 'Partial')
                  ORDER BY s.SaleID DESC");
            rptDue.DataSource = dt;
            rptDue.DataBind();
            decimal total = 0;
            foreach (DataRow r in dt.Rows) total += Convert.ToDecimal(r["BalanceDue"]);
            litTotalDue.Text = total.ToString("N2");
            phEmpty.Visible = dt.Rows.Count == 0;
        }
    }
}

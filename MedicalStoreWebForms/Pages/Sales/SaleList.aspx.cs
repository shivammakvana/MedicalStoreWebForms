using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Sales
{
    public partial class SaleList : Page
    {
        protected string ActiveTab { get; set; } = "All";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                string qsStatus = Request.QueryString["status"] ?? "";
                if (string.Equals(qsStatus, "Due", StringComparison.OrdinalIgnoreCase) ||
                    string.Equals(qsStatus, "Credit", StringComparison.OrdinalIgnoreCase))
                {
                    ActiveTab = "Due";
                    txtFromDate.Text = "";
                    txtToDate.Text = "";
                    ddlStatus.SelectedValue = "Due";
                }
                else
                {
                    ActiveTab = "All";
                    txtFromDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                    txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                    ddlStatus.SelectedValue = "All";
                }
                BindData();
            }
            else
            {
                ActiveTab = ddlStatus.SelectedValue == "Due" || ddlStatus.SelectedValue == "Credit" || ddlStatus.SelectedValue == "Partial"
                    ? "Due" : "All";
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e) => BindData();

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtFromDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            ddlStatus.SelectedValue = "All";
            txtSearch.Text = "";
            ActiveTab = "All";
            BindData();
        }

        protected void lnkToday_Click(object sender, EventArgs e)
        {
            txtFromDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            BindData();
        }

        protected void lnkYesterday_Click(object sender, EventArgs e)
        {
            var y = DateTime.Today.AddDays(-1).ToString("yyyy-MM-dd");
            txtFromDate.Text = y;
            txtToDate.Text = y;
            BindData();
        }

        protected void lnkLast7_Click(object sender, EventArgs e)
        {
            txtFromDate.Text = DateTime.Today.AddDays(-6).ToString("yyyy-MM-dd");
            txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            BindData();
        }

        protected void lnkThisMonth_Click(object sender, EventArgs e)
        {
            var first = new DateTime(DateTime.Today.Year, DateTime.Today.Month, 1);
            txtFromDate.Text = first.ToString("yyyy-MM-dd");
            txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            BindData();
        }

        protected void lnkAllDates_Click(object sender, EventArgs e)
        {
            txtFromDate.Text = "";
            txtToDate.Text = "";
            BindData();
        }

        private void BindData()
        {
            string sql = @"
                SELECT s.SaleID,
                       ISNULL(s.BillNo, '#' + CAST(s.SaleID AS VARCHAR)) AS BillNo,
                       ISNULL(NULLIF(LTRIM(RTRIM(ISNULL(c.FirstName,'') + ' ' + ISNULL(c.LastName,''))), ''), 'Walk-in Customer') AS CustomerName,
                       s.SaleDate,
                       s.PaymentStatus,
                       s.TotalAmount,
                       ISNULL(p.PaidAmount, 0) AS PaidAmount,
                       CASE WHEN s.TotalAmount - ISNULL(p.PaidAmount, 0) > 0
                            THEN s.TotalAmount - ISNULL(p.PaidAmount, 0)
                            ELSE 0 END AS BalanceDue
                FROM Sales s
                LEFT JOIN Customers c ON c.CustomerID = s.CustomerID
                LEFT JOIN (
                    SELECT SaleID, SUM(Amount) AS PaidAmount
                    FROM SalePayments
                    GROUP BY SaleID
                ) p ON p.SaleID = s.SaleID
                WHERE 1=1";

            var parms = new List<SqlParameter>();

            if (DateTime.TryParse(txtFromDate.Text, out DateTime fromDt))
            {
                sql += " AND CAST(s.SaleDate AS DATE) >= @FromDate";
                parms.Add(new SqlParameter("@FromDate", fromDt.Date));
            }
            if (DateTime.TryParse(txtToDate.Text, out DateTime toDt))
            {
                sql += " AND CAST(s.SaleDate AS DATE) <= @ToDate";
                parms.Add(new SqlParameter("@ToDate", toDt.Date));
            }

            string status = ddlStatus.SelectedValue;
            if (status == "Paid")
                sql += " AND s.PaymentStatus = 'Paid'";
            else if (status == "Due")
                sql += " AND s.PaymentStatus IN ('Credit', 'Partial')";
            else if (status == "Partial")
                sql += " AND s.PaymentStatus = 'Partial'";
            else if (status == "Credit")
                sql += " AND s.PaymentStatus = 'Credit'";

            string q = (txtSearch.Text ?? "").Trim();
            if (!string.IsNullOrEmpty(q))
            {
                sql += " AND (s.BillNo LIKE @Q OR c.FirstName LIKE @Q OR c.LastName LIKE @Q)";
                parms.Add(new SqlParameter("@Q", "%" + q + "%"));
            }

            sql += " ORDER BY s.SaleID DESC";

            var dt = DbHelper.GetDataTable(sql, parms.ToArray());
            rptSales.DataSource = dt;
            rptSales.DataBind();
            phEmpty.Visible = dt.Rows.Count == 0;

            decimal totalBilled = 0, totalPaid = 0, totalDue = 0;
            foreach (DataRow r in dt.Rows)
            {
                totalBilled += Convert.ToDecimal(r["TotalAmount"]);
                totalPaid += Convert.ToDecimal(r["PaidAmount"]);
                totalDue += Convert.ToDecimal(r["BalanceDue"]);
            }

            litBillCount.Text = dt.Rows.Count.ToString();
            litTotalBilled.Text = totalBilled.ToString("N2");
            litTotalPaid.Text = totalPaid.ToString("N2");
            litTotalDue.Text = totalDue.ToString("N2");

            litTableTitle.Text = status == "Due" ? "Due & Partial Bills"
                : status == "Paid" ? "Paid Bills"
                : (txtFromDate.Text == DateTime.Today.ToString("yyyy-MM-dd") && txtToDate.Text == DateTime.Today.ToString("yyyy-MM-dd"))
                    ? "Today's Bills"
                    : "Filtered Bills";
        }
    }
}

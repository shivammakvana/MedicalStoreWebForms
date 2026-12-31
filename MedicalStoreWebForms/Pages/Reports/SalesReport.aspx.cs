using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Reports
{
    public partial class SalesReport : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtFrom.Text = DateTime.Now.AddDays(-30).ToString("yyyy-MM-dd");
                txtTo.Text = DateTime.Now.ToString("yyyy-MM-dd");
                BindData();
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e) => BindData();

        private void BindData()
        {
            string sql = @"SELECT ISNULL(s.BillNo, '#' + CAST(s.SaleID AS VARCHAR)) AS BillNo,
                                  ISNULL(NULLIF(LTRIM(RTRIM(ISNULL(c.FirstName,'') + ' ' + ISNULL(c.LastName,''))), ''), 'Walk-in Customer') AS CustomerName,
                                  s.SaleDate, s.PaymentStatus, s.TotalAmount
                           FROM Sales s LEFT JOIN Customers c ON c.CustomerID = s.CustomerID WHERE 1=1";
            var parms = new List<SqlParameter>();
            if (DateTime.TryParse(txtFrom.Text, out DateTime f)) { sql += " AND CAST(s.SaleDate AS DATE) >= @F"; parms.Add(new SqlParameter("@F", f.Date)); }
            if (DateTime.TryParse(txtTo.Text, out DateTime t)) { sql += " AND CAST(s.SaleDate AS DATE) <= @T"; parms.Add(new SqlParameter("@T", t.Date)); }
            if (!string.IsNullOrEmpty(ddlStatus.SelectedValue)) { sql += " AND s.PaymentStatus = @S"; parms.Add(new SqlParameter("@S", ddlStatus.SelectedValue)); }
            sql += " ORDER BY s.SaleDate DESC";

            var dt = DbHelper.GetDataTable(sql, parms.ToArray());
            rptSales.DataSource = dt;
            rptSales.DataBind();
            decimal sum = 0;
            foreach (DataRow r in dt.Rows) sum += Convert.ToDecimal(r["TotalAmount"]);
            litTotal.Text = sum.ToString("N2");
        }
    }
}

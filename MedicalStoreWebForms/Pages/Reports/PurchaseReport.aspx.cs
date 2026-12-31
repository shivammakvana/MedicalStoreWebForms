using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Reports
{
    public partial class PurchaseReport : Page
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
            string sql = @"SELECT ISNULL(p.InvoiceNo, '#' + CAST(p.PurchaseID AS VARCHAR)) AS InvoiceNo,
                                  ISNULL(s.SupplierName, '—') AS SupplierName, p.PurchaseDate, p.GSTAmount, p.TotalAmount
                           FROM Purchases p LEFT JOIN Suppliers s ON s.SupplierID = p.SupplierID WHERE 1=1";
            var parms = new List<SqlParameter>();
            if (DateTime.TryParse(txtFrom.Text, out DateTime f)) { sql += " AND CAST(p.PurchaseDate AS DATE) >= @F"; parms.Add(new SqlParameter("@F", f.Date)); }
            if (DateTime.TryParse(txtTo.Text, out DateTime t)) { sql += " AND CAST(p.PurchaseDate AS DATE) <= @T"; parms.Add(new SqlParameter("@T", t.Date)); }
            sql += " ORDER BY p.PurchaseDate DESC";

            var dt = DbHelper.GetDataTable(sql, parms.ToArray());
            rptPurchases.DataSource = dt;
            rptPurchases.DataBind();
            decimal sum = 0;
            foreach (DataRow r in dt.Rows) sum += Convert.ToDecimal(r["TotalAmount"]);
            litTotal.Text = sum.ToString("N2");
        }
    }
}

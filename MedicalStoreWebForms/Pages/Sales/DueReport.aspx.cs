using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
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
                @"SELECT s.SaleID, ISNULL(s.BillNo, '#' + CAST(s.SaleID AS VARCHAR)) AS BillNo,
                         ISNULL(NULLIF(LTRIM(RTRIM(ISNULL(c.FirstName,'') + ' ' + ISNULL(c.LastName,''))), ''), 'Walk-in Customer') AS CustomerName,
                         s.SaleDate, s.Remarks, s.TotalAmount
                  FROM Sales s
                  LEFT JOIN Customers c ON c.CustomerID = s.CustomerID
                  WHERE s.PaymentStatus = 'Credit'
                  ORDER BY s.SaleDate DESC");
            rptDue.DataSource = dt;
            rptDue.DataBind();
            decimal total = 0;
            foreach (DataRow r in dt.Rows) total += Convert.ToDecimal(r["TotalAmount"]);
            litTotalDue.Text = total.ToString("N2");
            phEmpty.Visible = dt.Rows.Count == 0;
        }

        protected void rptDue_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "MarkPaid")
            {
                var parts = e.CommandArgument.ToString().Split('|');
                int saleId = int.Parse(parts[0]);
                decimal amount = decimal.Parse(parts[1]);

                DbHelper.ExecuteNonQuery("UPDATE Sales SET PaymentStatus = 'Paid' WHERE SaleID = @ID", new SqlParameter("@ID", saleId));
                DbHelper.ExecuteNonQuery(
                    "INSERT INTO SalePayments (SaleID, PaymentMode, Amount, PaidAt) VALUES (@ID, 'Cash', @Amt, @Dt)",
                    new SqlParameter("@ID", saleId),
                    new SqlParameter("@Amt", amount),
                    new SqlParameter("@Dt", DateTime.Now));

                ToastHelper.ShowNow(this, "Payment recorded and bill marked as Paid.", "success");
                BindData();
            }
        }
    }
}

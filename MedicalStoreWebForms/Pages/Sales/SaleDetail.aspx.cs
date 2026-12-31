using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Sales
{
    public partial class SaleDetail : Page
    {
        protected string StatusBadgeClass { get; set; } = "mc-badge-success";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && int.TryParse(Request.QueryString["id"], out int id))
            {
                var s = DbHelper.GetSingleRow(
                    @"SELECT s.*, ISNULL(NULLIF(LTRIM(RTRIM(ISNULL(c.FirstName,'') + ' ' + ISNULL(c.LastName,''))), ''), 'Walk-in Customer') AS CustomerName
                      FROM Sales s LEFT JOIN Customers c ON c.CustomerID = s.CustomerID WHERE s.SaleID = @ID",
                    new SqlParameter("@ID", id));
                if (s == null) return;

                string status = s["PaymentStatus"]?.ToString() ?? "Paid";
                StatusBadgeClass = status == "Paid" ? "mc-badge-success" : "mc-badge-warning";
                litBillNo.Text = s["BillNo"] == DBNull.Value ? "#" + id : Server.HtmlEncode(s["BillNo"].ToString());
                litCustomer.Text = Server.HtmlEncode(s["CustomerName"].ToString());
                litDate.Text = Convert.ToDateTime(s["SaleDate"]).ToString("dd MMM yyyy, hh:mm tt");
                litStatus.Text = status;
                litSubTotal.Text = Convert.ToDecimal(s["SubTotal"]).ToString("N2");
                litDisc.Text = Convert.ToDecimal(s["DiscountAmt"]).ToString("N2");
                litGST.Text = Convert.ToDecimal(s["GSTAmount"]).ToString("N2");
                litTotal.Text = Convert.ToDecimal(s["TotalAmount"]).ToString("N2");

                rptItems.DataSource = DbHelper.GetDataTable(
                    @"SELECT si.*, i.ItemName, b.BatchNo
                      FROM SaleItems si
                      INNER JOIN Items i ON i.ItemId = si.ItemId
                      LEFT JOIN ItemBatches b ON b.BatchId = si.BatchId
                      WHERE si.SaleID = @ID",
                    new SqlParameter("@ID", id));
                rptItems.DataBind();
            }
        }
    }
}

using System;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Purchases
{
    public partial class PurchaseDetail : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && int.TryParse(Request.QueryString["id"], out int id))
            {
                var p = DbHelper.GetSingleRow(
                    @"SELECT p.*, ISNULL(s.SupplierName, '—') AS SupplierName
                      FROM Purchases p LEFT JOIN Suppliers s ON s.SupplierID = p.SupplierID
                      WHERE p.PurchaseID = @ID",
                    new SqlParameter("@ID", id));
                if (p == null) return;

                litInvoiceNo.Text = p["InvoiceNo"] == DBNull.Value ? "#" + id : Server.HtmlEncode(p["InvoiceNo"].ToString());
                litSupplier.Text = Server.HtmlEncode(p["SupplierName"].ToString());
                litDate.Text = Convert.ToDateTime(p["PurchaseDate"]).ToString("dd MMM yyyy, hh:mm tt");
                litSubTotal.Text = Convert.ToDecimal(p["SubTotal"]).ToString("N2");
                litGST.Text = Convert.ToDecimal(p["GSTAmount"]).ToString("N2");
                litTotal.Text = Convert.ToDecimal(p["TotalAmount"]).ToString("N2");

                rptItems.DataSource = DbHelper.GetDataTable(
                    @"SELECT pi.*, i.ItemName FROM PurchaseItems pi
                      INNER JOIN Items i ON i.ItemId = pi.ItemId
                      WHERE pi.PurchaseID = @ID",
                    new SqlParameter("@ID", id));
                rptItems.DataBind();
            }
        }
    }
}

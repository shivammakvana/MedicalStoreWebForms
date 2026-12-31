using System;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Purchases
{
    public partial class PurchaseList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var dt = DbHelper.GetDataTable(
                    @"SELECT p.PurchaseID, ISNULL(p.InvoiceNo, '#' + CAST(p.PurchaseID AS VARCHAR)) AS InvoiceNo,
                             ISNULL(s.SupplierName, '—') AS SupplierName, p.PurchaseDate, p.SubTotal, p.GSTAmount, p.TotalAmount
                      FROM Purchases p
                      LEFT JOIN Suppliers s ON s.SupplierID = p.SupplierID
                      ORDER BY p.PurchaseDate DESC");
                rptPurchases.DataSource = dt;
                rptPurchases.DataBind();
                phEmpty.Visible = dt.Rows.Count == 0;
            }
        }
    }
}

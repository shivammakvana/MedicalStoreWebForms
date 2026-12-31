using System;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Sales
{
    public partial class SaleList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var dt = DbHelper.GetDataTable(
                    @"SELECT s.SaleID, ISNULL(s.BillNo, '#' + CAST(s.SaleID AS VARCHAR)) AS BillNo,
                             ISNULL(NULLIF(LTRIM(RTRIM(ISNULL(c.FirstName,'') + ' ' + ISNULL(c.LastName,''))), ''), 'Walk-in Customer') AS CustomerName,
                             s.SaleDate, s.PaymentStatus, s.TotalAmount
                      FROM Sales s
                      LEFT JOIN Customers c ON c.CustomerID = s.CustomerID
                      ORDER BY s.SaleDate DESC");
                rptSales.DataSource = dt;
                rptSales.DataBind();
                phEmpty.Visible = dt.Rows.Count == 0;
            }
        }
    }
}

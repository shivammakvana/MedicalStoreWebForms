using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Sales
{
    public partial class SaleDetail : Page
    {
        protected string StatusBadgeClass { get; set; } = "mc-badge-success";
        protected decimal BalanceDue { get; set; }

        private int SaleId => int.TryParse(Request.QueryString["id"], out int id) ? id : 0;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && SaleId > 0)
            {
                LoadBill(SaleId);
            }
        }

        private void LoadBill(int id)
        {
            var s = DbHelper.GetSingleRow(
                @"SELECT s.*, ISNULL(NULLIF(LTRIM(RTRIM(ISNULL(c.FirstName,'') + ' ' + ISNULL(c.LastName,''))), ''), 'Walk-in Customer') AS CustomerName,
                         ISNULL((SELECT SUM(Amount) FROM SalePayments WHERE SaleID = s.SaleID), 0) AS PaidAmount
                  FROM Sales s LEFT JOIN Customers c ON c.CustomerID = s.CustomerID WHERE s.SaleID = @ID",
                new SqlParameter("@ID", id));
            if (s == null) return;

            decimal total = Convert.ToDecimal(s["TotalAmount"]);
            decimal paid = Convert.ToDecimal(s["PaidAmount"]);
            BalanceDue = Math.Max(0m, total - paid);

            string status = s["PaymentStatus"]?.ToString() ?? "Paid";
            StatusBadgeClass = status == "Paid" ? "mc-badge-success" : (status == "Partial" ? "mc-badge-warning" : "mc-badge-danger");

            string billNo = s["BillNo"] == DBNull.Value ? "#" + id : s["BillNo"].ToString();
            litBillNo.Text = Server.HtmlEncode(billNo);
            litModalBillNo.Text = Server.HtmlEncode(billNo);
            litCustomer.Text = Server.HtmlEncode(s["CustomerName"].ToString());
            litDate.Text = Convert.ToDateTime(s["SaleDate"]).ToString("dd MMM yyyy, hh:mm tt");
            litStatus.Text = status;

            decimal subVal = Convert.ToDecimal(s["SubTotal"]);
            decimal discVal = Convert.ToDecimal(s["DiscountAmt"]);
            decimal gstVal = Convert.ToDecimal(s["GSTAmount"]);
            decimal roundOff = Math.Round(total - (subVal - discVal + gstVal), 2);
            litSubTotal.Text = subVal.ToString("N2");
            litDisc.Text = discVal.ToString("N2");
            litGST.Text = gstVal.ToString("N2");
            phRoundOff.Visible = Math.Abs(roundOff) >= 0.01m;
            litRoundOff.Text = (roundOff < 0 ? "-₹" : "₹") + Math.Abs(roundOff).ToString("N2");
            litTotal.Text = total.ToString("N2");

            litSummaryTotal.Text = total.ToString("N2");
            litSummaryPaid.Text = paid.ToString("N2");
            litSummaryDue.Text = BalanceDue.ToString("N2");
            litReceiptPaid.Text = paid.ToString("N2");
            litReceiptDue.Text = BalanceDue.ToString("N2");

            litModalTotal.Text = total.ToString("N2");
            litModalPaid.Text = paid.ToString("N2");
            litModalDue.Text = BalanceDue.ToString("N2");
            txtPayAmount.Text = BalanceDue > 0 ? BalanceDue.ToString("0.00") : "0.00";
            phCollectBtn.Visible = BalanceDue > 0;

            rptItems.DataSource = DbHelper.GetDataTable(
                @"SELECT si.*, i.ItemName, b.BatchNo
                  FROM SaleItems si
                  INNER JOIN Items i ON i.ItemId = si.ItemId
                  LEFT JOIN ItemBatches b ON b.BatchId = si.BatchId
                  WHERE si.SaleID = @ID",
                new SqlParameter("@ID", id));
            rptItems.DataBind();

            var dtPay = DbHelper.GetDataTable(
                @"SELECT PaymentID, PaymentMode, Amount, ISNULL(TransactionRef, '—') AS TransactionRef, PaidAt
                  FROM SalePayments
                  WHERE SaleID = @ID AND Amount > 0
                  ORDER BY PaidAt ASC, PaymentID ASC",
                new SqlParameter("@ID", id));
            rptPayments.DataSource = dtPay;
            rptPayments.DataBind();
            litPayCount.Text = dtPay.Rows.Count.ToString();
            phNoPayments.Visible = dtPay.Rows.Count == 0;

            // Smart visibility: hide Payment History for simple single full-payment bills;
            // show (on screen & print) for split payments (>= 2 entries) or partial/due bills (BalanceDue > 0).
            bool showHistory = (dtPay.Rows.Count > 1) || (BalanceDue > 0.009m);
            pnlPaymentHistory.Visible = showHistory;
            phBalanceLines.Visible = showHistory;
            phSinglePayLine.Visible = !showHistory;
            if (!showHistory && dtPay.Rows.Count == 1)
            {
                string m = dtPay.Rows[0]["PaymentMode"]?.ToString() ?? "Cash";
                string r = dtPay.Rows[0]["TransactionRef"]?.ToString() ?? "";
                litSinglePayMode.Text = (string.IsNullOrEmpty(r) || r == "—") ? m : $"{m} ({r})";
            }
            else if (!showHistory)
            {
                litSinglePayMode.Text = "Paid";
            }
        }

        protected void btnSavePayment_Click(object sender, EventArgs e)
        {
            int id = SaleId;
            if (id <= 0) return;

            if (!decimal.TryParse(txtPayAmount.Text, out decimal payAmount) || payAmount <= 0)
            {
                LoadBill(id);
                ToastHelper.ShowNow(this, "Please enter a valid payment amount greater than zero.", "warning");
                return;
            }

            string mode = ddlPayMode.SelectedValue;
            string refNote = (txtPayRef.Text ?? "").Trim();

            using (var con = new SqlConnection(DbHelper.ConnStr))
            {
                con.Open();
                using (var tx = con.BeginTransaction())
                {
                    try
                    {
                        var saleRow = DbHelper.GetSingleRow(con, tx,
                            "SELECT TotalAmount FROM Sales WITH (UPDLOCK) WHERE SaleID = @ID",
                            new SqlParameter("@ID", id));
                        if (saleRow == null)
                        {
                            tx.Rollback();
                            ToastHelper.ShowNow(this, "Bill not found.", "error");
                            return;
                        }

                        decimal billTotal = Convert.ToDecimal(saleRow["TotalAmount"]);
                        decimal alreadyPaid = Convert.ToDecimal(DbHelper.ExecuteScalar(con, tx,
                            "SELECT ISNULL(SUM(Amount), 0) FROM SalePayments WHERE SaleID = @ID",
                            new SqlParameter("@ID", id)));
                        decimal remaining = Math.Max(0m, billTotal - alreadyPaid);

                        if (payAmount > remaining)
                        {
                            tx.Rollback();
                            LoadBill(id);
                            ToastHelper.ShowNow(this, $"Payment amount (₹{payAmount:N2}) cannot exceed remaining due (₹{remaining:N2}).", "warning");
                            return;
                        }

                        DbHelper.ExecuteNonQuery(con, tx,
                            @"INSERT INTO SalePayments (SaleID, PaymentMode, Amount, TransactionRef, PaidAt)
                              VALUES (@ID, @Mode, @Amt, @Ref, @Dt)",
                            new SqlParameter("@ID", id),
                            new SqlParameter("@Mode", mode),
                            new SqlParameter("@Amt", payAmount),
                            new SqlParameter("@Ref", DbHelper.DbNullIfEmpty(refNote)),
                            new SqlParameter("@Dt", DateTime.Now));

                        decimal newTotalPaid = alreadyPaid + payAmount;
                        decimal newBalance = Math.Max(0m, billTotal - newTotalPaid);
                        string newStatus = newBalance <= 0.009m ? "Paid" : (newTotalPaid > 0 ? "Partial" : "Credit");

                        DbHelper.ExecuteNonQuery(con, tx,
                            "UPDATE Sales SET PaymentStatus = @Status WHERE SaleID = @ID",
                            new SqlParameter("@Status", newStatus),
                            new SqlParameter("@ID", id));

                        tx.Commit();

                        if (newStatus == "Paid")
                            ToastHelper.Set($"Payment of ₹{payAmount:N2} recorded. Bill is now fully Paid!", "success");
                        else
                            ToastHelper.Set($"Partial payment of ₹{payAmount:N2} recorded. Remaining balance: ₹{newBalance:N2}.", "info");

                        Response.Redirect($"SaleDetail.aspx?id={id}", false);
                        Context.ApplicationInstance.CompleteRequest();
                    }
                    catch (Exception ex)
                    {
                        tx.Rollback();
                        LoadBill(id);
                        ToastHelper.ShowNow(this, "Error recording payment: " + ex.Message, "error");
                    }
                }
            }
        }
    }
}

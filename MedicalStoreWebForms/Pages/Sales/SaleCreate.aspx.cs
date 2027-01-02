using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Sales
{
    public partial class SaleCreate : Page
    {
        [Serializable]
        public class SaleLine
        {
            public int ItemId { get; set; }
            public string ItemName { get; set; }
            public int BatchId { get; set; }
            public string BatchNo { get; set; }
            public string SaleMode { get; set; }
            public int Quantity { get; set; }
            public decimal SaleRate { get; set; }
            public decimal MRP { get; set; }
            public decimal DiscountPct { get; set; }
            public decimal DiscountAmt { get; set; }
            public decimal GSTPercent { get; set; }
            public decimal GSTAmount { get; set; }
            public decimal Amount { get; set; }
        }

        private List<SaleLine> Lines
        {
            get => (ViewState["SaleLines"] as List<SaleLine>) ?? new List<SaleLine>();
            set => ViewState["SaleLines"] = value;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadCustomers();

                ddlItem.DataSource = DbHelper.GetDataTable("SELECT ItemId, ItemName FROM Items WHERE IsActive = 1 ORDER BY ItemName");
                ddlItem.DataTextField = "ItemName";
                ddlItem.DataValueField = "ItemId";
                ddlItem.DataBind();
                ddlItem.Items.Insert(0, new ListItem("-- Select Medicine --", ""));

                txtBillNo.Text = DbHelper.PreviewNextBillNo();
                BindLines();
            }
        }

        private void LoadCustomers()
        {
            ddlCustomer.DataSource = DbHelper.GetDataTable(
                "SELECT CustomerID, LTRIM(RTRIM(ISNULL(Title,'') + ' ' + ISNULL(FirstName,'') + ' ' + ISNULL(LastName,''))) AS FullName FROM Customers ORDER BY FirstName");
            ddlCustomer.DataTextField = "FullName";
            ddlCustomer.DataValueField = "CustomerID";
            ddlCustomer.DataBind();
            ddlCustomer.Items.Insert(0, new ListItem("Walk-in Customer", ""));
        }

        protected void ddlItem_SelectedIndexChanged(object sender, EventArgs e)
        {
            ddlBatch.Items.Clear();
            if (int.TryParse(ddlItem.SelectedValue, out int itemId))
            {
                var item = DbHelper.GetSingleRow("SELECT GSTPercent FROM Items WHERE ItemId = @ID", new SqlParameter("@ID", itemId));
                if (item != null) txtGST.Text = item["GSTPercent"].ToString();

                var dtBatches = DbHelper.GetDataTable(
                    @"SELECT BatchId, BatchNo + ' (S:' + CAST(StripQty AS VARCHAR) + ' L:' + CAST(LooseQty AS VARCHAR) + ')' AS Label
                      FROM ItemBatches
                      WHERE ItemId = @ID AND IsActive = 1 AND (StripQty > 0 OR LooseQty > 0)
                      ORDER BY ExpiryDate ASC, BatchId DESC",
                    new SqlParameter("@ID", itemId));
                ddlBatch.DataSource = dtBatches;
                ddlBatch.DataTextField = "Label";
                ddlBatch.DataValueField = "BatchId";
                ddlBatch.DataBind();
                if (ddlBatch.Items.Count > 0) LoadBatchRate();
            }
        }

        protected void ddlBatch_SelectedIndexChanged(object sender, EventArgs e) => LoadBatchRate();
        protected void ddlMode_SelectedIndexChanged(object sender, EventArgs e) => LoadBatchRate();

        private void LoadBatchRate()
        {
            if (int.TryParse(ddlBatch.SelectedValue, out int batchId))
            {
                var b = DbHelper.GetSingleRow("SELECT SaleRate, LooseSaleRate, MRP FROM ItemBatches WHERE BatchId = @ID", new SqlParameter("@ID", batchId));
                if (b != null)
                {
                    decimal rate = ddlMode.SelectedValue == "Loose" ? Convert.ToDecimal(b["LooseSaleRate"]) : Convert.ToDecimal(b["SaleRate"]);
                    if (rate <= 0) rate = Convert.ToDecimal(b["MRP"]);
                    txtRate.Text = rate.ToString("0.00");
                }
            }
        }

        protected void btnAddItem_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(ddlItem.SelectedValue, out int itemId) || !int.TryParse(ddlBatch.SelectedValue, out int batchId))
            {
                ToastHelper.ShowNow(this, "Please select a medicine and batch.", "warning");
                return;
            }
            int qty = int.TryParse(txtQty.Text, out int q) ? q : 0;
            if (qty <= 0)
            {
                ToastHelper.ShowNow(this, "Quantity must be greater than zero.", "warning");
                return;
            }

            var b = DbHelper.GetSingleRow("SELECT BatchNo, MRP, StripQty, LooseQty FROM ItemBatches WHERE BatchId = @ID", new SqlParameter("@ID", batchId));
            decimal rate = decimal.TryParse(txtRate.Text, out decimal r) ? r : 0;
            decimal discPct = decimal.TryParse(txtDisc.Text, out decimal d) ? d : 0;
            decimal gstPct = decimal.TryParse(txtGST.Text, out decimal g) ? g : 0;

            if (rate < 0)
            {
                ToastHelper.ShowNow(this, "Rate cannot be negative.", "warning");
                return;
            }
            if (discPct < 0 || discPct > 100)
            {
                ToastHelper.ShowNow(this, "Discount % must be between 0 and 100.", "warning");
                return;
            }
            if (gstPct < 0 || gstPct > 100)
            {
                ToastHelper.ShowNow(this, "GST % must be between 0 and 100.", "warning");
                return;
            }

            if (b != null)
            {
                int availStrip = Convert.ToInt32(b["StripQty"]);
                int availLoose = Convert.ToInt32(b["LooseQty"]);
                int packSize = Convert.ToInt32(DbHelper.ExecuteScalar("SELECT ISNULL(PackSize, 1) FROM Items WHERE ItemId = @ID", new SqlParameter("@ID", itemId)));
                if (packSize <= 0) packSize = 1;
                int alreadyUsedSameBatch = Lines.Where(x => x.BatchId == batchId)
                    .Sum(x => x.SaleMode == "Strip" ? x.Quantity * packSize : x.Quantity);
                int requestedUnits = ddlMode.SelectedValue == "Strip" ? qty * packSize : qty;
                int totalAvailableUnits = (availStrip * packSize) + availLoose;

                if (alreadyUsedSameBatch + requestedUnits > totalAvailableUnits)
                {
                    ToastHelper.ShowNow(this, $"Insufficient stock for batch {b["BatchNo"]}. Available: {availStrip} strip(s), {availLoose} loose unit(s).", "warning");
                    return;
                }
            }

            decimal gross = rate * qty;
            decimal discAmt = gross * discPct / 100m;
            decimal baseAmt = gross - discAmt;
            decimal gstAmt = baseAmt * gstPct / 100m;

            var list = Lines;
            list.Add(new SaleLine
            {
                ItemId = itemId,
                ItemName = ddlItem.SelectedItem.Text,
                BatchId = batchId,
                BatchNo = b?["BatchNo"]?.ToString() ?? "",
                SaleMode = ddlMode.SelectedValue,
                Quantity = qty,
                SaleRate = rate,
                MRP = b != null ? Convert.ToDecimal(b["MRP"]) : rate,
                DiscountPct = discPct,
                DiscountAmt = discAmt,
                GSTPercent = gstPct,
                GSTAmount = gstAmt,
                Amount = baseAmt + gstAmt
            });
            Lines = list;
            BindLines();
        }

        protected void rptLines_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "RemoveRow" && int.TryParse(e.CommandArgument.ToString(), out int idx))
            {
                var list = Lines;
                if (idx >= 0 && idx < list.Count) list.RemoveAt(idx);
                Lines = list;
                BindLines();
            }
        }

        private void BindLines()
        {
            var list = Lines;
            rptLines.DataSource = list;
            rptLines.DataBind();
            decimal sub = list.Sum(x => x.SaleRate * x.Quantity);
            decimal disc = list.Sum(x => x.DiscountAmt);
            decimal gst = list.Sum(x => x.GSTAmount);
            litSubTotal.Text = sub.ToString("N2");
            litDisc.Text = disc.ToString("N2");
            litGST.Text = gst.ToString("N2");
            litTotal.Text = (sub - disc + gst).ToString("N2");
        }

        protected void btnSaveSale_Click(object sender, EventArgs e)
        {
            var list = Lines;
            if (list.Count == 0)
            {
                ToastHelper.ShowNow(this, "Please add at least one item before saving the bill.", "warning");
                return;
            }

            int existingCustomerId = int.TryParse(ddlCustomer.SelectedValue, out int cid) ? cid : 0;
            string newCustTitle = (ddlNewCustTitle.SelectedValue ?? "").Trim();
            string newCustName = (txtNewCustName.Text ?? "").Trim();
            string newCustPhone = (txtNewCustPhone.Text ?? "").Trim();
            string newCustAddress = (txtNewCustAddress.Text ?? "").Trim();
            int userId = DbHelper.CurrentUserId();
            string paymentMode = ddlPaymentMode.SelectedValue;
            decimal subTotal = list.Sum(x => x.SaleRate * x.Quantity);
            decimal discTotal = list.Sum(x => x.DiscountAmt);
            decimal gstTotal = list.Sum(x => x.GSTAmount);
            decimal total = Math.Round(subTotal - discTotal + gstTotal, 2);

            // Build payment entries list (single or split)
            var payments = new List<Tuple<string, decimal, string>>();
            if (paymentMode == "Split")
            {
                string[] modes = Request.Form.GetValues("splitMode") ?? new string[0];
                string[] amounts = Request.Form.GetValues("splitAmount") ?? new string[0];
                string[] refs = Request.Form.GetValues("splitRef") ?? new string[0];

                for (int i = 0; i < Math.Min(modes.Length, amounts.Length); i++)
                {
                    if (decimal.TryParse(amounts[i], out decimal amt) && amt > 0)
                    {
                        string rNote = i < refs.Length ? (refs[i] ?? "").Trim() : "";
                        payments.Add(Tuple.Create(modes[i], Math.Round(amt, 2), rNote));
                    }
                }

                decimal sumPaid = payments.Sum(p => p.Item2);
                if (sumPaid <= 0)
                {
                    ToastHelper.ShowNow(this, "Please enter at least one payment amount for Split Payment, or select Credit (Due).", "warning");
                    return;
                }
                if (sumPaid > total + 0.01m)
                {
                    ToastHelper.ShowNow(this, $"Total split payment (₹{sumPaid:N2}) cannot exceed the bill total (₹{total:N2}).", "warning");
                    return;
                }
            }
            else if (paymentMode != "Credit")
            {
                payments.Add(Tuple.Create(paymentMode, total, (txtRef.Text ?? "").Trim()));
            }

            decimal totalPaid = payments.Sum(p => p.Item2);
            string status = totalPaid >= total - 0.009m && total > 0 ? "Paid"
                : (totalPaid > 0 ? "Partial" : (total == 0 ? "Paid" : "Credit"));

            using (var con = new SqlConnection(DbHelper.ConnStr))
            {
                con.Open();
                using (var tx = con.BeginTransaction())
                {
                    try
                    {
                        object customerId = existingCustomerId > 0 ? (object)existingCustomerId : DBNull.Value;
                        if (existingCustomerId <= 0 && !string.IsNullOrEmpty(newCustName))
                        {
                            var nameParts = newCustName.Split(new[] { ' ' }, 2);
                            string firstName = nameParts[0];
                            string lastName = nameParts.Length > 1 ? nameParts[1] : "";

                            int createdCustomerId = Convert.ToInt32(DbHelper.ExecuteScalar(con, tx,
                                @"INSERT INTO Customers (Title, FirstName, LastName, Phone, Address, CreatedAt)
                                  OUTPUT INSERTED.CustomerID
                                  VALUES (@T, @F, @L, @P, @A, @Now)",
                                new SqlParameter("@T", DbHelper.DbNullIfEmpty(newCustTitle)),
                                new SqlParameter("@F", firstName),
                                new SqlParameter("@L", DbHelper.DbNullIfEmpty(lastName)),
                                new SqlParameter("@P", DbHelper.DbNullIfEmpty(newCustPhone)),
                                new SqlParameter("@A", DbHelper.DbNullIfEmpty(newCustAddress)),
                                new SqlParameter("@Now", DateTime.Now)));

                            customerId = createdCustomerId;
                        }

                        string generatedBillNo = DbHelper.GenerateNextBillNo(con, tx);
                        int saleId = Convert.ToInt32(DbHelper.ExecuteScalar(con, tx,
                            @"INSERT INTO Sales (BillNo, CustomerID, UserID, SaleDate, SubTotal, DiscountPct, DiscountAmt, GSTAmount, TotalAmount, PaymentStatus, Notes, Remarks)
                              OUTPUT INSERTED.SaleID
                              VALUES (@BillNo, @Cust, @Uid, @Dt, @Sub, 0, @Disc, @Gst, @Tot, @Status, @Notes, @Remarks)",
                            new SqlParameter("@BillNo", generatedBillNo),
                            new SqlParameter("@Cust", customerId),
                            new SqlParameter("@Uid", userId),
                            new SqlParameter("@Dt", DateTime.Now),
                            new SqlParameter("@Sub", subTotal),
                            new SqlParameter("@Disc", discTotal),
                            new SqlParameter("@Gst", gstTotal),
                            new SqlParameter("@Tot", total),
                            new SqlParameter("@Status", status),
                            new SqlParameter("@Notes", DbHelper.DbNullIfEmpty(txtNotes.Text)),
                            new SqlParameter("@Remarks", paymentMode == "Credit" ? DbHelper.DbNullIfEmpty(txtRef.Text) : DBNull.Value)));

                        foreach (var l in list)
                        {
                            var bRow = DbHelper.GetSingleRow(con, tx, "SELECT StripQty, LooseQty FROM ItemBatches WHERE BatchId = @ID", new SqlParameter("@ID", l.BatchId));
                            int stripQty = Convert.ToInt32(bRow["StripQty"]);
                            int looseQty = Convert.ToInt32(bRow["LooseQty"]);

                            if (l.SaleMode == "Strip")
                            {
                                stripQty -= l.Quantity;
                            }
                            else
                            {
                                int packSize = Convert.ToInt32(DbHelper.ExecuteScalar(con, tx, "SELECT ISNULL(PackSize, 1) FROM Items WHERE ItemId = @ID", new SqlParameter("@ID", l.ItemId)));
                                if (packSize <= 0) packSize = 1;
                                if (looseQty >= l.Quantity)
                                {
                                    looseQty -= l.Quantity;
                                }
                                else
                                {
                                    int needed = l.Quantity - looseQty;
                                    int stripsNeeded = (int)Math.Ceiling((double)needed / packSize);
                                    stripQty -= stripsNeeded;
                                    looseQty = (stripsNeeded * packSize) - needed;
                                }
                            }

                            if (stripQty < 0 || looseQty < 0)
                            {
                                tx.Rollback();
                                ToastHelper.ShowNow(this, $"Insufficient stock for {l.ItemName} (Batch {l.BatchNo}). Please adjust quantity.", "error");
                                return;
                            }

                            DbHelper.ExecuteNonQuery(con, tx,
                                "UPDATE ItemBatches SET StripQty = @S, LooseQty = @L, Quantity = @S WHERE BatchId = @ID",
                                new SqlParameter("@S", stripQty),
                                new SqlParameter("@L", looseQty),
                                new SqlParameter("@ID", l.BatchId));

                            DbHelper.ExecuteNonQuery(con, tx,
                                @"INSERT INTO SaleItems (SaleID, ItemId, BatchId, Quantity, SaleMode, SaleRate, MRP, GSTPercent, GSTAmount, DiscountPct, Amount)
                                  VALUES (@SaleId, @ItemId, @BatchId, @Qty, @Mode, @Rate, @MRP, @GstPct, @GstAmt, @DiscPct, @Amt)",
                                new SqlParameter("@SaleId", saleId),
                                new SqlParameter("@ItemId", l.ItemId),
                                new SqlParameter("@BatchId", l.BatchId),
                                new SqlParameter("@Qty", l.Quantity),
                                new SqlParameter("@Mode", l.SaleMode),
                                new SqlParameter("@Rate", l.SaleRate),
                                new SqlParameter("@MRP", l.MRP),
                                new SqlParameter("@GstPct", l.GSTPercent),
                                new SqlParameter("@GstAmt", l.GSTAmount),
                                new SqlParameter("@DiscPct", l.DiscountPct),
                                new SqlParameter("@Amt", l.Amount));

                            object balObj = DbHelper.ExecuteScalar(con, tx,
                                "SELECT TOP 1 BalanceQty FROM StockLedgers WHERE BatchId = @B ORDER BY LedgerID DESC",
                                new SqlParameter("@B", l.BatchId));
                            int curBal = balObj != null && balObj != DBNull.Value ? Convert.ToInt32(balObj) : 0;

                            DbHelper.ExecuteNonQuery(con, tx,
                                @"INSERT INTO StockLedgers (ItemId, BatchId, TxnType, SaleMode, Quantity, BalanceQty, RefID, RefType, TxnDate, UserID)
                                  VALUES (@ItemId, @BatchId, 'Sale', @Mode, @Qty, @Bal, @RefId, 'Sale', @Dt, @Uid)",
                                new SqlParameter("@ItemId", l.ItemId),
                                new SqlParameter("@BatchId", l.BatchId),
                                new SqlParameter("@Mode", l.SaleMode),
                                new SqlParameter("@Qty", -l.Quantity),
                                new SqlParameter("@Bal", curBal - l.Quantity),
                                new SqlParameter("@RefId", saleId),
                                new SqlParameter("@Dt", DateTime.Now),
                                new SqlParameter("@Uid", userId));
                        }

                        foreach (var pay in payments)
                        {
                            DbHelper.ExecuteNonQuery(con, tx,
                                @"INSERT INTO SalePayments (SaleID, PaymentMode, Amount, TransactionRef, PaidAt)
                                  VALUES (@SaleId, @Mode, @Amt, @Ref, @Dt)",
                                new SqlParameter("@SaleId", saleId),
                                new SqlParameter("@Mode", pay.Item1),
                                new SqlParameter("@Amt", pay.Item2),
                                new SqlParameter("@Ref", DbHelper.DbNullIfEmpty(pay.Item3)),
                                new SqlParameter("@Dt", DateTime.Now));
                        }

                        tx.Commit();
                        ToastHelper.Set($"Sales bill {generatedBillNo} saved successfully.", "success");
                        Response.Redirect($"SaleDetail.aspx?id={saleId}", false);
                        Context.ApplicationInstance.CompleteRequest();
                    }
                    catch (Exception ex)
                    {
                        tx.Rollback();
                        ToastHelper.ShowNow(this, "Error saving bill: " + ex.Message, "error");
                    }
                }
            }
        }
    }
}

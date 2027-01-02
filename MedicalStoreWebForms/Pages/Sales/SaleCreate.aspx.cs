using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Sales
{
    public partial class SaleCreate : Page
    {
        public class CartItemDto
        {
            public int itemId { get; set; }
            public int batchId { get; set; }
            public string mode { get; set; }
            public int qty { get; set; }
        }

        public class PaymentDto
        {
            public string mode { get; set; }
            public decimal amount { get; set; }
        }

        private class ResolvedLine
        {
            public int ItemId { get; set; }
            public string ItemName { get; set; }
            public int BatchId { get; set; }
            public string BatchNo { get; set; }
            public string SaleMode { get; set; }
            public int PackSize { get; set; }
            public int Quantity { get; set; }
            public decimal SaleRate { get; set; }
            public decimal MRP { get; set; }
            public decimal GSTPercent { get; set; }
            public decimal GSTAmount { get; set; }
            public decimal LineBase { get; set; }
            public decimal Amount { get; set; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadCustomers();
                litBillNoBadge.Text = DbHelper.PreviewNextBillNo();
                LoadTodayShiftSummary();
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

        private void LoadTodayShiftSummary()
        {
            try
            {
                int userId = DbHelper.CurrentUserId();
                var r = DbHelper.GetSingleRow(
                    @"SELECT
                        COUNT(*) AS BillCount,
                        ISNULL(SUM(TotalAmount), 0) AS TotalAmt,
                        ISNULL(SUM(DiscountAmt), 0) AS DiscAmt,
                        ISNULL((SELECT SUM(p.Amount) FROM SalePayments p INNER JOIN Sales s2 ON s2.SaleID = p.SaleID
                                WHERE CAST(s2.SaleDate AS DATE) = CAST(GETDATE() AS DATE) AND s2.UserID = @Uid), 0) AS RecvAmt
                      FROM Sales
                      WHERE CAST(SaleDate AS DATE) = CAST(GETDATE() AS DATE) AND UserID = @Uid",
                    new SqlParameter("@Uid", userId));

                if (r != null)
                {
                    litShiftBills.Text = r["BillCount"].ToString();
                    litShiftSales.Text = Convert.ToDecimal(r["TotalAmt"]).ToString("N0");
                    litShiftDisc.Text = Convert.ToDecimal(r["DiscAmt"]).ToString("N0");
                    litShiftRecv.Text = Convert.ToDecimal(r["RecvAmt"]).ToString("N0");
                }
            }
            catch
            {
                // Keep defaults if summary query fails
            }
        }

        protected void btnSaveSale_Click(object sender, EventArgs e)
        {
            var js = new JavaScriptSerializer();
            List<CartItemDto> rawItems;
            List<PaymentDto> rawPayments;

            try
            {
                rawItems = js.Deserialize<List<CartItemDto>>(hfCartJson.Value ?? "[]") ?? new List<CartItemDto>();
                rawPayments = js.Deserialize<List<PaymentDto>>(hfPaymentsJson.Value ?? "[]") ?? new List<PaymentDto>();
            }
            catch
            {
                ToastHelper.ShowNow(this, "Invalid bill data received. Please try again.", "error");
                return;
            }

            if (rawItems.Count == 0)
            {
                ToastHelper.ShowNow(this, "Please add at least one medicine before saving the bill.", "warning");
                return;
            }

            string discMode = (hfDiscMode.Value ?? "pct").ToLowerInvariant();
            decimal discInput = decimal.TryParse(hfDiscValue.Value, out decimal dv) && dv > 0 ? dv : 0m;

            int existingCustomerId = int.TryParse(ddlCustomer.SelectedValue, out int cid) ? cid : 0;
            string newCustTitle = (ddlNewCustTitle.SelectedValue ?? "").Trim();
            string newCustName = (txtNewCustName.Text ?? "").Trim();
            string newCustPhone = (txtNewCustPhone.Text ?? "").Trim();
            string newCustAddress = (txtNewCustAddress.Text ?? "").Trim();
            string payRef = (txtPayRef.Text ?? "").Trim();
            int userId = DbHelper.CurrentUserId();

            using (var con = new SqlConnection(DbHelper.ConnStr))
            {
                con.Open();
                using (var tx = con.BeginTransaction())
                {
                    try
                    {
                        var resolved = new List<ResolvedLine>();
                        var batchUsedUnits = new Dictionary<int, int>();

                        // Re-fetch authoritative item & batch data server-side
                        foreach (var dto in rawItems)
                        {
                            if (dto.qty <= 0)
                            {
                                tx.Rollback();
                                ToastHelper.ShowNow(this, "Quantity must be greater than zero.", "warning");
                                return;
                            }

                            var item = DbHelper.GetSingleRow(con, tx,
                                "SELECT ItemId, ItemName, ISNULL(PackSize, 1) AS PackSize, ISNULL(GSTPercent, 0) AS GSTPercent FROM Items WHERE ItemId = @ID AND IsActive = 1",
                                new SqlParameter("@ID", dto.itemId));
                            var batch = DbHelper.GetSingleRow(con, tx,
                                "SELECT BatchId, BatchNo, StripQty, LooseQty, SaleRate, LooseSaleRate, MRP FROM ItemBatches WHERE BatchId = @ID AND ItemId = @ItemId AND IsActive = 1",
                                new SqlParameter("@ID", dto.batchId),
                                new SqlParameter("@ItemId", dto.itemId));

                            if (item == null || batch == null)
                            {
                                tx.Rollback();
                                ToastHelper.ShowNow(this, "One or more selected medicines/batches are invalid or inactive.", "error");
                                return;
                            }

                            int packSize = Math.Max(1, Convert.ToInt32(item["PackSize"]));
                            string mode = (packSize > 1 && string.Equals(dto.mode, "Loose", StringComparison.OrdinalIgnoreCase)) ? "Loose" : "Strip";

                            decimal mrp = Convert.ToDecimal(batch["MRP"]);
                            decimal saleRate = Convert.ToDecimal(batch["SaleRate"]);
                            decimal looseRate = Convert.ToDecimal(batch["LooseSaleRate"]);
                            decimal effectiveRate = mode == "Loose"
                                ? (looseRate > 0 ? looseRate : (saleRate > 0 ? saleRate / packSize : mrp / packSize))
                                : (saleRate > 0 ? saleRate : mrp);

                            int availStrip = Convert.ToInt32(batch["StripQty"]);
                            int availLoose = Convert.ToInt32(batch["LooseQty"]);
                            int totalAvailUnits = (availStrip * packSize) + availLoose;
                            int reqUnits = mode == "Strip" ? dto.qty * packSize : dto.qty;
                            int prevUnits = batchUsedUnits.ContainsKey(dto.batchId) ? batchUsedUnits[dto.batchId] : 0;

                            if (prevUnits + reqUnits > totalAvailUnits)
                            {
                                tx.Rollback();
                                ToastHelper.ShowNow(this, $"Insufficient stock for {item["ItemName"]} (Batch {batch["BatchNo"]}).", "warning");
                                return;
                            }
                            batchUsedUnits[dto.batchId] = prevUnits + reqUnits;

                            decimal lineBase = Math.Round(effectiveRate * dto.qty, 2);
                            resolved.Add(new ResolvedLine
                            {
                                ItemId = dto.itemId,
                                ItemName = item["ItemName"].ToString(),
                                BatchId = dto.batchId,
                                BatchNo = batch["BatchNo"].ToString(),
                                SaleMode = mode,
                                PackSize = packSize,
                                Quantity = dto.qty,
                                SaleRate = Math.Round(effectiveRate, 2),
                                MRP = mrp,
                                GSTPercent = Convert.ToDecimal(item["GSTPercent"]),
                                LineBase = lineBase
                            });
                        }

                        // Bill-level discount + GST + Round-Figure Total (Math.Floor: 50.69 -> 50)
                        decimal subTotal = Math.Round(resolved.Sum(x => x.LineBase), 2);
                        decimal discountPct = 0m;
                        decimal discountAmt = 0m;

                        if (discMode == "amt")
                        {
                            discountAmt = Math.Min(subTotal, Math.Round(discInput, 2));
                            discountPct = subTotal > 0 ? Math.Round((discountAmt / subTotal) * 100m, 2) : 0m;
                        }
                        else
                        {
                            discountPct = Math.Min(100m, Math.Round(discInput, 2));
                            discountAmt = Math.Round(subTotal * discountPct / 100m, 2);
                        }

                        decimal discRatio = subTotal > 0 ? (subTotal - discountAmt) / subTotal : 1m;
                        decimal gstTotal = 0m;
                        foreach (var l in resolved)
                        {
                            decimal netLine = l.LineBase * discRatio;
                            l.GSTAmount = Math.Round(netLine * l.GSTPercent / 100m, 2);
                            l.Amount = Math.Round(netLine + l.GSTAmount, 2);
                            gstTotal += l.GSTAmount;
                        }

                        decimal rawTotal = subTotal - discountAmt + gstTotal;
                        decimal finalTotal = Math.Floor(rawTotal); // Always round down to whole rupee

                        // Validate payments
                        var validPayments = rawPayments.Where(p => p.amount > 0 && !string.IsNullOrWhiteSpace(p.mode)).ToList();
                        decimal totalPaid = Math.Round(validPayments.Sum(p => p.amount), 2);
                        if (totalPaid > finalTotal + 0.01m)
                        {
                            tx.Rollback();
                            ToastHelper.ShowNow(this, $"Total payment (₹{totalPaid:N2}) cannot exceed receivable total (₹{finalTotal:N0}).", "warning");
                            return;
                        }

                        string status = (finalTotal == 0 || totalPaid >= finalTotal - 0.009m) ? "Paid"
                            : (totalPaid > 0 ? "Partial" : "Credit");

                        // Inline new customer
                        object customerId = existingCustomerId > 0 ? (object)existingCustomerId : DBNull.Value;
                        if (existingCustomerId <= 0 && !string.IsNullOrEmpty(newCustName))
                        {
                            var nameParts = newCustName.Split(new[] { ' ' }, 2);
                            customerId = Convert.ToInt32(DbHelper.ExecuteScalar(con, tx,
                                @"INSERT INTO Customers (Title, FirstName, LastName, Phone, Address, CreatedAt)
                                  OUTPUT INSERTED.CustomerID
                                  VALUES (@T, @F, @L, @P, @A, @Now)",
                                new SqlParameter("@T", DbHelper.DbNullIfEmpty(newCustTitle)),
                                new SqlParameter("@F", nameParts[0]),
                                new SqlParameter("@L", DbHelper.DbNullIfEmpty(nameParts.Length > 1 ? nameParts[1] : "")),
                                new SqlParameter("@P", DbHelper.DbNullIfEmpty(newCustPhone)),
                                new SqlParameter("@A", DbHelper.DbNullIfEmpty(newCustAddress)),
                                new SqlParameter("@Now", DateTime.Now)));
                        }

                        string generatedBillNo = DbHelper.GenerateNextBillNo(con, tx);
                        int saleId = Convert.ToInt32(DbHelper.ExecuteScalar(con, tx,
                            @"INSERT INTO Sales (BillNo, CustomerID, UserID, SaleDate, SubTotal, DiscountPct, DiscountAmt, GSTAmount, TotalAmount, PaymentStatus, Notes, Remarks)
                              OUTPUT INSERTED.SaleID
                              VALUES (@BillNo, @Cust, @Uid, @Dt, @Sub, @DiscPct, @DiscAmt, @Gst, @Tot, @Status, @Notes, @Remarks)",
                            new SqlParameter("@BillNo", generatedBillNo),
                            new SqlParameter("@Cust", customerId),
                            new SqlParameter("@Uid", userId),
                            new SqlParameter("@Dt", DateTime.Now),
                            new SqlParameter("@Sub", subTotal),
                            new SqlParameter("@DiscPct", discountPct),
                            new SqlParameter("@DiscAmt", discountAmt),
                            new SqlParameter("@Gst", gstTotal),
                            new SqlParameter("@Tot", finalTotal),
                            new SqlParameter("@Status", status),
                            new SqlParameter("@Notes", DbHelper.DbNullIfEmpty(txtNotes.Text)),
                            new SqlParameter("@Remarks", validPayments.Count == 0 ? DbHelper.DbNullIfEmpty(payRef) : DBNull.Value)));

                        // Deduct stock + insert SaleItems & StockLedgers
                        foreach (var l in resolved)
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
                                if (looseQty >= l.Quantity)
                                {
                                    looseQty -= l.Quantity;
                                }
                                else
                                {
                                    int needed = l.Quantity - looseQty;
                                    int stripsNeeded = (int)Math.Ceiling((double)needed / l.PackSize);
                                    stripQty -= stripsNeeded;
                                    looseQty = (stripsNeeded * l.PackSize) - needed;
                                }
                            }

                            if (stripQty < 0 || looseQty < 0)
                            {
                                tx.Rollback();
                                ToastHelper.ShowNow(this, $"Insufficient stock for {l.ItemName} (Batch {l.BatchNo}).", "error");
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
                                new SqlParameter("@DiscPct", discountPct),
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

                        // Record payments
                        foreach (var pay in validPayments)
                        {
                            DbHelper.ExecuteNonQuery(con, tx,
                                @"INSERT INTO SalePayments (SaleID, PaymentMode, Amount, TransactionRef, PaidAt)
                                  VALUES (@SaleId, @Mode, @Amt, @Ref, @Dt)",
                                new SqlParameter("@SaleId", saleId),
                                new SqlParameter("@Mode", pay.mode),
                                new SqlParameter("@Amt", Math.Round(pay.amount, 2)),
                                new SqlParameter("@Ref", DbHelper.DbNullIfEmpty(payRef)),
                                new SqlParameter("@Dt", DateTime.Now));
                        }

                        tx.Commit();
                        ToastHelper.Set($"Sales bill {generatedBillNo} saved (Receivable: ₹{finalTotal:N0}).", "success");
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

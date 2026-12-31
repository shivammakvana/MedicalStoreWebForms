using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Purchases
{
    public partial class PurchaseCreate : Page
    {
        [Serializable]
        public class PurchaseLine
        {
            public int ItemId { get; set; }
            public string ItemName { get; set; }
            public string BatchNo { get; set; }
            public int Quantity { get; set; }
            public int FreeQty { get; set; }
            public decimal PurchaseRate { get; set; }
            public decimal MRP { get; set; }
            public decimal SaleRate { get; set; }
            public decimal LooseSaleRate { get; set; }
            public int PackSize { get; set; }
            public decimal GSTPercent { get; set; }
            public decimal GSTAmount { get; set; }
            public decimal Amount { get; set; }
            public DateTime ExpiryDate { get; set; }
        }

        private List<PurchaseLine> Lines
        {
            get => (ViewState["PurchaseLines"] as List<PurchaseLine>) ?? new List<PurchaseLine>();
            set => ViewState["PurchaseLines"] = value;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                ddlSupplier.DataSource = DbHelper.GetDataTable("SELECT SupplierID, SupplierName FROM Suppliers WHERE IsActive = 1 ORDER BY SupplierName");
                ddlSupplier.DataTextField = "SupplierName";
                ddlSupplier.DataValueField = "SupplierID";
                ddlSupplier.DataBind();
                ddlSupplier.Items.Insert(0, new ListItem("-- Select Supplier --", ""));

                ddlItem.DataSource = DbHelper.GetDataTable("SELECT ItemId, ItemName FROM Items WHERE IsActive = 1 ORDER BY ItemName");
                ddlItem.DataTextField = "ItemName";
                ddlItem.DataValueField = "ItemId";
                ddlItem.DataBind();
                ddlItem.Items.Insert(0, new ListItem("-- Select Medicine --", ""));

                txtExpiry.Text = DateTime.Now.AddYears(1).ToString("yyyy-MM-dd");
                BindLines();
            }
        }

        protected void ddlItem_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (int.TryParse(ddlItem.SelectedValue, out int itemId))
            {
                var r = DbHelper.GetSingleRow("SELECT GSTPercent, PackSize FROM Items WHERE ItemId = @ID", new SqlParameter("@ID", itemId));
                if (r != null)
                {
                    txtGST.Text = r["GSTPercent"].ToString();
                    txtPackSize.Text = r["PackSize"].ToString();
                }
            }
        }

        protected void btnAddRow_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(ddlItem.SelectedValue, out int itemId) || itemId <= 0)
            {
                ToastHelper.ShowNow(this, "Please select a medicine item.", "warning");
                return;
            }
            string batchNo = (txtBatchNo.Text ?? "").Trim();
            int qty = int.TryParse(txtQty.Text, out int q) ? q : 0;
            if (string.IsNullOrEmpty(batchNo) || qty <= 0)
            {
                ToastHelper.ShowNow(this, "Batch number and valid quantity are required.", "warning");
                return;
            }

            int freeQty = int.TryParse(txtFreeQty.Text, out int fq) ? fq : 0;
            decimal purRate = decimal.TryParse(txtPurRate.Text, out decimal pr) ? pr : 0;
            decimal mrp = decimal.TryParse(txtMRP.Text, out decimal m) ? m : 0;
            decimal saleRate = decimal.TryParse(txtSaleRate.Text, out decimal sr) ? sr : mrp;
            decimal looseRate = decimal.TryParse(txtLooseRate.Text, out decimal lr) ? lr : 0;
            int packSize = int.TryParse(txtPackSize.Text, out int ps) && ps > 0 ? ps : 1;
            decimal gstPct = decimal.TryParse(txtGST.Text, out decimal g) ? g : 0;
            DateTime expiry = DateTime.TryParse(txtExpiry.Text, out DateTime ex) ? ex : DateTime.Now.AddYears(1);

            decimal baseAmt = purRate * qty;
            decimal gstAmt = baseAmt * gstPct / 100m;

            var list = Lines;
            list.Add(new PurchaseLine
            {
                ItemId = itemId,
                ItemName = ddlItem.SelectedItem.Text,
                BatchNo = batchNo,
                Quantity = qty,
                FreeQty = freeQty,
                PurchaseRate = purRate,
                MRP = mrp,
                SaleRate = saleRate,
                LooseSaleRate = looseRate,
                PackSize = packSize,
                GSTPercent = gstPct,
                GSTAmount = gstAmt,
                Amount = baseAmt + gstAmt,
                ExpiryDate = expiry
            });
            Lines = list;
            txtBatchNo.Text = "";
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
            decimal sub = list.Sum(x => x.PurchaseRate * x.Quantity);
            decimal gst = list.Sum(x => x.GSTAmount);
            litSubTotal.Text = sub.ToString("N2");
            litGST.Text = gst.ToString("N2");
            litTotal.Text = (sub + gst).ToString("N2");
        }

        protected void btnSavePurchase_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(ddlSupplier.SelectedValue, out int supplierId) || supplierId <= 0)
            {
                ToastHelper.ShowNow(this, "Please select a supplier.", "warning");
                return;
            }
            var list = Lines;
            if (list.Count == 0)
            {
                ToastHelper.ShowNow(this, "Please add at least one item before saving the purchase.", "warning");
                return;
            }

            decimal subTotal = list.Sum(x => x.PurchaseRate * x.Quantity);
            decimal gstTotal = list.Sum(x => x.GSTAmount);
            decimal total = subTotal + gstTotal;
            int userId = DbHelper.CurrentUserId();

            using (var con = new SqlConnection(DbHelper.ConnStr))
            {
                con.Open();
                using (var tx = con.BeginTransaction())
                {
                    try
                    {
                        int purchaseId = Convert.ToInt32(DbHelper.ExecuteScalar(con, tx,
                            @"INSERT INTO Purchases (SupplierID, UserID, InvoiceNo, PurchaseDate, SubTotal, GSTAmount, TotalAmount, Notes)
                              OUTPUT INSERTED.PurchaseID
                              VALUES (@Sup, @Uid, @Inv, @Dt, @Sub, @Gst, @Tot, @Notes)",
                            new SqlParameter("@Sup", supplierId),
                            new SqlParameter("@Uid", userId),
                            new SqlParameter("@Inv", DbHelper.DbNullIfEmpty(txtInvoiceNo.Text)),
                            new SqlParameter("@Dt", DateTime.Now),
                            new SqlParameter("@Sub", subTotal),
                            new SqlParameter("@Gst", gstTotal),
                            new SqlParameter("@Tot", total),
                            new SqlParameter("@Notes", DbHelper.DbNullIfEmpty(txtNotes.Text))));

                        foreach (var l in list)
                        {
                            int totalQty = l.Quantity + l.FreeQty;
                            int batchId = Convert.ToInt32(DbHelper.ExecuteScalar(con, tx,
                                @"INSERT INTO ItemBatches (ItemId, BatchNo, PurchaseRate, SaleRate, LooseSaleRate, MRP, Quantity, StripQty, LooseQty, ExpiryDate, IsActive)
                                  OUTPUT INSERTED.BatchId
                                  VALUES (@ItemId, @BatchNo, @PurRate, @SaleRate, @LooseRate, @MRP, @Qty, @Qty, 0, @Exp, 1)",
                                new SqlParameter("@ItemId", l.ItemId),
                                new SqlParameter("@BatchNo", l.BatchNo),
                                new SqlParameter("@PurRate", l.PurchaseRate),
                                new SqlParameter("@SaleRate", l.SaleRate),
                                new SqlParameter("@LooseRate", l.LooseSaleRate),
                                new SqlParameter("@MRP", l.MRP),
                                new SqlParameter("@Qty", totalQty),
                                new SqlParameter("@Exp", l.ExpiryDate)));

                            DbHelper.ExecuteNonQuery(con, tx,
                                @"INSERT INTO PurchaseItems (PurchaseID, ItemId, BatchId, BatchNo, Quantity, FreeQty, PurchaseRate, MRP, SaleRate, LooseSaleRate, PackSize, GSTPercent, GSTAmount, Amount, ExpiryDate)
                                  VALUES (@PurId, @ItemId, @BatchId, @BatchNo, @Qty, @Free, @PurRate, @MRP, @SaleRate, @LooseRate, @Pack, @GstPct, @GstAmt, @Amt, @Exp)",
                                new SqlParameter("@PurId", purchaseId),
                                new SqlParameter("@ItemId", l.ItemId),
                                new SqlParameter("@BatchId", batchId),
                                new SqlParameter("@BatchNo", l.BatchNo),
                                new SqlParameter("@Qty", l.Quantity),
                                new SqlParameter("@Free", l.FreeQty),
                                new SqlParameter("@PurRate", l.PurchaseRate),
                                new SqlParameter("@MRP", l.MRP),
                                new SqlParameter("@SaleRate", l.SaleRate),
                                new SqlParameter("@LooseRate", l.LooseSaleRate),
                                new SqlParameter("@Pack", l.PackSize),
                                new SqlParameter("@GstPct", l.GSTPercent),
                                new SqlParameter("@GstAmt", l.GSTAmount),
                                new SqlParameter("@Amt", l.Amount),
                                new SqlParameter("@Exp", l.ExpiryDate));

                            DbHelper.ExecuteNonQuery(con, tx,
                                @"INSERT INTO StockLedgers (ItemId, BatchId, TxnType, SaleMode, Quantity, BalanceQty, RefID, RefType, TxnDate, UserID)
                                  VALUES (@ItemId, @BatchId, 'Purchase', 'Strip', @Qty, @Qty, @RefId, 'Purchase', @Dt, @Uid)",
                                new SqlParameter("@ItemId", l.ItemId),
                                new SqlParameter("@BatchId", batchId),
                                new SqlParameter("@Qty", totalQty),
                                new SqlParameter("@RefId", purchaseId),
                                new SqlParameter("@Dt", DateTime.Now),
                                new SqlParameter("@Uid", userId));
                        }

                        tx.Commit();
                        ToastHelper.Set("Purchase invoice saved and stock updated successfully.", "success");
                        Response.Redirect($"PurchaseDetail.aspx?id={purchaseId}", false);
                        Context.ApplicationInstance.CompleteRequest();
                    }
                    catch (Exception ex)
                    {
                        tx.Rollback();
                        ToastHelper.ShowNow(this, "Error saving purchase: " + ex.Message, "error");
                    }
                }
            }
        }
    }
}

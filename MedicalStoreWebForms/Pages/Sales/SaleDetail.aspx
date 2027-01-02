<%@ Page Title="Invoice Detail" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SaleDetail.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Sales.SaleDetail" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3 no-print">
        <div class="d-flex gap-2">
            <a href="SaleList.aspx" class="btn btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to All Bills</a>
            <a href="SaleCreate.aspx" class="btn btn-light-border"><i class="bi bi-plus-lg me-1"></i> New Sale Bill</a>
        </div>
        <div class="d-flex gap-2">
            <asp:PlaceHolder ID="phCollectBtn" runat="server" Visible="false">
                <button type="button" class="btn btn-success" data-bs-toggle="modal" data-bs-target="#collectPaymentModal">
                    <i class="bi bi-cash-coin me-1"></i> Collect Payment
                </button>
            </asp:PlaceHolder>
            <button type="button" onclick="window.print()" class="btn btn-primary"><i class="bi bi-printer me-1"></i> Print GST Bill</button>
        </div>
    </div>

    <!-- Payment Summary Strip -->
    <div class="row g-3 mb-3 no-print">
        <div class="col-12 col-md-4">
            <div class="mc-kpi-card py-3">
                <div><div class="mc-kpi-label mb-1">Bill Total</div><div class="mc-kpi-value mb-0 fs-4">&#8377;<asp:Literal ID="litSummaryTotal" runat="server" Text="0.00" /></div></div>
                <div class="mc-kpi-icon mc-icon-teal" style="width:40px;height:40px;font-size:18px;"><i class="bi bi-receipt"></i></div>
            </div>
        </div>
        <div class="col-12 col-md-4">
            <div class="mc-kpi-card py-3">
                <div><div class="mc-kpi-label mb-1">Paid So Far</div><div class="mc-kpi-value mb-0 fs-4 text-success">&#8377;<asp:Literal ID="litSummaryPaid" runat="server" Text="0.00" /></div></div>
                <div class="mc-kpi-icon mc-icon-green" style="width:40px;height:40px;font-size:18px;"><i class="bi bi-check-circle"></i></div>
            </div>
        </div>
        <div class="col-12 col-md-4">
            <div class="mc-kpi-card py-3">
                <div>
                    <div class="mc-kpi-label mb-1">Balance Due</div>
                    <div class='mc-kpi-value mb-0 fs-4 <%= BalanceDue > 0 ? "text-danger" : "text-success" %>'>&#8377;<asp:Literal ID="litSummaryDue" runat="server" Text="0.00" /></div>
                </div>
                <div class='mc-kpi-icon <%= BalanceDue > 0 ? "mc-icon-red" : "mc-icon-green" %>' style="width:40px;height:40px;font-size:18px;"><i class='bi <%= BalanceDue > 0 ? "bi-clock-history" : "bi-patch-check" %>'></i></div>
            </div>
        </div>
    </div>

    <!-- Invoice Card -->
    <div class="card mb-3">
        <div class="card-body p-4">
            <div class="d-flex justify-content-between border-bottom pb-3 mb-3">
                <div>
                    <h4 class="fw-bold mb-1" style="color:var(--mc-primary);">MediCare Pro — Tax Invoice</h4>
                    <div class="text-muted small">Bill No: <strong class="text-dark"><asp:Literal ID="litBillNo" runat="server" /></strong></div>
                </div>
                <div class="text-end">
                    <div class="fw-bold"><asp:Literal ID="litCustomer" runat="server" /></div>
                    <div class="text-muted small"><asp:Literal ID="litDate" runat="server" /></div>
                    <span class='mc-badge mt-1 <%= StatusBadgeClass %>'><asp:Literal ID="litStatus" runat="server" /></span>
                </div>
            </div>
            <div class="table-responsive">
                <table class="table mb-0">
                    <thead><tr><th>Medicine</th><th>Batch</th><th>Mode</th><th>Qty</th><th>Rate</th><th>Disc %</th><th>GST %</th><th class="text-end">Amount</th></tr></thead>
                    <tbody>
                        <asp:Repeater ID="rptItems" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td class="fw-semibold"><%# Eval("ItemName") %></td>
                                    <td><%# Eval("BatchNo") %></td>
                                    <td><%# Eval("SaleMode") %></td>
                                    <td><%# Eval("Quantity") %></td>
                                    <td>&#8377;<%# Convert.ToDecimal(Eval("SaleRate")).ToString("N2") %></td>
                                    <td><%# Convert.ToDecimal(Eval("DiscountPct")).ToString("0.##") %>%</td>
                                    <td><%# Convert.ToDecimal(Eval("GSTPercent")).ToString("0.##") %>%</td>
                                    <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("Amount")).ToString("N2") %></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
            <div class="d-flex justify-content-end mt-3 pt-3 border-top">
                <div style="min-width:270px;">
                    <div class="d-flex justify-content-between mb-1"><span class="text-muted">Sub Total:</span><span>&#8377;<asp:Literal ID="litSubTotal" runat="server" /></span></div>
                    <div class="d-flex justify-content-between mb-1"><span class="text-muted">Discount:</span><span>-&#8377;<asp:Literal ID="litDisc" runat="server" /></span></div>
                    <div class="d-flex justify-content-between mb-1"><span class="text-muted">GST Amount:</span><span>&#8377;<asp:Literal ID="litGST" runat="server" /></span></div>
                    <asp:PlaceHolder ID="phRoundOff" runat="server" Visible="false">
                        <div class="d-flex justify-content-between mb-1 small"><span class="text-muted">Round Off:</span><span class="text-muted"><asp:Literal ID="litRoundOff" runat="server" /></span></div>
                    </asp:PlaceHolder>
                    <div class="d-flex justify-content-between fs-5 fw-bold pt-2 border-top"><span>Grand Total:</span><span style="color:var(--mc-primary);">&#8377;<asp:Literal ID="litTotal" runat="server" /></span></div>
                    <asp:PlaceHolder ID="phSinglePayLine" runat="server" Visible="false">
                        <div class="d-flex justify-content-between small mt-2 text-muted">
                            <span>Payment Mode:</span><strong class="text-dark"><asp:Literal ID="litSinglePayMode" runat="server" /></strong>
                        </div>
                    </asp:PlaceHolder>
                    <asp:PlaceHolder ID="phBalanceLines" runat="server" Visible="false">
                        <div class="d-flex justify-content-between small mt-2 text-success"><span>Paid Amount:</span><strong>&#8377;<asp:Literal ID="litReceiptPaid" runat="server" /></strong></div>
                        <div class="d-flex justify-content-between small text-danger"><span>Balance Due:</span><strong>&#8377;<asp:Literal ID="litReceiptDue" runat="server" /></strong></div>
                    </asp:PlaceHolder>
                </div>
            </div>
        </div>
    </div>

    <!-- Payment History Table (shown only for Split / Partial / Due bills — both screen & print) -->
    <asp:Panel ID="pnlPaymentHistory" runat="server" CssClass="card" Visible="false">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold"><i class="bi bi-clock-history me-1" style="color:var(--mc-primary);"></i> Payment History</div>
            <span class="mc-badge mc-badge-info"><asp:Literal ID="litPayCount" runat="server" Text="0" /> entries</span>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>#</th><th>Date &amp; Time</th><th>Payment Mode</th><th>Reference / Note</th><th class="text-end">Amount</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptPayments" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="text-muted"><%# Container.ItemIndex + 1 %></td>
                                <td><%# Convert.ToDateTime(Eval("PaidAt")).ToString("dd MMM yyyy, hh:mm tt") %></td>
                                <td><span class="mc-badge mc-badge-teal"><%# Eval("PaymentMode") %></span></td>
                                <td class="text-muted"><%# Eval("TransactionRef") %></td>
                                <td class="text-end fw-semibold text-success">&#8377;<%# Convert.ToDecimal(Eval("Amount")).ToString("N2") %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phNoPayments" runat="server" Visible="false">
                        <tr><td colspan="5" class="text-center text-muted py-3">No payments recorded yet for this bill.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </asp:Panel>

    <!-- Collect Payment Modal -->
    <div class="modal fade" id="collectPaymentModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:14px;">
                <div class="modal-header border-bottom">
                    <div>
                        <h6 class="modal-title fw-bold mb-0">Collect Payment</h6>
                        <div class="text-muted small">Bill: <asp:Literal ID="litModalBillNo" runat="server" /></div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="p-3 rounded-3 mb-3 d-flex justify-content-between align-items-center" style="background:#F0FDFA;border:1px solid #99F6E4;">
                        <div>
                            <div class="small text-muted">Remaining Balance Due</div>
                            <div class="fs-4 fw-bold text-danger">&#8377;<asp:Literal ID="litModalDue" runat="server" Text="0.00" /></div>
                        </div>
                        <div class="text-end small text-muted">
                            Total: &#8377;<asp:Literal ID="litModalTotal" runat="server" /><br />
                            Paid: &#8377;<asp:Literal ID="litModalPaid" runat="server" />
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label" for="txtPayAmount">Payment Amount (&#8377;) *</label>
                        <asp:TextBox ID="txtPayAmount" runat="server" TextMode="Number" step="0.01" CssClass="form-control fw-bold fs-5" placeholder="Enter amount received" />
                        <div class="form-text">You can enter a partial amount (e.g., &#8377;200 out of &#8377;300 due).</div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label" for="ddlPayMode">Payment Mode *</label>
                        <asp:DropDownList ID="ddlPayMode" runat="server" CssClass="form-select">
                            <asp:ListItem Text="Cash" Value="Cash" />
                            <asp:ListItem Text="UPI" Value="UPI" />
                            <asp:ListItem Text="Card" Value="Card" />
                            <asp:ListItem Text="Bank Transfer" Value="Bank Transfer" />
                        </asp:DropDownList>
                    </div>

                    <div class="mb-0">
                        <label class="form-label" for="txtPayRef">Transaction Ref / Remarks</label>
                        <asp:TextBox ID="txtPayRef" runat="server" CssClass="form-control" placeholder="e.g., UPI Ref or Partial cash received" />
                    </div>
                </div>
                <div class="modal-footer border-top">
                    <button type="button" class="btn btn-light-border" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnSavePayment" runat="server" Text="Save Payment" CssClass="btn btn-success px-4" OnClick="btnSavePayment_Click" />
                </div>
            </div>
        </div>
    </div>
</asp:Content>

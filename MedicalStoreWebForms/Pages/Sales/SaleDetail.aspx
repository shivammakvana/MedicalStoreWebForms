<%@ Page Title="Invoice Detail" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SaleDetail.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Sales.SaleDetail" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex justify-content-between align-items-center mb-3 no-print">
        <a href="SaleList.aspx" class="btn btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Sales</a>
        <button type="button" onclick="window.print()" class="btn btn-primary"><i class="bi bi-printer me-1"></i> Print GST Bill</button>
    </div>
    <div class="card">
        <div class="card-body p-4">
            <div class="d-flex justify-content-between border-bottom pb-3 mb-3">
                <div>
                    <h4 class="fw-bold mb-1" style="color:var(--mc-primary);">MediCare Pro — Tax Invoice</h4>
                    <div class="text-muted small">Bill No: <strong><asp:Literal ID="litBillNo" runat="server" /></strong></div>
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
                <div style="min-width:260px;">
                    <div class="d-flex justify-content-between mb-1"><span class="text-muted">Sub Total:</span><span>&#8377;<asp:Literal ID="litSubTotal" runat="server" /></span></div>
                    <div class="d-flex justify-content-between mb-1"><span class="text-muted">Discount:</span><span>-&#8377;<asp:Literal ID="litDisc" runat="server" /></span></div>
                    <div class="d-flex justify-content-between mb-1"><span class="text-muted">GST Amount:</span><span>&#8377;<asp:Literal ID="litGST" runat="server" /></span></div>
                    <div class="d-flex justify-content-between fs-5 fw-bold pt-2 border-top"><span>Grand Total:</span><span style="color:var(--mc-primary);">&#8377;<asp:Literal ID="litTotal" runat="server" /></span></div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

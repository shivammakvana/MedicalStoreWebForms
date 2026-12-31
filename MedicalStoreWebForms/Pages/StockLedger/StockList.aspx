<%@ Page Title="Stock Ledger" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.StockLedger.StockList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div><div class="fw-bold">Current Batch Stock</div><div class="text-muted small fw-normal">Live strip &amp; loose quantity across all active batches</div></div>
            <div class="d-flex gap-2">
                <a href="ExpiryAlert.aspx" class="btn btn-sm btn-outline-danger"><i class="bi bi-exclamation-triangle me-1"></i> Expiry Alerts</a>
                <a href="StockHistory.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-clock-history me-1"></i> Movement History</a>
            </div>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Medicine</th><th>Batch</th><th>Strip Qty</th><th>Loose Qty</th><th>MRP</th><th>Expiry</th><th>Status</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptStock" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("ItemName") %></td>
                                <td><%# Eval("BatchNo") %></td>
                                <td><%# Eval("StripQty") %></td>
                                <td><%# Eval("LooseQty") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("MRP")).ToString("N2") %></td>
                                <td><%# Eval("ExpiryDate") == DBNull.Value ? "—" : Convert.ToDateTime(Eval("ExpiryDate")).ToString("MMM yyyy") %></td>
                                <td><span class='mc-badge <%# Eval("BadgeClass") %>'><%# Eval("StatusText") %></span></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="7" class="text-center text-muted py-4">No stock records available.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

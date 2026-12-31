<%@ Page Title="Expiry Alerts" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ExpiryAlert.aspx.cs" Inherits="MedicalStoreWebForms.Pages.StockLedger.ExpiryAlert" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div><div class="fw-bold">Expiring &amp; Expired Batches</div><div class="text-muted small fw-normal">Batches expiring within the next 90 days or already expired</div></div>
            <a href="StockList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Stock</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Medicine</th><th>Batch</th><th>Strip Qty</th><th>Loose Qty</th><th>Expiry Date</th><th>Alert</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptExpiry" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("ItemName") %></td>
                                <td><%# Eval("BatchNo") %></td>
                                <td><%# Eval("StripQty") %></td>
                                <td><%# Eval("LooseQty") %></td>
                                <td><%# Convert.ToDateTime(Eval("ExpiryDate")).ToString("dd MMM yyyy") %></td>
                                <td><span class='mc-badge <%# Convert.ToDateTime(Eval("ExpiryDate")) < DateTime.Now ? "mc-badge-danger" : "mc-badge-warning" %>'><%# Convert.ToDateTime(Eval("ExpiryDate")) < DateTime.Now ? "Expired" : "Expiring Soon" %></span></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="6" class="text-center text-success py-4"><i class="bi bi-check-circle-fill me-1"></i> All clear — no items expiring soon.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

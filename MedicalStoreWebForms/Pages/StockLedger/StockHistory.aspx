<%@ Page Title="Stock Movement History" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="StockHistory.aspx.cs" Inherits="MedicalStoreWebForms.Pages.StockLedger.StockHistory" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Stock Movement Audit Log</div>
            <a href="StockList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Stock</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Date</th><th>Medicine</th><th>Batch</th><th>Type</th><th>Mode</th><th>Qty Change</th><th>Balance</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptHistory" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="text-muted"><%# Convert.ToDateTime(Eval("TxnDate")).ToString("dd MMM yyyy, hh:mm tt") %></td>
                                <td class="fw-semibold"><%# Eval("ItemName") %></td>
                                <td><%# Eval("BatchNo") %></td>
                                <td><span class='mc-badge <%# Convert.ToInt32(Eval("Quantity")) >= 0 ? "mc-badge-success" : "mc-badge-warning" %>'><%# Eval("TxnType") %></span></td>
                                <td><%# Eval("SaleMode") %></td>
                                <td class="fw-semibold"><%# Convert.ToInt32(Eval("Quantity")) >= 0 ? "+" + Eval("Quantity") : Eval("Quantity").ToString() %></td>
                                <td><%# Eval("BalanceQty") %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="7" class="text-center text-muted py-4">No stock movement history found.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

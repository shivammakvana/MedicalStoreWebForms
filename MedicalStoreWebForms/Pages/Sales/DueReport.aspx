<%@ Page Title="Due / Credit Bills" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DueReport.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Sales.DueReport" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex flex-wrap gap-2 mb-3">
        <a href="SaleCreate.aspx" class="btn btn-light-border"><i class="bi bi-plus-lg me-1"></i> New Sale Bill</a>
        <a href="SaleList.aspx" class="btn btn-light-border"><i class="bi bi-receipt me-1"></i> All Bills</a>
        <a href="DueReport.aspx" class="btn btn-primary"><i class="bi bi-clock-history me-1"></i> Due Bills</a>
    </div>

    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div>
                <div class="fw-bold">Pending Credit &amp; Partial Bills</div>
                <div class="text-muted small fw-normal">Total Remaining Balance: <strong class="text-danger">&#8377;<asp:Literal ID="litTotalDue" runat="server" Text="0.00" /></strong></div>
            </div>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Bill No</th><th>Customer</th><th>Date</th><th>Status</th><th class="text-end">Total</th><th class="text-end">Paid</th><th class="text-end">Balance Due</th><th class="text-end">Action</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptDue" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold" style="color:var(--mc-primary);"><%# Eval("BillNo") %></td>
                                <td><%# Eval("CustomerName") %></td>
                                <td class="text-muted"><%# Convert.ToDateTime(Eval("SaleDate")).ToString("dd MMM yyyy") %></td>
                                <td><span class='mc-badge <%# Eval("PaymentStatus").ToString() == "Partial" ? "mc-badge-warning" : "mc-badge-danger" %>'><%# Eval("PaymentStatus") %></span></td>
                                <td class="text-end">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></td>
                                <td class="text-end text-success">&#8377;<%# Convert.ToDecimal(Eval("PaidAmount")).ToString("N2") %></td>
                                <td class="text-end fw-semibold text-danger">&#8377;<%# Convert.ToDecimal(Eval("BalanceDue")).ToString("N2") %></td>
                                <td class="text-end">
                                    <a href='<%# "SaleDetail.aspx?id=" + Eval("SaleID") %>' class="btn btn-sm btn-primary">
                                        <i class="bi bi-cash-coin me-1"></i> Open &amp; Collect
                                    </a>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="8" class="text-center text-success py-4"><i class="bi bi-check-circle-fill me-1"></i> All clear — no pending due bills.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Sales &amp; Billing" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SaleList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Sales.SaleList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex flex-wrap justify-content-between align-items-center gap-2">
            <div><div class="fw-bold">Sales &amp; Billing</div><div class="text-muted small fw-normal">Manage GST bills, payments, and credit dues</div></div>
            <div class="d-flex gap-2">
                <a href="DueReport.aspx" class="btn btn-light-border"><i class="bi bi-clock-history me-1"></i> Due Bills</a>
                <a href="SaleCreate.aspx" class="btn btn-primary"><i class="bi bi-plus-lg me-1"></i> New Sale Bill</a>
            </div>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Bill No</th><th>Customer</th><th>Date</th><th>Status</th><th class="text-end">Total</th><th class="text-end">Action</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptSales" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("BillNo") %></td>
                                <td><%# Eval("CustomerName") %></td>
                                <td class="text-muted"><%# Convert.ToDateTime(Eval("SaleDate")).ToString("dd MMM yyyy, hh:mm tt") %></td>
                                <td><span class='mc-badge <%# Eval("PaymentStatus").ToString() == "Paid" ? "mc-badge-success" : "mc-badge-warning" %>'><%# Eval("PaymentStatus") %></span></td>
                                <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></td>
                                <td class="text-end"><a href='<%# "SaleDetail.aspx?id=" + Eval("SaleID") %>' class="btn btn-sm btn-light-border"><i class="bi bi-eye"></i> View</a></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="6" class="text-center text-muted py-4">No sales bills found. Create your first bill to get started.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

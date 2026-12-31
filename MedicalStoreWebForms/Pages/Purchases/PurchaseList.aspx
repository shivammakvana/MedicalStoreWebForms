<%@ Page Title="Purchases" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PurchaseList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Purchases.PurchaseList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div><div class="fw-bold">Purchase Invoices</div><div class="text-muted small fw-normal">Stock inward entries from suppliers</div></div>
            <a href="PurchaseCreate.aspx" class="btn btn-primary"><i class="bi bi-cart-plus me-1"></i> New Purchase</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Invoice No</th><th>Supplier</th><th>Date</th><th>Sub Total</th><th>GST</th><th class="text-end">Total</th><th class="text-end">Action</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptPurchases" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("InvoiceNo") %></td>
                                <td><%# Eval("SupplierName") %></td>
                                <td class="text-muted"><%# Convert.ToDateTime(Eval("PurchaseDate")).ToString("dd MMM yyyy") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("SubTotal")).ToString("N2") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("GSTAmount")).ToString("N2") %></td>
                                <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></td>
                                <td class="text-end"><a href='<%# "PurchaseDetail.aspx?id=" + Eval("PurchaseID") %>' class="btn btn-sm btn-light-border"><i class="bi bi-eye"></i> View</a></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="7" class="text-center text-muted py-4">No purchase invoices found. Create your first purchase entry.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Purchase Report" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PurchaseReport.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Reports.PurchaseReport" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card mb-3">
        <div class="card-body">
            <div class="row g-2 align-items-end">
                <div class="col-md-4"><label class="form-label">From Date</label><asp:TextBox ID="txtFrom" runat="server" CssClass="form-control" TextMode="Date" /></div>
                <div class="col-md-4"><label class="form-label">To Date</label><asp:TextBox ID="txtTo" runat="server" CssClass="form-control" TextMode="Date" /></div>
                <div class="col-md-4"><asp:Button ID="btnFilter" runat="server" Text="Apply Filter" CssClass="btn btn-primary w-100" OnClick="btnFilter_Click" /></div>
            </div>
        </div>
    </div>
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Purchase Results</div>
            <div class="fw-bold" style="color:var(--mc-primary);">Total: &#8377;<asp:Literal ID="litTotal" runat="server" Text="0.00" /></div>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Invoice No</th><th>Supplier</th><th>Date</th><th class="text-end">GST</th><th class="text-end">Total</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptPurchases" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("InvoiceNo") %></td>
                                <td><%# Eval("SupplierName") %></td>
                                <td class="text-muted"><%# Convert.ToDateTime(Eval("PurchaseDate")).ToString("dd MMM yyyy") %></td>
                                <td class="text-end">&#8377;<%# Convert.ToDecimal(Eval("GSTAmount")).ToString("N2") %></td>
                                <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

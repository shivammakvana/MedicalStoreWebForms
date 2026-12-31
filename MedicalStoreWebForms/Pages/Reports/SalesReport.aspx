<%@ Page Title="Sales Report" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SalesReport.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Reports.SalesReport" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card mb-3">
        <div class="card-body">
            <div class="row g-2 align-items-end">
                <div class="col-md-3"><label class="form-label">From Date</label><asp:TextBox ID="txtFrom" runat="server" CssClass="form-control" TextMode="Date" /></div>
                <div class="col-md-3"><label class="form-label">To Date</label><asp:TextBox ID="txtTo" runat="server" CssClass="form-control" TextMode="Date" /></div>
                <div class="col-md-3"><label class="form-label">Status</label>
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All" Value="" /><asp:ListItem Text="Paid" Value="Paid" /><asp:ListItem Text="Credit" Value="Credit" />
                    </asp:DropDownList>
                </div>
                <div class="col-md-3"><asp:Button ID="btnFilter" runat="server" Text="Apply Filter" CssClass="btn btn-primary w-100" OnClick="btnFilter_Click" /></div>
            </div>
        </div>
    </div>
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Sales Results</div>
            <div class="fw-bold" style="color:var(--mc-primary);">Total: &#8377;<asp:Literal ID="litTotal" runat="server" Text="0.00" /></div>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Bill No</th><th>Customer</th><th>Date</th><th>Status</th><th class="text-end">Total</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptSales" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("BillNo") %></td>
                                <td><%# Eval("CustomerName") %></td>
                                <td class="text-muted"><%# Convert.ToDateTime(Eval("SaleDate")).ToString("dd MMM yyyy") %></td>
                                <td><span class='mc-badge <%# Eval("PaymentStatus").ToString() == "Paid" ? "mc-badge-success" : "mc-badge-warning" %>'><%# Eval("PaymentStatus") %></span></td>
                                <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Daily Sales Summary" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DailySummary.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Reports.DailySummary" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Daily Sales Summary (Last 30 Days)</div>
            <a href="ReportsHome.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Reports</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Date</th><th>Bills Count</th><th class="text-end">GST</th><th class="text-end">Discount</th><th class="text-end">Total Revenue</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptDaily" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Convert.ToDateTime(Eval("SaleDay")).ToString("dd MMM yyyy") %></td>
                                <td><%# Eval("BillCount") %></td>
                                <td class="text-end">&#8377;<%# Convert.ToDecimal(Eval("GST")).ToString("N2") %></td>
                                <td class="text-end">&#8377;<%# Convert.ToDecimal(Eval("Discount")).ToString("N2") %></td>
                                <td class="text-end fw-semibold" style="color:var(--mc-primary);">&#8377;<%# Convert.ToDecimal(Eval("Total")).ToString("N2") %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

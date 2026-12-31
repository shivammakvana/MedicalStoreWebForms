<%@ Page Title="Reports" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ReportsHome.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Reports.ReportsHome" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row g-3">
        <div class="col-md-4">
            <a href="SalesReport.aspx" class="text-decoration-none">
                <div class="mc-kpi-card">
                    <div><div class="fw-bold text-dark fs-6 mb-1">Sales Report</div><div class="text-muted small">Filter bills by date and payment status</div></div>
                    <div class="mc-kpi-icon mc-icon-teal"><i class="bi bi-receipt-cutoff"></i></div>
                </div>
            </a>
        </div>
        <div class="col-md-4">
            <a href="PurchaseReport.aspx" class="text-decoration-none">
                <div class="mc-kpi-card">
                    <div><div class="fw-bold text-dark fs-6 mb-1">Purchase Report</div><div class="text-muted small">Supplier-wise inward invoice summary</div></div>
                    <div class="mc-kpi-icon mc-icon-blue"><i class="bi bi-cart-check"></i></div>
                </div>
            </a>
        </div>
        <div class="col-md-4">
            <a href='<%= ResolveUrl("~/Pages/Sales/DueReport.aspx") %>' class="text-decoration-none">
                <div class="mc-kpi-card">
                    <div><div class="fw-bold text-dark fs-6 mb-1">Due / Credit Report</div><div class="text-muted small">Pending customer credit bills</div></div>
                    <div class="mc-kpi-icon mc-icon-amber"><i class="bi bi-clock-history"></i></div>
                </div>
            </a>
        </div>
        <div class="col-md-4">
            <a href='<%= ResolveUrl("~/Pages/StockLedger/StockList.aspx") %>' class="text-decoration-none">
                <div class="mc-kpi-card">
                    <div><div class="fw-bold text-dark fs-6 mb-1">Stock Report</div><div class="text-muted small">Batch-wise available inventory</div></div>
                    <div class="mc-kpi-icon mc-icon-green"><i class="bi bi-boxes"></i></div>
                </div>
            </a>
        </div>
        <div class="col-md-4">
            <a href='<%= ResolveUrl("~/Pages/StockLedger/ExpiryAlert.aspx") %>' class="text-decoration-none">
                <div class="mc-kpi-card">
                    <div><div class="fw-bold text-dark fs-6 mb-1">Expiry Report</div><div class="text-muted small">Expired &amp; expiring within 90 days</div></div>
                    <div class="mc-kpi-icon mc-icon-red"><i class="bi bi-calendar-x"></i></div>
                </div>
            </a>
        </div>
        <div class="col-md-4">
            <a href="DailySummary.aspx" class="text-decoration-none">
                <div class="mc-kpi-card">
                    <div><div class="fw-bold text-dark fs-6 mb-1">Daily Summary</div><div class="text-muted small">Day-by-day bill count &amp; revenue totals</div></div>
                    <div class="mc-kpi-icon mc-icon-teal"><i class="bi bi-calendar-check"></i></div>
                </div>
            </a>
        </div>
    </div>
</asp:Content>

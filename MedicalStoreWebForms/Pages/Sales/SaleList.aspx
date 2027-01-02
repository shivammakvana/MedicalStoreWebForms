<%@ Page Title="All Bills" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SaleList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Sales.SaleList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Sales Module Navigation Tabs -->
    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
        <div class="d-flex flex-wrap gap-2">
            <a href="SaleCreate.aspx" class="btn btn-light-border"><i class="bi bi-plus-lg me-1"></i> New Sale Bill</a>
            <a href="SaleList.aspx" class='<%= ActiveTab == "All" ? "btn btn-primary" : "btn btn-light-border" %>'><i class="bi bi-receipt me-1"></i> All Bills</a>
            <a href="SaleList.aspx?status=Due" class='<%= ActiveTab == "Due" ? "btn btn-primary" : "btn btn-light-border" %>'><i class="bi bi-clock-history me-1"></i> Due Bills</a>
        </div>
    </div>

    <!-- Filter Bar -->
    <div class="card mb-3">
        <div class="card-body">
            <div class="row g-2 align-items-end">
                <div class="col-6 col-md-2">
                    <label class="form-label" for="txtFromDate">From Date</label>
                    <asp:TextBox ID="txtFromDate" runat="server" CssClass="form-control" TextMode="Date" />
                </div>
                <div class="col-6 col-md-2">
                    <label class="form-label" for="txtToDate">To Date</label>
                    <asp:TextBox ID="txtToDate" runat="server" CssClass="form-control" TextMode="Date" />
                </div>
                <div class="col-6 col-md-2">
                    <label class="form-label" for="ddlStatus">Payment Status</label>
                    <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Bills" Value="All" />
                        <asp:ListItem Text="Paid" Value="Paid" />
                        <asp:ListItem Text="Due (Credit + Partial)" Value="Due" />
                        <asp:ListItem Text="Partial Only" Value="Partial" />
                        <asp:ListItem Text="Unpaid (Credit)" Value="Credit" />
                    </asp:DropDownList>
                </div>
                <div class="col-6 col-md-3">
                    <label class="form-label" for="txtSearch">Search Bill No / Customer</label>
                    <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" placeholder="e.g., MCP/26-27/00001" />
                </div>
                <div class="col-12 col-md-3 d-flex gap-2">
                    <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary flex-fill" OnClick="btnSearch_Click" />
                    <asp:Button ID="btnReset" runat="server" Text="Today" CssClass="btn btn-light-border" OnClick="btnReset_Click" />
                </div>
            </div>
            <div class="d-flex flex-wrap gap-2 mt-3 pt-2 border-top align-items-center">
                <span class="text-muted small fw-semibold me-1">Quick Range:</span>
                <asp:LinkButton ID="lnkToday" runat="server" CssClass="btn btn-sm btn-light-border" OnClick="lnkToday_Click">Today</asp:LinkButton>
                <asp:LinkButton ID="lnkYesterday" runat="server" CssClass="btn btn-sm btn-light-border" OnClick="lnkYesterday_Click">Yesterday</asp:LinkButton>
                <asp:LinkButton ID="lnkLast7" runat="server" CssClass="btn btn-sm btn-light-border" OnClick="lnkLast7_Click">Last 7 Days</asp:LinkButton>
                <asp:LinkButton ID="lnkThisMonth" runat="server" CssClass="btn btn-sm btn-light-border" OnClick="lnkThisMonth_Click">This Month</asp:LinkButton>
                <asp:LinkButton ID="lnkAllDates" runat="server" CssClass="btn btn-sm btn-light-border" OnClick="lnkAllDates_Click">All Dates</asp:LinkButton>
            </div>
        </div>
    </div>

    <!-- Live Summary KPI Strip -->
    <div class="row g-3 mb-3">
        <div class="col-6 col-xl-3">
            <div class="mc-kpi-card py-3">
                <div><div class="mc-kpi-label mb-1">Bills Found</div><div class="mc-kpi-value mb-0 fs-4"><asp:Literal ID="litBillCount" runat="server" Text="0" /></div></div>
                <div class="mc-kpi-icon mc-icon-blue" style="width:38px;height:38px;font-size:17px;"><i class="bi bi-receipt"></i></div>
            </div>
        </div>
        <div class="col-6 col-xl-3">
            <div class="mc-kpi-card py-3">
                <div><div class="mc-kpi-label mb-1">Total Billed</div><div class="mc-kpi-value mb-0 fs-4">&#8377;<asp:Literal ID="litTotalBilled" runat="server" Text="0.00" /></div></div>
                <div class="mc-kpi-icon mc-icon-teal" style="width:38px;height:38px;font-size:17px;"><i class="bi bi-currency-rupee"></i></div>
            </div>
        </div>
        <div class="col-6 col-xl-3">
            <div class="mc-kpi-card py-3">
                <div><div class="mc-kpi-label mb-1">Total Paid</div><div class="mc-kpi-value mb-0 fs-4 text-success">&#8377;<asp:Literal ID="litTotalPaid" runat="server" Text="0.00" /></div></div>
                <div class="mc-kpi-icon mc-icon-green" style="width:38px;height:38px;font-size:17px;"><i class="bi bi-check-circle"></i></div>
            </div>
        </div>
        <div class="col-6 col-xl-3">
            <div class="mc-kpi-card py-3">
                <div><div class="mc-kpi-label mb-1">Balance Due</div><div class="mc-kpi-value mb-0 fs-4 text-danger">&#8377;<asp:Literal ID="litTotalDue" runat="server" Text="0.00" /></div></div>
                <div class="mc-kpi-icon mc-icon-red" style="width:38px;height:38px;font-size:17px;"><i class="bi bi-exclamation-circle"></i></div>
            </div>
        </div>
    </div>

    <!-- Bills Table -->
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div><div class="fw-bold"><asp:Literal ID="litTableTitle" runat="server" Text="Bills List" /></div><div class="text-muted small fw-normal">Open any due/partial bill to review details and collect full or partial payment</div></div>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead>
                    <tr>
                        <th>Bill No</th>
                        <th>Customer</th>
                        <th>Date &amp; Time</th>
                        <th>Status</th>
                        <th class="text-end">Total</th>
                        <th class="text-end">Paid</th>
                        <th class="text-end">Balance Due</th>
                        <th class="text-end">Action</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptSales" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold" style="color:var(--mc-primary);"><%# Eval("BillNo") %></td>
                                <td><%# Eval("CustomerName") %></td>
                                <td class="text-muted"><%# Convert.ToDateTime(Eval("SaleDate")).ToString("dd MMM yyyy, hh:mm tt") %></td>
                                <td>
                                    <span class='mc-badge <%# Eval("PaymentStatus").ToString() == "Paid" ? "mc-badge-success" : (Eval("PaymentStatus").ToString() == "Partial" ? "mc-badge-warning" : "mc-badge-danger") %>'>
                                        <%# Eval("PaymentStatus") %>
                                    </span>
                                </td>
                                <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></td>
                                <td class="text-end text-success">&#8377;<%# Convert.ToDecimal(Eval("PaidAmount")).ToString("N2") %></td>
                                <td class='text-end fw-semibold <%# Convert.ToDecimal(Eval("BalanceDue")) > 0 ? "text-danger" : "text-muted" %>'>
                                    &#8377;<%# Convert.ToDecimal(Eval("BalanceDue")).ToString("N2") %>
                                </td>
                                <td class="text-end text-nowrap">
                                    <a href='<%# "SaleDetail.aspx?id=" + Eval("SaleID") %>'
                                       class='<%# Convert.ToDecimal(Eval("BalanceDue")) > 0 ? "btn btn-sm btn-primary" : "btn btn-sm btn-light-border" %>'>
                                        <i class='bi <%# Convert.ToDecimal(Eval("BalanceDue")) > 0 ? "bi-cash-coin" : "bi-eye" %> me-1'></i>
                                        <%# Convert.ToDecimal(Eval("BalanceDue")) > 0 ? "Pay / View" : "View / Print" %>
                                    </a>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="8" class="text-center text-muted py-4">No bills found for the selected date range and filter.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

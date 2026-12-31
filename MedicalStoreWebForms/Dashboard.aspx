<%@ Page Title="Dashboard Overview" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="MedicalStoreWebForms.DashboardPage" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <!-- KPI Summary Cards -->
    <div class="row g-3 mb-4">
        <div class="col-12 col-sm-6 col-xl-3">
            <div class="mc-kpi-card">
                <div>
                    <div class="mc-kpi-label">Today's Sales</div>
                    <div class="mc-kpi-value">&#8377;<asp:Literal ID="litTodaySales" runat="server" Text="0" /></div>
                    <span class="mc-badge mc-badge-success"><i class="bi bi-graph-up-arrow"></i> <asp:Literal ID="litTodayBills" runat="server" Text="0" /> bills today</span>
                </div>
                <div class="mc-kpi-icon mc-icon-teal"><i class="bi bi-currency-rupee"></i></div>
            </div>
        </div>
        <div class="col-12 col-sm-6 col-xl-3">
            <div class="mc-kpi-card">
                <div>
                    <div class="mc-kpi-label">Active Medicines</div>
                    <div class="mc-kpi-value"><asp:Literal ID="litTotalItems" runat="server" Text="0" /></div>
                    <span class="mc-badge mc-badge-info"><i class="bi bi-box-seam"></i> In catalog</span>
                </div>
                <div class="mc-kpi-icon mc-icon-blue"><i class="bi bi-capsule"></i></div>
            </div>
        </div>
        <div class="col-12 col-sm-6 col-xl-3">
            <div class="mc-kpi-card">
                <div>
                    <div class="mc-kpi-label">Low Stock Items</div>
                    <div class="mc-kpi-value"><asp:Literal ID="litLowStock" runat="server" Text="0" /></div>
                    <a href='<%= ResolveUrl("~/Pages/StockLedger/StockList.aspx") %>' class="mc-badge mc-badge-warning text-decoration-none">
                        <i class="bi bi-arrow-right-circle"></i> Needs reorder
                    </a>
                </div>
                <div class="mc-kpi-icon mc-icon-amber"><i class="bi bi-inbox"></i></div>
            </div>
        </div>
        <div class="col-12 col-sm-6 col-xl-3">
            <div class="mc-kpi-card">
                <div>
                    <div class="mc-kpi-label">Expiring Soon</div>
                    <div class="mc-kpi-value"><asp:Literal ID="litExpiringSoon" runat="server" Text="0" /></div>
                    <a href='<%= ResolveUrl("~/Pages/StockLedger/ExpiryAlert.aspx") %>' class="mc-badge mc-badge-danger text-decoration-none">
                        <i class="bi bi-clock-history"></i> Within 90 days
                    </a>
                </div>
                <div class="mc-kpi-icon mc-icon-red"><i class="bi bi-exclamation-triangle"></i></div>
            </div>
        </div>
    </div>

    <!-- Chart + Quick Actions & Inventory Health -->
    <div class="row g-3 mb-4">
        <div class="col-12 col-lg-8">
            <div class="card h-100">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <div>
                        <div class="fw-bold" style="font-size:15px;">Monthly Sales Overview</div>
                        <div class="text-muted fw-normal" style="font-size:12px;">Revenue performance across the last 6 months</div>
                    </div>
                    <a href='<%= ResolveUrl("~/Pages/Reports/SalesReport.aspx") %>' class="btn btn-sm btn-light-border">
                        <i class="bi bi-bar-chart-line me-1"></i> Full Report
                    </a>
                </div>
                <div class="card-body">
                    <canvas id="salesChart" height="110"></canvas>
                </div>
            </div>
        </div>

        <div class="col-12 col-lg-4 d-flex flex-column gap-3">
            <div class="card">
                <div class="card-header"><div class="fw-bold" style="font-size:15px;">Quick Actions</div></div>
                <div class="card-body d-flex flex-wrap gap-2">
                    <a href='<%= ResolveUrl("~/Pages/Sales/SaleCreate.aspx") %>' class="btn btn-primary flex-fill"><i class="bi bi-plus-lg me-1"></i> New Sale Bill</a>
                    <a href='<%= ResolveUrl("~/Pages/Purchases/PurchaseCreate.aspx") %>' class="btn btn-light-border flex-fill"><i class="bi bi-cart-plus me-1"></i> Purchase Entry</a>
                    <a href='<%= ResolveUrl("~/Pages/Items/ItemForm.aspx") %>' class="btn btn-light-border flex-fill"><i class="bi bi-capsule me-1"></i> Add Medicine</a>
                    <a href='<%= ResolveUrl("~/Pages/StockLedger/ExpiryAlert.aspx") %>' class="btn btn-light-border flex-fill"><i class="bi bi-calendar-x me-1"></i> Check Expiry</a>
                </div>
            </div>

            <div class="card flex-grow-1">
                <div class="card-header"><div class="fw-bold" style="font-size:15px;">Inventory Health</div></div>
                <div class="card-body d-flex flex-column gap-3">
                    <div>
                        <div class="d-flex justify-content-between small mb-1"><span class="text-muted">Active Catalog Items</span><span class="fw-bold"><asp:Literal ID="litHealthTotal" runat="server" /></span></div>
                        <div class="progress" style="height:6px;border-radius:999px;background:#E2E8F0;"><div class="progress-bar" style="width:100%;background:var(--mc-primary);border-radius:999px;"></div></div>
                    </div>
                    <div>
                        <div class="d-flex justify-content-between small mb-1"><span class="text-muted">Low Stock Batches</span><span class="fw-bold text-warning"><asp:Literal ID="litHealthLow" runat="server" /></span></div>
                        <div class="progress" style="height:6px;border-radius:999px;background:#E2E8F0;"><div class="progress-bar" style='width:<%= LowStockPct %>%;background:var(--mc-warning);border-radius:999px;'></div></div>
                    </div>
                    <div>
                        <div class="d-flex justify-content-between small mb-1"><span class="text-muted">Out of Stock Batches</span><span class="fw-bold text-danger"><asp:Literal ID="litHealthOut" runat="server" /></span></div>
                        <div class="progress" style="height:6px;border-radius:999px;background:#E2E8F0;"><div class="progress-bar" style='width:<%= OutOfStockPct %>%;background:var(--mc-danger);border-radius:999px;'></div></div>
                    </div>
                    <div>
                        <div class="d-flex justify-content-between small mb-1"><span class="text-muted">Expiring &lt; 90 Days</span><span class="fw-bold" style="color:#B45309;"><asp:Literal ID="litHealthExp" runat="server" /></span></div>
                        <div class="progress" style="height:6px;border-radius:999px;background:#E2E8F0;"><div class="progress-bar" style='width:<%= ExpiringPct %>%;background:#F59E0B;border-radius:999px;'></div></div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Recent Tables -->
    <div class="row g-3">
        <div class="col-12 col-xl-7">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <div><div class="fw-bold" style="font-size:15px;">Recent Sales</div><div class="text-muted fw-normal" style="font-size:12px;">Latest billing transactions</div></div>
                    <a href='<%= ResolveUrl("~/Pages/Sales/SaleList.aspx") %>' class="btn btn-sm btn-outline-primary">View All</a>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead><tr><th>Bill No</th><th>Customer</th><th>Date</th><th>Status</th><th class="text-end">Amount</th></tr></thead>
                        <tbody>
                            <asp:Repeater ID="rptRecentSales" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td><a href='<%# ResolveUrl("~/Pages/Sales/SaleDetail.aspx?id=" + Eval("SaleID")) %>' class="fw-semibold text-decoration-none" style="color:var(--mc-primary);"><%# Eval("BillNo") %></a></td>
                                        <td><%# Eval("CustomerName") %></td>
                                        <td class="text-muted"><%# Convert.ToDateTime(Eval("SaleDate")).ToString("dd MMM, hh:mm tt") %></td>
                                        <td><span class='mc-badge <%# Eval("PaymentStatus").ToString() == "Paid" ? "mc-badge-success" : "mc-badge-warning" %>'><%# Eval("PaymentStatus") %></span></td>
                                        <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N0") %></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                            <asp:PlaceHolder ID="phNoSales" runat="server" Visible="false">
                                <tr><td colspan="5" class="text-center text-muted py-4">No recent sales found.</td></tr>
                            </asp:PlaceHolder>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <div class="col-12 col-xl-5">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <div><div class="fw-bold" style="font-size:15px;">Recent Purchases</div><div class="text-muted fw-normal" style="font-size:12px;">Latest stock inward invoices</div></div>
                    <a href='<%= ResolveUrl("~/Pages/Purchases/PurchaseList.aspx") %>' class="btn btn-sm btn-outline-primary">View All</a>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead><tr><th>Invoice</th><th>Supplier</th><th>Date</th><th class="text-end">Amount</th></tr></thead>
                        <tbody>
                            <asp:Repeater ID="rptRecentPurchases" runat="server">
                                <ItemTemplate>
                                    <tr>
                                        <td><a href='<%# ResolveUrl("~/Pages/Purchases/PurchaseDetail.aspx?id=" + Eval("PurchaseID")) %>' class="fw-semibold text-decoration-none" style="color:var(--mc-primary);"><%# Eval("InvoiceNo") %></a></td>
                                        <td><%# Eval("SupplierName") %></td>
                                        <td class="text-muted"><%# Convert.ToDateTime(Eval("PurchaseDate")).ToString("dd MMM") %></td>
                                        <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N0") %></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                            <asp:PlaceHolder ID="phNoPurchases" runat="server" Visible="false">
                                <tr><td colspan="4" class="text-center text-muted py-4">No recent purchases found.</td></tr>
                            </asp:PlaceHolder>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ScriptContent" runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.4/dist/chart.umd.min.js"></script>
    <script>
        const chartLabels = <%= ChartLabelsJson %>;
        const chartTotals = <%= ChartTotalsJson %>;
        const ctx = document.getElementById('salesChart').getContext('2d');
        const gradient = ctx.createLinearGradient(0, 0, 0, 260);
        gradient.addColorStop(0, 'rgba(20, 184, 166, 0.28)');
        gradient.addColorStop(1, 'rgba(20, 184, 166, 0.0)');

        new Chart(ctx, {
            type: 'line',
            data: {
                labels: chartLabels.length ? chartLabels : ['No Data'],
                datasets: [{
                    label: 'Sales (₹)',
                    data: chartTotals.length ? chartTotals : [0],
                    borderColor: '#0F766E',
                    backgroundColor: gradient,
                    borderWidth: 2.5,
                    fill: true,
                    tension: 0.4,
                    pointBackgroundColor: '#FFFFFF',
                    pointBorderColor: '#0F766E',
                    pointBorderWidth: 2.5,
                    pointRadius: 4,
                    pointHoverRadius: 6
                }]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: { display: false },
                    tooltip: {
                        backgroundColor: '#0B2533', padding: 10, cornerRadius: 8,
                        callbacks: { label: (c) => ' ₹' + Number(c.parsed.y).toLocaleString('en-IN') }
                    }
                },
                scales: {
                    x: { grid: { display: false }, ticks: { color: '#64748B', font: { size: 12 } } },
                    y: { beginAtZero: true, grid: { color: '#F1F5F9' }, ticks: { color: '#64748B', font: { size: 12 }, callback: (v) => '₹' + Number(v).toLocaleString('en-IN') } }
                }
            }
        });
    </script>
</asp:Content>

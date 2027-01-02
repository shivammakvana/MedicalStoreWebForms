<%@ Page Title="New Sale Bill" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SaleCreate.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Sales.SaleCreate" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        .pos-topbar {
            background: #fff;
            border: 1px solid var(--mc-border, #e2e8f0);
            border-radius: 12px;
            padding: 10px 16px;
        }
        .pos-bill-badge {
            background: #e6f7f5;
            color: #0d9488;
            border: 1px solid #99f6e4;
            font-weight: 700;
            font-size: 12.5px;
            padding: 4px 10px;
            border-radius: 999px;
        }
        .pos-shift-pill {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 999px;
            padding: 4px 12px;
            font-size: 12px;
            color: #475569;
        }
        .pos-shift-pill strong { color: #1e293b; }
        .pos-card {
            background: #fff;
            border: 1px solid var(--mc-border, #e2e8f0);
            border-radius: 12px;
            box-shadow: 0 1px 2px rgba(15, 23, 42, 0.04);
        }
        .pos-card-header {
            padding: 11px 16px;
            border-bottom: 1px solid #edf2f7;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 8px;
        }
        .pos-grid th {
            font-size: 11.5px;
            text-transform: uppercase;
            letter-spacing: 0.03em;
            color: #64748b;
            font-weight: 600;
            background: #f8fafc;
            border-bottom: 1px solid #e2e8f0;
            padding: 8px 8px;
            white-space: nowrap;
        }
        .pos-grid td {
            padding: 7px 8px;
            vertical-align: middle;
            border-bottom: 1px solid #f1f5f9;
            font-size: 13px;
        }
        .pos-grid tr.pos-row-active td {
            background: #f0f9ff;
        }
        .pos-grid tr.pos-search-row td {
            background: #fff;
            border-bottom: none;
            padding: 10px 8px;
        }
        .pos-search-wrap { position: relative; }
        .pos-ac-menu {
            position: absolute;
            top: calc(100% + 4px);
            left: 0;
            right: 0;
            min-width: 340px;
            max-height: 270px;
            overflow-y: auto;
            background: #fff;
            border: 1px solid #cbd5e1;
            border-radius: 10px;
            box-shadow: 0 10px 28px rgba(15, 23, 42, 0.14);
            z-index: 1060;
            display: none;
        }
        .pos-ac-item {
            padding: 8px 12px;
            cursor: pointer;
            border-bottom: 1px solid #f1f5f9;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 8px;
        }
        .pos-ac-item:last-child { border-bottom: none; }
        .pos-ac-item:hover, .pos-ac-item.active {
            background: #f0fdfa;
        }
        .pos-mode-toggle {
            display: inline-flex;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            overflow: hidden;
            font-size: 11px;
            font-weight: 700;
        }
        .pos-mode-toggle button {
            border: none;
            background: #fff;
            color: #64748b;
            padding: 3px 8px;
            cursor: pointer;
            transition: all 0.12s;
        }
        .pos-mode-toggle button.active {
            background: #0d9488;
            color: #fff;
        }
        .pos-unit-locked {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            background: #f1f5f9;
            color: #475569;
            border: 1px solid #e2e8f0;
            border-radius: 6px;
            padding: 2px 8px;
            font-size: 11.5px;
            font-weight: 600;
            white-space: nowrap;
        }
        .pos-stk-ok {
            background: #dcfce7;
            color: #166534;
            border-radius: 999px;
            padding: 2px 8px;
            font-size: 11.5px;
            font-weight: 600;
            white-space: nowrap;
        }
        .pos-stk-low {
            background: #fef3c7;
            color: #92400e;
            border-radius: 999px;
            padding: 2px 8px;
            font-size: 11.5px;
            font-weight: 600;
            white-space: nowrap;
        }
        .pos-stk-out {
            background: #fee2e2;
            color: #991b1b;
            border-radius: 999px;
            padding: 2px 8px;
            font-size: 11.5px;
            font-weight: 600;
            white-space: nowrap;
        }
        .pos-qty-input {
            width: 58px;
            text-align: center;
            font-weight: 600;
            padding: 3px 6px;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 13px;
        }
        .pos-qty-input:focus {
            outline: none;
            border-color: #0d9488;
            box-shadow: 0 0 0 2px rgba(13, 148, 136, 0.18);
        }
        .pos-batch-row { cursor: pointer; transition: background 0.12s; }
        .pos-batch-row:hover td { background: #f8fafc; }
        .pos-batch-row.selected td { background: #ecfdf5 !important; }
        .pos-summary-sticky {
            position: sticky;
            top: 76px;
        }
        .pos-receivable-box {
            background: linear-gradient(135deg, #f0fdfa 0%, #eff6ff 100%);
            border: 1px solid #99f6e4;
            border-radius: 10px;
            padding: 12px 14px;
        }
        .pos-receivable-label {
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.06em;
            color: #0f766e;
            text-transform: uppercase;
        }
        .pos-receivable-val {
            font-size: 30px;
            font-weight: 800;
            color: #1e3a5f;
            line-height: 1.1;
        }
        .pos-disc-toggle {
            display: inline-flex;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            overflow: hidden;
        }
        .pos-disc-toggle button {
            border: none;
            background: #f8fafc;
            color: #64748b;
            font-size: 12px;
            font-weight: 700;
            padding: 3px 9px;
            cursor: pointer;
        }
        .pos-disc-toggle button.active {
            background: #1e3a5f;
            color: #fff;
        }
        .pos-pay-pill {
            flex: 1 1 0;
            min-width: 68px;
            border: 1px solid #cbd5e1;
            background: #fff;
            color: #334155;
            border-radius: 8px;
            padding: 7px 6px;
            font-size: 12.5px;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 4px;
            transition: all 0.12s;
        }
        .pos-pay-pill.active {
            background: #0d9488;
            border-color: #0d9488;
            color: #fff;
            box-shadow: 0 2px 6px rgba(13, 148, 136, 0.28);
        }
        .pos-pay-pill.active-credit {
            background: #f59e0b;
            border-color: #f59e0b;
            color: #fff;
        }
        .pos-save-btn {
            background: #1e3a5f;
            border: none;
            color: #fff;
            font-weight: 700;
            border-radius: 9px;
            padding: 11px 16px;
            font-size: 14.5px;
            transition: background 0.15s;
        }
        .pos-save-btn:hover { background: #162c49; color: #fff; }
        .pos-shortcuts-bar {
            background: #fff;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 7px 14px;
            font-size: 12px;
            color: #64748b;
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 18px;
        }
        .pos-kbd {
            background: #f1f5f9;
            border: 1px solid #cbd5e1;
            border-radius: 5px;
            padding: 1px 6px;
            font-size: 11px;
            font-weight: 700;
            color: #1e293b;
            margin-right: 4px;
        }
        .pos-margin-bar {
            background: #f8fafc;
            border-top: 1px solid #edf2f7;
            padding: 8px 14px;
            border-bottom-left-radius: 12px;
            border-bottom-right-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            font-size: 12.5px;
        }
    </style>

    <!-- Hidden JSON payload fields for Server-Side Transactional Save -->
    <asp:HiddenField ID="hfCartJson" runat="server" ClientIDMode="Static" />
    <asp:HiddenField ID="hfDiscMode" runat="server" ClientIDMode="Static" Value="pct" />
    <asp:HiddenField ID="hfDiscValue" runat="server" ClientIDMode="Static" Value="0" />
    <asp:HiddenField ID="hfPaymentsJson" runat="server" ClientIDMode="Static" />

    <!-- Top Bar: Title + Bill No + Live Shift Summary -->
    <div class="pos-topbar d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
        <div class="d-flex flex-wrap align-items-center gap-2">
            <h5 class="fw-bold mb-0" style="color:#1e3a5f;letter-spacing:0.02em;">NEW SALE BILL</h5>
            <span class="pos-bill-badge"><i class="bi bi-hash"></i><asp:Literal ID="litBillNoBadge" runat="server" /></span>
            <a href="SaleList.aspx" class="btn btn-sm btn-light-border ms-1"><i class="bi bi-receipt me-1"></i>All Bills</a>
            <a href="SaleList.aspx?status=Due" class="btn btn-sm btn-light-border"><i class="bi bi-clock-history me-1"></i>Due</a>
        </div>
        <div class="d-flex flex-wrap align-items-center gap-2">
            <span class="pos-shift-pill">Today: <strong><asp:Literal ID="litShiftBills" runat="server" Text="0" /></strong> Bills</span>
            <span class="pos-shift-pill">Sales: <strong>&#8377;<asp:Literal ID="litShiftSales" runat="server" Text="0" /></strong></span>
            <span class="pos-shift-pill">Disc: <strong>&#8377;<asp:Literal ID="litShiftDisc" runat="server" Text="0" /></strong></span>
            <span class="pos-shift-pill">Received: <strong class="text-success">&#8377;<asp:Literal ID="litShiftRecv" runat="server" Text="0" /></strong></span>
        </div>
    </div>

    <!-- Compact Customer Row -->
    <div class="pos-card p-3 mb-3">
        <div class="row g-2 align-items-end">
            <div class="col-md-4">
                <label class="form-label small fw-semibold text-muted mb-1" for="ddlCustomer">Customer</label>
                <div class="d-flex gap-1">
                    <asp:DropDownList ID="ddlCustomer" runat="server" ClientIDMode="Static" CssClass="form-select form-select-sm" />
                    <button type="button" class="btn btn-sm btn-light-border" id="btnToggleNewCust" title="Add New Customer Details"><i class="bi bi-person-plus"></i></button>
                </div>
            </div>
            <div class="col-md-3">
                <label class="form-label small fw-semibold text-muted mb-1" for="txtNewCustPhone">Mobile</label>
                <asp:TextBox ID="txtNewCustPhone" runat="server" ClientIDMode="Static" CssClass="form-control form-control-sm" placeholder="10-digit mobile (optional)" />
            </div>
            <div class="col-md-5">
                <label class="form-label small fw-semibold text-muted mb-1" for="txtNotes">Bill Notes</label>
                <asp:TextBox ID="txtNotes" runat="server" ClientIDMode="Static" CssClass="form-control form-control-sm" placeholder="Optional bill notes or prescription ref..." />
            </div>
        </div>
        <div id="newCustomerExtra" class="row g-2 mt-2 pt-2 border-top" style="display:none;">
            <div class="col-4 col-md-2">
                <asp:DropDownList ID="ddlNewCustTitle" runat="server" ClientIDMode="Static" CssClass="form-select form-select-sm">
                    <asp:ListItem Text="Title" Value="" />
                    <asp:ListItem Text="Mr." Value="Mr." />
                    <asp:ListItem Text="Ms." Value="Ms." />
                    <asp:ListItem Text="Dr." Value="Dr." />
                </asp:DropDownList>
            </div>
            <div class="col-8 col-md-5">
                <asp:TextBox ID="txtNewCustName" runat="server" ClientIDMode="Static" CssClass="form-control form-control-sm" placeholder="New customer full name (saved with bill)" />
            </div>
            <div class="col-12 col-md-5">
                <asp:TextBox ID="txtNewCustAddress" runat="server" ClientIDMode="Static" CssClass="form-control form-control-sm" placeholder="Address (optional)" />
            </div>
        </div>
    </div>

    <!-- Main 2-Column POS Workspace -->
    <div class="row g-3 mb-3">
        <!-- LEFT COLUMN: Medicine Entry Grid + Batch Details -->
        <div class="col-lg-8 col-xl-8">
            <div class="pos-card mb-3">
                <div class="pos-card-header">
                    <div class="fw-bold" style="color:#1e293b;"><i class="bi bi-cart3 me-1" style="color:#0d9488;"></i> Medicine Entry Grid</div>
                    <span class="text-muted small"><span id="posItemCount">0</span> item(s)</span>
                </div>
                <div class="table-responsive" style="overflow:visible;">
                    <table class="table pos-grid mb-0">
                        <thead>
                            <tr>
                                <th style="width:30px;">#</th>
                                <th>Medicine</th>
                                <th style="width:92px;">Batch</th>
                                <th style="width:62px;">Exp.</th>
                                <th style="width:68px;" class="text-center">Stk</th>
                                <th style="width:88px;" class="text-center">Mode</th>
                                <th style="width:68px;" class="text-center">Qty</th>
                                <th style="width:74px;" class="text-end">Rate</th>
                                <th style="width:48px;" class="text-center">GST</th>
                                <th style="width:82px;" class="text-end">Amount</th>
                                <th style="width:32px;"></th>
                            </tr>
                        </thead>
                        <tbody id="posGridBody">
                            <!-- Rendered dynamically by JS -->
                        </tbody>
                        <tfoot>
                            <tr class="pos-search-row">
                                <td class="text-muted fw-semibold" id="posNextRowNum">1</td>
                                <td colspan="10">
                                    <div class="pos-search-wrap">
                                        <input type="text" id="posMedSearch" class="form-control form-control-sm"
                                               autocomplete="off"
                                               placeholder="Type medicine name or code... (Press F2 to focus, Enter on Qty for next row)"
                                               style="border-color:#93c5fd;box-shadow:0 0 0 2px rgba(59,130,246,0.08);" />
                                        <div id="posAcMenu" class="pos-ac-menu"></div>
                                    </div>
                                </td>
                            </tr>
                        </tfoot>
                    </table>
                </div>
            </div>

            <!-- Live Batch Details Strip -->
            <div class="pos-card">
                <div class="pos-card-header">
                    <div class="fw-bold small" style="color:#1e293b;">
                        <i class="bi bi-layers me-1" style="color:#0d9488;"></i>
                        Batch Details <span id="bdItemTitle" class="text-muted fw-normal">(Select a medicine row)</span>
                    </div>
                    <div class="form-check form-check-inline mb-0 small">
                        <input class="form-check-input" type="checkbox" id="chkInStockOnly" checked="checked" />
                        <label class="form-check-label text-muted" for="chkInStockOnly">In Stock Only</label>
                    </div>
                </div>
                <div class="table-responsive">
                    <table class="table mb-0" style="font-size:12.5px;">
                        <thead class="bg-light text-muted">
                            <tr>
                                <th class="ps-3 py-2 fw-semibold">Batch</th>
                                <th class="py-2 fw-semibold text-center">Strip</th>
                                <th class="py-2 fw-semibold text-center">Loose</th>
                                <th class="py-2 fw-semibold">Expiry</th>
                                <th class="py-2 fw-semibold text-end">Sale Rate</th>
                                <th class="py-2 fw-semibold text-end">MRP</th>
                                <th class="pe-3 py-2 fw-semibold text-end">Action</th>
                            </tr>
                        </thead>
                        <tbody id="posBatchBody">
                            <tr><td colspan="7" class="text-center text-muted py-3">Select or add a medicine to view available batches (earliest expiry first).</td></tr>
                        </tbody>
                    </table>
                </div>
                <!-- Privacy-Safe Margin Bar -->
                <div class="pos-margin-bar">
                    <div>
                        <span id="marginLockedText" class="text-muted"><i class="bi bi-lock-fill me-1"></i>Margin &amp; safe discount hidden</span>
                        <span id="marginOpenText" style="display:none;" class="fw-semibold text-dark">
                            <i class="bi bi-unlock-fill me-1 text-success"></i>
                            Margin: <span id="valMarginPct" class="text-success">0.0%</span>
                            &nbsp;|&nbsp;
                            Max Safe Disc: <span id="valSafeDisc" style="color:#1e3a5f;">&#8377;0.00</span>
                            <span id="valDiscWarn" class="badge bg-danger-subtle text-danger ms-2" style="display:none;">Exceeds safe margin!</span>
                        </span>
                    </div>
                    <button type="button" id="btnToggleMargin" class="btn btn-sm btn-light-border py-0 px-2" style="font-size:11.5px;">
                        <i class="bi bi-eye me-1" id="iconMarginEye"></i>Admin
                    </button>
                </div>
            </div>
        </div>

        <!-- RIGHT COLUMN: Sticky Bill Details Summary -->
        <div class="col-lg-4 col-xl-4">
            <div class="pos-card p-3 pos-summary-sticky">
                <h6 class="fw-bold mb-3 pb-2 border-bottom" style="color:#1e293b;">Bill Details</h6>

                <div class="d-flex justify-content-between align-items-center mb-2 small">
                    <span class="text-muted">Sub Total</span>
                    <strong class="text-dark">&#8377;<span id="sumSubTotal">0.00</span></strong>
                </div>

                <!-- Overall Bill Discount (Moved to Bottom!) -->
                <div class="d-flex justify-content-between align-items-center mb-2 small">
                    <span class="text-muted">Bill Discount</span>
                    <div class="d-flex align-items-center gap-2">
                        <div class="pos-disc-toggle">
                            <button type="button" id="btnDiscPct" class="active">%</button>
                            <button type="button" id="btnDiscAmt">&#8377;</button>
                        </div>
                        <input type="number" id="txtBillDiscInput" class="form-control form-control-sm text-end"
                               style="width:68px;padding:3px 6px;" value="0" min="0" step="0.01" />
                        <span class="text-danger fw-semibold" style="min-width:58px;text-align:right;">-&#8377;<span id="sumDiscAmt">0.00</span></span>
                    </div>
                </div>

                <div class="d-flex justify-content-between align-items-center mb-2 small">
                    <span class="text-muted">GST</span>
                    <strong class="text-dark">&#8377;<span id="sumGstAmt">0.00</span></strong>
                </div>

                <div class="d-flex justify-content-between align-items-center mb-3 small">
                    <span class="text-muted">Round Off</span>
                    <strong class="text-muted" id="sumRoundOff">&#8377;0.00</strong>
                </div>

                <!-- Highlighted Round-Figure Receivable -->
                <div class="pos-receivable-box mb-3">
                    <div class="pos-receivable-label mb-1">Amount Receivable</div>
                    <div class="pos-receivable-val">&#8377;<span id="sumReceivable">0</span></div>
                </div>

                <!-- One-Click Multi-Payment Pills -->
                <div class="mb-2">
                    <div class="small fw-bold text-muted text-uppercase mb-2" style="font-size:11px;letter-spacing:0.05em;">Payment Mode</div>
                    <div class="d-flex flex-wrap gap-2 mb-2">
                        <button type="button" class="pos-pay-pill active" data-mode="Cash"><i class="bi bi-check-lg pay-chk"></i>Cash</button>
                        <button type="button" class="pos-pay-pill" data-mode="UPI"><i class="bi bi-qr-code pay-chk"></i>UPI</button>
                        <button type="button" class="pos-pay-pill" data-mode="Card"><i class="bi bi-credit-card pay-chk"></i>Card</button>
                        <button type="button" class="pos-pay-pill" data-mode="Credit"><i class="bi bi-clock pay-chk"></i>Credit</button>
                    </div>
                    <div id="posPayInputs" class="d-flex flex-column gap-2 mt-2"></div>
                    <div class="d-flex justify-content-between align-items-center mt-2 small">
                        <span class="text-muted">Paid: <strong class="text-success">&#8377;<span id="sumPaid">0</span></strong></span>
                        <span id="sumDueWrap" class="text-success fw-semibold">Balance Due: &#8377;<span id="sumDue">0</span></span>
                    </div>
                </div>

                <asp:TextBox ID="txtPayRef" runat="server" ClientIDMode="Static" CssClass="form-control form-control-sm mb-3" placeholder="UPI Ref / Remarks (optional)" />

                <asp:Button ID="btnSaveSale" runat="server" ClientIDMode="Static" Text="Save Bill &amp; Print (F3)"
                            CssClass="pos-save-btn w-100" OnClick="btnSaveSale_Click" OnClientClick="return window.preparePosSubmit();" />
            </div>
        </div>
    </div>

    <!-- Slim Keyboard Shortcuts Footer -->
    <div class="pos-shortcuts-bar">
        <span><span class="pos-kbd">Enter</span>Next Row</span>
        <span><span class="pos-kbd">F2</span>Search Medicine</span>
        <span><span class="pos-kbd">F3</span>Save &amp; Print</span>
        <span><span class="pos-kbd">F8</span>Old Bills</span>
        <span><span class="pos-kbd">Esc</span>Clear Row</span>
    </div>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ScriptContent" runat="server">
    <script>
        (function () {
            const API = '<%= ResolveUrl("~/Handlers/PharmacyApi.ashx") %>';

            // State
            let cart = [];             // { itemId, itemName, itemCode, unit, packSize, gstPct, batchId, batchNo, expiry, stripQty, looseQty, purchaseRate, saleRate, looseSaleRate, mrp, mode ('Loose'|'Strip'), qty, unitLabel }
            let activeRowIdx = -1;
            let activeBatches = [];
            let discMode = 'pct';      // 'pct' | 'amt'
            let discVal = 0;
            let selectedPayModes = ['Cash'];
            let payAmounts = { Cash: 0, UPI: 0, Card: 0 };
            let marginVisible = false;
            let searchTimer = null;
            let acResults = [];
            let acActiveIdx = -1;

            // DOM
            const $gridBody = document.getElementById('posGridBody');
            const $nextNum = document.getElementById('posNextRowNum');
            const $itemCount = document.getElementById('posItemCount');
            const $search = document.getElementById('posMedSearch');
            const $acMenu = document.getElementById('posAcMenu');
            const $batchBody = document.getElementById('posBatchBody');
            const $bdTitle = document.getElementById('bdItemTitle');
            const $chkInStock = document.getElementById('chkInStockOnly');
            const $payInputs = document.getElementById('posPayInputs');
            const $btnDiscPct = document.getElementById('btnDiscPct');
            const $btnDiscAmt = document.getElementById('btnDiscAmt');
            const $txtDisc = document.getElementById('txtBillDiscInput');

            // Customer new fields toggle
            const $ddlCust = document.getElementById('ddlCustomer');
            const $btnNewCust = document.getElementById('btnToggleNewCust');
            const $extraCust = document.getElementById('newCustomerExtra');
            const syncCustExtra = (forceShow) => {
                if ($ddlCust.value) {
                    $extraCust.style.display = 'none';
                } else if (forceShow === true) {
                    $extraCust.style.display = $extraCust.style.display === 'none' ? 'flex' : 'none';
                }
            };
            $ddlCust?.addEventListener('change', () => syncCustExtra(false));
            $btnNewCust?.addEventListener('click', () => {
                $ddlCust.value = '';
                syncCustExtra(true);
                document.getElementById('txtNewCustName')?.focus();
            });

            // Margin toggle (privacy-safe)
            document.getElementById('btnToggleMargin')?.addEventListener('click', () => {
                marginVisible = !marginVisible;
                document.getElementById('marginLockedText').style.display = marginVisible ? 'none' : 'inline';
                document.getElementById('marginOpenText').style.display = marginVisible ? 'inline' : 'none';
                document.getElementById('iconMarginEye').className = marginVisible ? 'bi bi-eye-slash me-1' : 'bi bi-eye me-1';
                recalcTotals();
            });

            // Helpers
            const escHtml = (s) => String(s ?? '').replace(/[&<>"']/g, m => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[m]));
            const fmt2 = (n) => (Number(n) || 0).toFixed(2);
            const getEffectiveRate = (line) => {
                if (line.packSize > 1 && line.mode === 'Loose') {
                    return line.looseSaleRate > 0 ? line.looseSaleRate : (line.saleRate > 0 ? line.saleRate / line.packSize : line.mrp / line.packSize);
                }
                return line.saleRate > 0 ? line.saleRate : line.mrp;
            };
            const getUnitCost = (line) => {
                if (line.packSize > 1 && line.mode === 'Loose') return line.purchaseRate / line.packSize;
                return line.purchaseRate;
            };
            const getAvailUnits = (line) => {
                const totalUnits = (line.stripQty * line.packSize) + line.looseQty;
                return (line.packSize > 1 && line.mode === 'Loose') ? totalUnits : line.stripQty;
            };

            // Search Medicine (Autocomplete)
            const fetchItems = async (q) => {
                const res = await fetch(`${API}?action=searchitems&q=${encodeURIComponent(q || '')}`);
                if (!res.ok) return [];
                return await res.json();
            };

            const renderAc = () => {
                if (!acResults.length) {
                    $acMenu.innerHTML = '<div class="p-2 text-muted small text-center">No matching medicine found.</div>';
                    $acMenu.style.display = 'block';
                    return;
                }
                $acMenu.innerHTML = acResults.map((it, i) => {
                    const stkCls = it.totalStripStock <= 0 && it.totalLooseStock <= 0 ? 'pos-stk-out' : (it.totalStripStock < 5 ? 'pos-stk-low' : 'pos-stk-ok');
                    const stkTxt = it.packSize > 1 ? `S:${it.totalStripStock} L:${it.totalLooseStock}` : `${it.totalStripStock} ${it.unit}`;
                    return `<div class="pos-ac-item ${i === acActiveIdx ? 'active' : ''}" data-idx="${i}">
                        <div>
                            <div class="fw-semibold text-dark" style="font-size:13px;">${escHtml(it.itemName)}</div>
                            <div class="text-muted" style="font-size:11px;">${escHtml(it.itemCode)} · ${escHtml(it.categoryName || it.unit)} · Pack ${it.packSize} · GST ${it.gstPercent}%</div>
                        </div>
                        <span class="${stkCls}">${escHtml(stkTxt)}</span>
                    </div>`;
                }).join('');
                $acMenu.style.display = 'block';
            };

            $search.addEventListener('input', () => {
                clearTimeout(searchTimer);
                searchTimer = setTimeout(async () => {
                    acResults = await fetchItems($search.value.trim());
                    acActiveIdx = acResults.length ? 0 : -1;
                    renderAc();
                }, 160);
            });

            $search.addEventListener('focus', async () => {
                if (!$search.value.trim() && !acResults.length) {
                    acResults = await fetchItems('');
                    acActiveIdx = acResults.length ? 0 : -1;
                }
                if (acResults.length) renderAc();
            });

            $search.addEventListener('keydown', (e) => {
                if (e.key === 'ArrowDown') {
                    e.preventDefault();
                    if (acResults.length) { acActiveIdx = (acActiveIdx + 1) % acResults.length; renderAc(); }
                } else if (e.key === 'ArrowUp') {
                    e.preventDefault();
                    if (acResults.length) { acActiveIdx = (acActiveIdx - 1 + acResults.length) % acResults.length; renderAc(); }
                } else if (e.key === 'Enter') {
                    e.preventDefault();
                    if (acResults.length && acActiveIdx >= 0) {
                        selectMedicine(acResults[acActiveIdx]);
                    }
                } else if (e.key === 'Escape') {
                    $acMenu.style.display = 'none';
                }
            });

            $acMenu.addEventListener('click', (e) => {
                const row = e.target.closest('.pos-ac-item');
                if (!row) return;
                const idx = parseInt(row.dataset.idx, 10);
                if (!isNaN(idx) && acResults[idx]) selectMedicine(acResults[idx]);
            });

            document.addEventListener('click', (e) => {
                if (!e.target.closest('.pos-search-wrap')) $acMenu.style.display = 'none';
            });

            // Select Medicine -> Auto-fetch FEFO batch -> Default Loose (if PackSize>1) or Unit (if PackSize=1)
            const selectMedicine = async (item) => {
                $acMenu.style.display = 'none';
                $search.value = '';
                const batches = await loadBatches(item.itemId, true);
                if (!batches.length) {
                    alert(`No stock available for "${item.itemName}".`);
                    $search.focus();
                    return;
                }
                const b = batches[0]; // Earliest expiry (FEFO)
                const isMulti = item.packSize > 1;
                const line = {
                    itemId: item.itemId,
                    itemName: item.itemName,
                    itemCode: item.itemCode,
                    unit: item.unit || 'Unit',
                    packSize: item.packSize,
                    gstPct: Number(item.gstPercent) || 0,
                    batchId: b.batchId,
                    batchNo: b.batchNo,
                    expiry: b.expiry,
                    stripQty: b.stripQty,
                    looseQty: b.looseQty,
                    purchaseRate: Number(b.purchaseRate) || 0,
                    saleRate: Number(b.saleRate) || 0,
                    looseSaleRate: Number(b.looseSaleRate) || 0,
                    mrp: Number(b.mrp) || 0,
                    mode: isMulti ? 'Loose' : 'Strip',
                    qty: 1
                };
                cart.push(line);
                activeRowIdx = cart.length - 1;
                renderGrid();
                renderBatchPanel(line, batches);
                recalcTotals();

                // Auto-focus Qty input of newly added row
                setTimeout(() => {
                    const qtyEl = document.querySelector(`.pos-qty-input[data-idx="${activeRowIdx}"]`);
                    if (qtyEl) { qtyEl.focus(); qtyEl.select(); }
                }, 20);
            };

            const loadBatches = async (itemId, inStockOnly) => {
                const res = await fetch(`${API}?action=getbatches&itemId=${itemId}&inStockOnly=${inStockOnly ? 1 : 0}`);
                if (!res.ok) return [];
                const data = await res.json();
                activeBatches = data;
                return data;
            };

            const renderBatchPanel = (line, batches) => {
                if (!line) {
                    $bdTitle.textContent = '(Select a medicine row)';
                    $batchBody.innerHTML = '<tr><td colspan="7" class="text-center text-muted py-3">Select or add a medicine to view available batches.</td></tr>';
                    return;
                }
                $bdTitle.innerHTML = `(Active: <strong class="text-dark">${escHtml(line.itemName)}</strong> · Pack ${line.packSize})`;
                if (!batches || !batches.length) {
                    $batchBody.innerHTML = '<tr><td colspan="7" class="text-center text-muted py-3">No batches match current filter.</td></tr>';
                    return;
                }
                $batchBody.innerHTML = batches.map(b => {
                    const isSel = b.batchId === line.batchId;
                    return `<tr class="pos-batch-row ${isSel ? 'selected' : ''}" data-batchid="${b.batchId}">
                        <td class="ps-3 fw-semibold">${escHtml(b.batchNo)}</td>
                        <td class="text-center">${b.stripQty}</td>
                        <td class="text-center">${b.looseQty}</td>
                        <td>${escHtml(b.expiryFull || b.expiry)}</td>
                        <td class="text-end">&#8377;${fmt2(b.saleRate)}</td>
                        <td class="text-end fw-semibold">&#8377;${fmt2(b.mrp)}</td>
                        <td class="pe-3 text-end">${isSel ? '<span class="badge bg-success"><i class="bi bi-check-lg me-1"></i>Selected</span>' : '<span class="btn btn-sm btn-light-border py-0 px-2" style="font-size:11px;">Pick</span>'}</td>
                    </tr>`;
                }).join('');
            };

            $chkInStock.addEventListener('change', async () => {
                if (activeRowIdx >= 0 && cart[activeRowIdx]) {
                    const bList = await loadBatches(cart[activeRowIdx].itemId, $chkInStock.checked);
                    renderBatchPanel(cart[activeRowIdx], bList);
                }
            });

            $batchBody.addEventListener('click', (e) => {
                const tr = e.target.closest('.pos-batch-row');
                if (!tr || activeRowIdx < 0 || !cart[activeRowIdx]) return;
                const bid = parseInt(tr.dataset.batchid, 10);
                const chosen = activeBatches.find(x => x.batchId === bid);
                if (!chosen) return;
                const line = cart[activeRowIdx];
                line.batchId = chosen.batchId;
                line.batchNo = chosen.batchNo;
                line.expiry = chosen.expiry;
                line.stripQty = chosen.stripQty;
                line.looseQty = chosen.looseQty;
                line.purchaseRate = Number(chosen.purchaseRate) || 0;
                line.saleRate = Number(chosen.saleRate) || 0;
                line.looseSaleRate = Number(chosen.looseSaleRate) || 0;
                line.mrp = Number(chosen.mrp) || 0;
                renderGrid();
                renderBatchPanel(line, activeBatches);
                recalcTotals();
            });

            // Render Main Grid
            const renderGrid = () => {
                $nextNum.textContent = String(cart.length + 1);
                $itemCount.textContent = String(cart.length);

                $gridBody.innerHTML = cart.map((line, i) => {
                    const rate = getEffectiveRate(line);
                    const lineBase = rate * line.qty;
                    const stkAvail = line.stripQty;
                    const stkCls = stkAvail <= 0 && line.looseQty <= 0 ? 'pos-stk-out' : (stkAvail < 5 ? 'pos-stk-low' : 'pos-stk-ok');
                    const stkLabel = stkAvail < 5 && stkAvail > 0 ? `${stkAvail} Low` : (line.packSize > 1 && line.looseQty > 0 ? `${stkAvail}s ${line.looseQty}l` : `${stkAvail}`);

                    const modeHtml = line.packSize > 1
                        ? `<div class="pos-mode-toggle">
                             <button type="button" class="mode-btn ${line.mode === 'Loose' ? 'active' : ''}" data-idx="${i}" data-mode="Loose">L</button>
                             <button type="button" class="mode-btn ${line.mode === 'Strip' ? 'active' : ''}" data-idx="${i}" data-mode="Strip">S</button>
                           </div>`
                        : `<span class="pos-unit-locked"><i class="bi bi-lock-fill" style="font-size:9px;"></i>${escHtml(line.unit || 'Unit')}</span>`;

                    return `<tr class="${i === activeRowIdx ? 'pos-row-active' : ''}" data-row="${i}">
                        <td class="text-muted fw-semibold">${i + 1}</td>
                        <td class="fw-semibold text-dark">${escHtml(line.itemName)}</td>
                        <td class="text-muted small">${escHtml(line.batchNo)}</td>
                        <td class="text-muted small">${escHtml(line.expiry)}</td>
                        <td class="text-center"><span class="${stkCls}">${escHtml(stkLabel)}</span></td>
                        <td class="text-center">${modeHtml}</td>
                        <td class="text-center">
                            <input type="number" min="1" step="1" class="pos-qty-input" data-idx="${i}" value="${line.qty}" />
                        </td>
                        <td class="text-end">&#8377;${fmt2(rate)}</td>
                        <td class="text-center text-muted small">${line.gstPct}%</td>
                        <td class="text-end fw-semibold">&#8377;${fmt2(lineBase)}</td>
                        <td class="text-end">
                            <button type="button" class="btn btn-sm text-danger p-0 border-0 remove-row-btn" data-idx="${i}" title="Remove"><i class="bi bi-x-lg"></i></button>
                        </td>
                    </tr>`;
                }).join('');
            };

            // Grid Events
            $gridBody.addEventListener('click', async (e) => {
                const modeBtn = e.target.closest('.mode-btn');
                if (modeBtn) {
                    const idx = parseInt(modeBtn.dataset.idx, 10);
                    cart[idx].mode = modeBtn.dataset.mode;
                    activeRowIdx = idx;
                    renderGrid();
                    recalcTotals();
                    return;
                }
                const rmBtn = e.target.closest('.remove-row-btn');
                if (rmBtn) {
                    const idx = parseInt(rmBtn.dataset.idx, 10);
                    cart.splice(idx, 1);
                    activeRowIdx = cart.length ? Math.min(idx, cart.length - 1) : -1;
                    renderGrid();
                    if (activeRowIdx >= 0) {
                        const bList = await loadBatches(cart[activeRowIdx].itemId, $chkInStock.checked);
                        renderBatchPanel(cart[activeRowIdx], bList);
                    } else {
                        renderBatchPanel(null, []);
                    }
                    recalcTotals();
                    return;
                }
                const tr = e.target.closest('tr[data-row]');
                if (tr) {
                    const idx = parseInt(tr.dataset.row, 10);
                    if (idx !== activeRowIdx && cart[idx]) {
                        activeRowIdx = idx;
                        $gridBody.querySelectorAll('tr').forEach(r => r.classList.remove('pos-row-active'));
                        tr.classList.add('pos-row-active');
                        const bList = await loadBatches(cart[idx].itemId, $chkInStock.checked);
                        renderBatchPanel(cart[idx], bList);
                    }
                }
            });

            $gridBody.addEventListener('input', (e) => {
                const qtyEl = e.target.closest('.pos-qty-input');
                if (!qtyEl) return;
                const idx = parseInt(qtyEl.dataset.idx, 10);
                let val = parseInt(qtyEl.value, 10);
                if (isNaN(val) || val < 1) val = 1;
                cart[idx].qty = val;
                const tr = qtyEl.closest('tr');
                if (tr) {
                    const rate = getEffectiveRate(cart[idx]);
                    tr.cells[9].innerHTML = `&#8377;${fmt2(rate * val)}`;
                }
                recalcTotals();
            });

            // KEYBOARD: Enter in Qty -> Jump to Next Row (Medicine Search)
            $gridBody.addEventListener('keydown', (e) => {
                const qtyEl = e.target.closest('.pos-qty-input');
                if (qtyEl && e.key === 'Enter') {
                    e.preventDefault();
                    $search.focus();
                }
            });

            // Bill Discount Controls
            $btnDiscPct.addEventListener('click', () => {
                discMode = 'pct';
                $btnDiscPct.classList.add('active');
                $btnDiscAmt.classList.remove('active');
                recalcTotals();
            });
            $btnDiscAmt.addEventListener('click', () => {
                discMode = 'amt';
                $btnDiscAmt.classList.add('active');
                $btnDiscPct.classList.remove('active');
                recalcTotals();
            });
            $txtDisc.addEventListener('input', () => {
                discVal = Math.max(0, parseFloat($txtDisc.value) || 0);
                recalcTotals();
            });

            // Payment Pills
            const renderPayInputs = (receivable) => {
                const activeNonCredit = selectedPayModes.filter(m => m !== 'Credit');
                if (activeNonCredit.length === 1 && selectedPayModes.length === 1) {
                    payAmounts[activeNonCredit[0]] = receivable;
                }
                if (selectedPayModes.length === 1 && selectedPayModes[0] === 'Credit') {
                    $payInputs.innerHTML = '<div class="small text-warning fw-semibold"><i class="bi bi-info-circle me-1"></i>Full bill will be saved as Credit (Due).</div>';
                    updatePaidDue(receivable);
                    return;
                }
                $payInputs.innerHTML = activeNonCredit.map(m => {
                    const v = payAmounts[m] !== undefined ? payAmounts[m] : 0;
                    return `<div class="d-flex align-items-center justify-content-between gap-2">
                        <span class="small text-muted fw-semibold" style="min-width:65px;">${m} Amt</span>
                        <input type="number" step="1" min="0" class="form-control form-control-sm text-end fw-semibold pos-pay-inp" data-mode="${m}" value="${v}" />
                    </div>`;
                }).join('');
                updatePaidDue(receivable);
            };

            const updatePaidDue = (receivable) => {
                let paid = 0;
                selectedPayModes.filter(m => m !== 'Credit').forEach(m => { paid += Math.max(0, Number(payAmounts[m]) || 0); });
                const due = receivable - paid;
                document.getElementById('sumPaid').textContent = fmt2(paid).replace(/\.00$/, '');
                document.getElementById('sumDue').textContent = fmt2(Math.max(0, due)).replace(/\.00$/, '');
                const wrap = document.getElementById('sumDueWrap');
                if (due < -0.01) {
                    wrap.className = 'text-danger fw-bold';
                    wrap.innerHTML = `Overpaid: &#8377;<span id="sumDue">${fmt2(Math.abs(due))}</span>`;
                } else if (due <= 0.01) {
                    wrap.className = 'text-success fw-semibold';
                    wrap.innerHTML = `Balance Due: &#8377;<span id="sumDue">0</span>`;
                } else {
                    wrap.className = 'text-danger fw-semibold';
                    wrap.innerHTML = `Balance Due: &#8377;<span id="sumDue">${fmt2(due).replace(/\.00$/, '')}</span>`;
                }
            };

            $payInputs.addEventListener('input', (e) => {
                const inp = e.target.closest('.pos-pay-inp');
                if (!inp) return;
                payAmounts[inp.dataset.mode] = Math.max(0, parseFloat(inp.value) || 0);
                updatePaidDue(window.__posReceivable || 0);
            });

            document.querySelectorAll('.pos-pay-pill').forEach(btn => {
                btn.addEventListener('click', () => {
                    const mode = btn.dataset.mode;
                    if (mode === 'Credit') {
                        selectedPayModes = ['Credit'];
                        payAmounts = { Cash: 0, UPI: 0, Card: 0 };
                    } else {
                        selectedPayModes = selectedPayModes.filter(m => m !== 'Credit');
                        const idx = selectedPayModes.indexOf(mode);
                        if (idx >= 0) {
                            if (selectedPayModes.length > 1) selectedPayModes.splice(idx, 1);
                        } else {
                            selectedPayModes.push(mode);
                        }
                    }
                    document.querySelectorAll('.pos-pay-pill').forEach(b => {
                        const m = b.dataset.mode;
                        b.classList.remove('active', 'active-credit');
                        if (selectedPayModes.includes(m)) {
                            b.classList.add(m === 'Credit' ? 'active-credit' : 'active');
                        }
                    });
                    renderPayInputs(window.__posReceivable || 0);
                });
            });

            // Recalculate Totals (Round-Figure using Math.Floor: 50.69 -> 50)
            const recalcTotals = () => {
                let subTotal = 0;
                let totalCost = 0;
                cart.forEach(l => {
                    const r = getEffectiveRate(l);
                    subTotal += r * l.qty;
                    totalCost += getUnitCost(l) * l.qty;
                });

                let billDiscAmt = 0;
                if (discMode === 'pct') {
                    const pct = Math.min(100, Math.max(0, discVal));
                    billDiscAmt = subTotal * pct / 100;
                } else {
                    billDiscAmt = Math.min(subTotal, Math.max(0, discVal));
                }

                // GST computed proportionally after overall bill discount
                const discRatio = subTotal > 0 ? (subTotal - billDiscAmt) / subTotal : 1;
                let gstAmt = 0;
                cart.forEach(l => {
                    const lineNet = (getEffectiveRate(l) * l.qty) * discRatio;
                    gstAmt += lineNet * (l.gstPct / 100);
                });

                const rawTotal = subTotal - billDiscAmt + gstAmt;
                const receivable = Math.floor(rawTotal); // Always round down: 50.69 -> 50
                const roundOff = receivable - rawTotal;
                window.__posReceivable = receivable;

                document.getElementById('sumSubTotal').textContent = fmt2(subTotal);
                document.getElementById('sumDiscAmt').textContent = fmt2(billDiscAmt);
                document.getElementById('sumGstAmt').textContent = fmt2(gstAmt);
                document.getElementById('sumRoundOff').textContent = (roundOff < 0 ? '-' : '') + '₹' + fmt2(Math.abs(roundOff));
                document.getElementById('sumReceivable').textContent = String(receivable);

                // Margin / Safe Discount (Admin toggle)
                const safeDisc = Math.max(0, subTotal - totalCost);
                const marginPct = subTotal > 0 ? ((subTotal - totalCost) / subTotal) * 100 : 0;
                document.getElementById('valMarginPct').textContent = marginPct.toFixed(1) + '%';
                document.getElementById('valSafeDisc').textContent = '₹' + fmt2(safeDisc);
                document.getElementById('valDiscWarn').style.display = (billDiscAmt > safeDisc + 0.01 && subTotal > 0) ? 'inline-block' : 'none';

                renderPayInputs(receivable);
            };

            // Global Keyboard Shortcuts
            document.addEventListener('keydown', (e) => {
                if (e.key === 'F2') {
                    e.preventDefault();
                    $search.focus();
                } else if (e.key === 'F3') {
                    e.preventDefault();
                    document.getElementById('btnSaveSale')?.click();
                } else if (e.key === 'F8') {
                    e.preventDefault();
                    window.location.href = 'SaleList.aspx';
                } else if (e.key === 'Escape' && document.activeElement === $search) {
                    $search.value = '';
                    $acMenu.style.display = 'none';
                }
            });

            // Prepare hidden JSON before ASP.NET PostBack
            window.preparePosSubmit = function () {
                if (!cart.length) {
                    alert('Please add at least one medicine to the bill.');
                    $search.focus();
                    return false;
                }
                const receivable = window.__posReceivable || 0;
                const payloadItems = cart.map(l => ({
                    itemId: l.itemId,
                    batchId: l.batchId,
                    mode: l.mode,
                    qty: l.qty
                }));
                const payloadPayments = selectedPayModes
                    .filter(m => m !== 'Credit')
                    .map(m => ({ mode: m, amount: Math.max(0, Number(payAmounts[m]) || 0) }))
                    .filter(p => p.amount > 0);

                const totalPaid = payloadPayments.reduce((s, p) => s + p.amount, 0);
                if (totalPaid > receivable + 0.01) {
                    alert(`Total payment (₹${fmt2(totalPaid)}) cannot exceed receivable amount (₹${receivable}).`);
                    return false;
                }

                document.getElementById('hfCartJson').value = JSON.stringify(payloadItems);
                document.getElementById('hfDiscMode').value = discMode;
                document.getElementById('hfDiscValue').value = String(discVal || 0);
                document.getElementById('hfPaymentsJson').value = JSON.stringify(payloadPayments);
                return true;
            };

            // Initial focus & totals
            recalcTotals();
            setTimeout(() => $search.focus(), 100);
        })();
    </script>
</asp:Content>

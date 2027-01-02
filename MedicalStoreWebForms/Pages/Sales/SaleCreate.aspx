<%@ Page Title="New Sale Bill" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SaleCreate.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Sales.SaleCreate" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <!-- Sales Module Navigation Tabs -->
    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
        <div class="d-flex flex-wrap gap-2">
            <a href="SaleCreate.aspx" class="btn btn-primary"><i class="bi bi-plus-lg me-1"></i> New Sale Bill</a>
            <a href="SaleList.aspx" class="btn btn-light-border"><i class="bi bi-receipt me-1"></i> All Bills</a>
            <a href="SaleList.aspx?status=Due" class="btn btn-light-border"><i class="bi bi-clock-history me-1"></i> Due Bills</a>
        </div>
    </div>

    <div class="card mb-3">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Customer &amp; Bill Details</div>
            <span class="mc-badge mc-badge-teal"><i class="bi bi-hash"></i> Auto Serial Bill No</span>
        </div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">Customer</label>
                    <div class="input-group">
                        <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select" />
                        <button type="button" class="btn btn-outline-primary" data-bs-toggle="modal" data-bs-target="#quickCustomerModal" title="Quick Add Customer">
                            <i class="bi bi-person-plus"></i> New
                        </button>
                    </div>
                    <asp:HiddenField ID="hfQuickCustomerId" runat="server" />
                </div>
                <div class="col-md-4">
                    <label class="form-label">Bill No <span class="text-muted fw-normal small">(auto-assigned on save)</span></label>
                    <asp:TextBox ID="txtBillNo" runat="server" CssClass="form-control bg-light fw-semibold" ReadOnly="true" />
                </div>
                <div class="col-md-4"><label class="form-label">Notes</label><asp:TextBox ID="txtNotes" runat="server" CssClass="form-control" placeholder="Optional notes" /></div>
            </div>
        </div>
    </div>

    <div class="card mb-3">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Add Medicine to Bill</div>
            <asp:Button ID="btnAddItem" runat="server" Text="+ Add to Bill" CssClass="btn btn-sm btn-outline-primary" OnClick="btnAddItem_Click" />
        </div>
        <div class="card-body">
            <div class="row g-2 align-items-end">
                <div class="col-md-3">
                    <label class="form-label">Medicine *</label>
                    <asp:DropDownList ID="ddlItem" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlItem_SelectedIndexChanged" />
                </div>
                <div class="col-md-3">
                    <label class="form-label">Batch *</label>
                    <asp:DropDownList ID="ddlBatch" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlBatch_SelectedIndexChanged" />
                </div>
                <div class="col-md-2">
                    <label class="form-label">Sale Mode</label>
                    <asp:DropDownList ID="ddlMode" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlMode_SelectedIndexChanged">
                        <asp:ListItem Text="Strip" Value="Strip" />
                        <asp:ListItem Text="Loose" Value="Loose" />
                    </asp:DropDownList>
                </div>
                <div class="col-md-1"><label class="form-label">Qty *</label><asp:TextBox ID="txtQty" runat="server" CssClass="form-control" TextMode="Number" Text="1" /></div>
                <div class="col-md-1"><label class="form-label">Rate</label><asp:TextBox ID="txtRate" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" /></div>
                <div class="col-md-1"><label class="form-label">Disc %</label><asp:TextBox ID="txtDisc" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" /></div>
                <div class="col-md-1"><label class="form-label">GST %</label><asp:TextBox ID="txtGST" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" /></div>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="card-header"><div class="fw-bold">Bill Summary</div></div>
        <div class="table-responsive">
            <table class="table mb-0">
                <thead><tr><th>Medicine</th><th>Batch</th><th>Mode</th><th>Qty</th><th>Rate</th><th>Disc %</th><th>GST %</th><th class="text-end">Amount</th><th></th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptLines" runat="server" OnItemCommand="rptLines_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("ItemName") %></td>
                                <td><%# Eval("BatchNo") %></td>
                                <td><span class="mc-badge mc-badge-info"><%# Eval("SaleMode") %></span></td>
                                <td><%# Eval("Quantity") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("SaleRate")).ToString("N2") %></td>
                                <td><%# Convert.ToDecimal(Eval("DiscountPct")).ToString("0.##") %>%</td>
                                <td><%# Convert.ToDecimal(Eval("GSTPercent")).ToString("0.##") %>%</td>
                                <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("Amount")).ToString("N2") %></td>
                                <td class="text-end"><asp:LinkButton runat="server" CommandName="RemoveRow" CommandArgument='<%# Container.ItemIndex %>' CssClass="btn btn-sm btn-outline-danger"><i class="bi bi-x"></i></asp:LinkButton></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
        <div class="card-body border-top">
            <div class="row g-3 align-items-end">
                <div class="col-md-2">
                    <label class="form-label">Payment Mode</label>
                    <asp:DropDownList ID="ddlPaymentMode" runat="server" CssClass="form-select">
                        <asp:ListItem Text="Cash" Value="Cash" />
                        <asp:ListItem Text="UPI" Value="UPI" />
                        <asp:ListItem Text="Card" Value="Card" />
                        <asp:ListItem Text="Credit (Due)" Value="Credit" />
                    </asp:DropDownList>
                </div>
                <div class="col-md-3"><label class="form-label">Transaction Ref / Remarks</label><asp:TextBox ID="txtRef" runat="server" CssClass="form-control" placeholder="UPI Ref / Due reason" /></div>
                <div class="col-md-4">
                    <div class="d-flex flex-wrap gap-3 small">
                        <span>Sub: <strong>&#8377;<asp:Literal ID="litSubTotal" runat="server" Text="0.00" /></strong></span>
                        <span>Disc: <strong>&#8377;<asp:Literal ID="litDisc" runat="server" Text="0.00" /></strong></span>
                        <span>GST: <strong>&#8377;<asp:Literal ID="litGST" runat="server" Text="0.00" /></strong></span>
                    </div>
                    <div class="fs-5 fw-bold mt-1" style="color:var(--mc-primary);">Total: &#8377;<asp:Literal ID="litTotal" runat="server" Text="0.00" /></div>
                </div>
                <div class="col-md-3 text-end">
                    <asp:Button ID="btnSaveSale" runat="server" Text="Save Bill &amp; Print" CssClass="btn btn-primary w-100 py-2" OnClick="btnSaveSale_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- Quick Add Customer Modal -->
    <div class="modal fade" id="quickCustomerModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:14px;">
                <div class="modal-header border-bottom">
                    <div>
                        <h6 class="modal-title fw-bold mb-0"><i class="bi bi-person-plus me-1" style="color:var(--mc-primary);"></i> Quick Add Customer</h6>
                        <div class="text-muted small">Save and auto-select without losing current bill items</div>
                    </div>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="row g-3">
                        <div class="col-4">
                            <label class="form-label" for="qcTitle">Title</label>
                            <select id="qcTitle" class="form-select">
                                <option value="">—</option>
                                <option value="Mr.">Mr.</option>
                                <option value="Ms.">Ms.</option>
                                <option value="Dr.">Dr.</option>
                            </select>
                        </div>
                        <div class="col-8">
                            <label class="form-label" for="qcName">Customer Name *</label>
                            <input type="text" id="qcName" class="form-control" placeholder="e.g., Rahul Mehta" />
                        </div>
                        <div class="col-12">
                            <label class="form-label" for="qcPhone">Phone Number</label>
                            <input type="text" id="qcPhone" class="form-control" placeholder="Optional phone number" />
                        </div>
                        <div class="col-12">
                            <label class="form-label" for="qcAddress">Address</label>
                            <input type="text" id="qcAddress" class="form-control" placeholder="Optional address" />
                        </div>
                    </div>
                </div>
                <div class="modal-footer border-top">
                    <button type="button" class="btn btn-light-border" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary px-4" id="btnQuickSaveCustomer">
                        <i class="bi bi-check-lg me-1"></i> Save &amp; Select
                    </button>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ScriptContent" runat="server">
    <script>
        (function () {
            const btnSave = document.getElementById('btnQuickSaveCustomer');
            const ddl = document.getElementById('ddlCustomer');
            const hf = document.getElementById('hfQuickCustomerId');

            // Clear hidden override when user manually picks a different customer
            ddl?.addEventListener('change', function () {
                if (hf) hf.value = ddl.value || '';
            });

            btnSave?.addEventListener('click', async function () {
                const title = document.getElementById('qcTitle').value.trim();
                const name = document.getElementById('qcName').value.trim();
                const phone = document.getElementById('qcPhone').value.trim();
                const address = document.getElementById('qcAddress').value.trim();

                if (!name) {
                    showToast('Please enter the customer name.', 'warning');
                    document.getElementById('qcName').focus();
                    return;
                }

                btnSave.disabled = true;
                try {
                    const res = await fetch('<%= ResolveUrl("~/Handlers/PharmacyApi.ashx?action=quickaddcustomer") %>', {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ title, name, phone, address })
                    });
                    const data = await res.json();
                    if (!data.success) {
                        showToast(data.message || 'Could not add customer.', 'error');
                        return;
                    }

                    const opt = document.createElement('option');
                    opt.value = data.customerId;
                    opt.textContent = data.fullName;
                    opt.selected = true;
                    ddl.appendChild(opt);
                    ddl.value = String(data.customerId);
                    if (hf) hf.value = String(data.customerId);

                    document.getElementById('qcTitle').value = '';
                    document.getElementById('qcName').value = '';
                    document.getElementById('qcPhone').value = '';
                    document.getElementById('qcAddress').value = '';

                    const modalEl = document.getElementById('quickCustomerModal');
                    bootstrap.Modal.getInstance(modalEl)?.hide();
                    showToast('Customer added and selected.', 'success');
                } catch (err) {
                    showToast('Network error while adding customer.', 'error');
                } finally {
                    btnSave.disabled = false;
                }
            });
        })();
    </script>
</asp:Content>

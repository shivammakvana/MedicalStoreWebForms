<%@ Page Title="New Purchase Entry" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PurchaseCreate.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Purchases.PurchaseCreate" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card mb-3">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Supplier &amp; Invoice Details</div>
            <a href="PurchaseList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Purchases</a>
        </div>
        <div class="card-body">
            <div class="row g-3">
                <div class="col-md-4"><label class="form-label">Supplier *</label><asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select" /></div>
                <div class="col-md-4"><label class="form-label">Invoice No</label><asp:TextBox ID="txtInvoiceNo" runat="server" CssClass="form-control" placeholder="e.g., INV-SUP-101" /></div>
                <div class="col-md-4"><label class="form-label">Notes</label><asp:TextBox ID="txtNotes" runat="server" CssClass="form-control" placeholder="Optional remarks" /></div>
            </div>
        </div>
    </div>

    <div class="card mb-3">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Add Medicine Batch</div>
            <asp:Button ID="btnAddRow" runat="server" Text="+ Add Item Row" CssClass="btn btn-sm btn-outline-primary" OnClick="btnAddRow_Click" />
        </div>
        <div class="card-body">
            <div class="row g-2 align-items-end">
                <div class="col-md-3"><label class="form-label">Medicine *</label><asp:DropDownList ID="ddlItem" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlItem_SelectedIndexChanged" /></div>
                <div class="col-md-2"><label class="form-label">Batch No *</label><asp:TextBox ID="txtBatchNo" runat="server" CssClass="form-control" placeholder="e.g., B2401" /></div>
                <div class="col-md-1"><label class="form-label">Qty *</label><asp:TextBox ID="txtQty" runat="server" CssClass="form-control" TextMode="Number" Text="10" /></div>
                <div class="col-md-1"><label class="form-label">Free</label><asp:TextBox ID="txtFreeQty" runat="server" CssClass="form-control" TextMode="Number" Text="0" /></div>
                <div class="col-md-2"><label class="form-label">Purchase Rate</label><asp:TextBox ID="txtPurRate" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" /></div>
                <div class="col-md-1"><label class="form-label">MRP</label><asp:TextBox ID="txtMRP" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" /></div>
                <div class="col-md-1"><label class="form-label">Sale Rate</label><asp:TextBox ID="txtSaleRate" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" /></div>
                <div class="col-md-1"><label class="form-label">Loose</label><asp:TextBox ID="txtLooseRate" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="0" /></div>
                <div class="col-md-2 mt-2"><label class="form-label">GST %</label><asp:TextBox ID="txtGST" runat="server" CssClass="form-control" TextMode="Number" step="0.01" Text="12" /></div>
                <div class="col-md-2 mt-2"><label class="form-label">Pack Size</label><asp:TextBox ID="txtPackSize" runat="server" CssClass="form-control" TextMode="Number" Text="10" /></div>
                <div class="col-md-3 mt-2"><label class="form-label">Expiry Date *</label><asp:TextBox ID="txtExpiry" runat="server" CssClass="form-control" TextMode="Date" /></div>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="card-header"><div class="fw-bold">Invoice Items</div></div>
        <div class="table-responsive">
            <table class="table mb-0">
                <thead><tr><th>Medicine</th><th>Batch</th><th>Qty (+Free)</th><th>Pur. Rate</th><th>MRP</th><th>GST %</th><th>Expiry</th><th class="text-end">Amount</th><th></th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptLines" runat="server" OnItemCommand="rptLines_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("ItemName") %></td>
                                <td><%# Eval("BatchNo") %></td>
                                <td><%# Eval("Quantity") %> (+<%# Eval("FreeQty") %>)</td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("PurchaseRate")).ToString("N2") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("MRP")).ToString("N2") %></td>
                                <td><%# Convert.ToDecimal(Eval("GSTPercent")).ToString("0.##") %>%</td>
                                <td><%# Convert.ToDateTime(Eval("ExpiryDate")).ToString("MMM yyyy") %></td>
                                <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("Amount")).ToString("N2") %></td>
                                <td class="text-end">
                                    <asp:LinkButton runat="server" CommandName="RemoveRow" CommandArgument='<%# Container.ItemIndex %>' CssClass="btn btn-sm btn-outline-danger"><i class="bi bi-x"></i></asp:LinkButton>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
        <div class="card-body d-flex flex-wrap justify-content-between align-items-center border-top gap-3">
            <div class="d-flex gap-4">
                <div><span class="text-muted small">Sub Total:</span> <strong>&#8377;<asp:Literal ID="litSubTotal" runat="server" Text="0.00" /></strong></div>
                <div><span class="text-muted small">GST:</span> <strong>&#8377;<asp:Literal ID="litGST" runat="server" Text="0.00" /></strong></div>
                <div class="fs-5"><span class="text-muted small">Grand Total:</span> <strong style="color:var(--mc-primary);">&#8377;<asp:Literal ID="litTotal" runat="server" Text="0.00" /></strong></div>
            </div>
            <asp:Button ID="btnSavePurchase" runat="server" Text="Save Purchase &amp; Update Stock" CssClass="btn btn-primary px-4" OnClick="btnSavePurchase_Click" />
        </div>
    </div>
</asp:Content>

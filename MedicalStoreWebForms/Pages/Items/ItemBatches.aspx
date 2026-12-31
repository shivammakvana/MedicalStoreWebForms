<%@ Page Title="Item Batches" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ItemBatches.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Items.ItemBatches" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div>
                <div class="fw-bold"><asp:Literal ID="litItemName" runat="server" /> — Batches</div>
                <div class="text-muted small fw-normal">Available batch stock, MRP, sale rates, and expiry dates</div>
            </div>
            <a href="ItemList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Items</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead>
                    <tr>
                        <th>Batch No</th>
                        <th>Strip Qty</th>
                        <th>Loose Qty</th>
                        <th>Purchase Rate</th>
                        <th>Sale Rate</th>
                        <th>Loose Rate</th>
                        <th>MRP</th>
                        <th>Expiry Date</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptBatches" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("BatchNo") %></td>
                                <td><span class='mc-badge <%# Convert.ToInt32(Eval("StripQty")) < 5 ? "mc-badge-warning" : "mc-badge-success" %>'><%# Eval("StripQty") %></span></td>
                                <td><%# Eval("LooseQty") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("PurchaseRate")).ToString("N2") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("SaleRate")).ToString("N2") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("LooseSaleRate")).ToString("N2") %></td>
                                <td>&#8377;<%# Convert.ToDecimal(Eval("MRP")).ToString("N2") %></td>
                                <td><%# Eval("ExpiryDate") == DBNull.Value ? "—" : Convert.ToDateTime(Eval("ExpiryDate")).ToString("MMM yyyy") %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="8" class="text-center text-muted py-4">No batches available. Record a purchase entry to add stock.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

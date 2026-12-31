<%@ Page Title="Medicines &amp; Items" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ItemList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Items.ItemList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex flex-wrap justify-content-between align-items-center gap-2">
            <div>
                <div class="fw-bold">Medicine Catalog</div>
                <div class="text-muted small fw-normal">Manage items, HSN codes, GST%, pack sizes, and batches</div>
            </div>
            <a href="ItemForm.aspx" class="btn btn-primary"><i class="bi bi-plus-lg me-1"></i> Add Medicine</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead>
                    <tr>
                        <th>Medicine Name</th>
                        <th>Category</th>
                        <th>Company</th>
                        <th>Pack Size</th>
                        <th>Sale Type</th>
                        <th>GST %</th>
                        <th class="text-end">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptItems" runat="server" OnItemCommand="rptItems_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td>
                                    <div class="fw-semibold"><%# Eval("ItemName") %></div>
                                    <div class="text-muted small"><%# Eval("GenericName") %></div>
                                </td>
                                <td><%# Eval("CategoryName") %></td>
                                <td><%# Eval("CompanyName") %></td>
                                <td><%# Eval("PackSize") %> / strip</td>
                                <td><span class="mc-badge mc-badge-info"><%# Eval("SaleType") %></span></td>
                                <td><%# Convert.ToDecimal(Eval("GSTPercent")).ToString("0.##") %>%</td>
                                <td class="text-end text-nowrap">
                                    <a href='<%# "ItemBatches.aspx?id=" + Eval("ItemId") %>' class="btn btn-sm btn-light-border"><i class="bi bi-layers"></i> Batches</a>
                                    <a href='<%# "ItemForm.aspx?id=" + Eval("ItemId") %>' class="btn btn-sm btn-outline-primary"><i class="bi bi-pencil"></i></a>
                                    <asp:LinkButton ID="lnkDelete" runat="server" CommandName="DeleteItem" CommandArgument='<%# Eval("ItemId") %>'
                                        CssClass="btn btn-sm btn-outline-danger" OnClientClick="return confirm('Are you sure you want to delete this medicine item?');">
                                        <i class="bi bi-trash"></i>
                                    </asp:LinkButton>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="7" class="text-center text-muted py-4">No medicine items found. Add your first item to get started.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

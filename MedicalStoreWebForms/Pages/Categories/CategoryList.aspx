<%@ Page Title="Categories" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CategoryList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Categories.CategoryList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="row g-3">
        <div class="col-12 col-lg-4">
            <div class="card">
                <div class="card-header"><div class="fw-bold">Add New Category</div></div>
                <div class="card-body">
                    <div class="mb-3">
                        <label class="form-label" for="txtCategoryName">Category Name</label>
                        <asp:TextBox ID="txtCategoryName" runat="server" CssClass="form-control" placeholder="e.g., Tablets, Syrups, Antibiotics" />
                    </div>
                    <asp:Button ID="btnAdd" runat="server" Text="Add Category" CssClass="btn btn-primary w-100" OnClick="btnAdd_Click" />
                </div>
            </div>
        </div>

        <div class="col-12 col-lg-8">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <div class="fw-bold">Medicine Categories</div>
                    <span class="mc-badge mc-badge-teal"><asp:Literal ID="litCount" runat="server" Text="0" /> total</span>
                </div>
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead><tr><th>#</th><th>Category Name</th><th>Created</th><th class="text-end">Action</th></tr></thead>
                        <tbody>
                            <asp:Repeater ID="rptCategories" runat="server" OnItemCommand="rptCategories_ItemCommand">
                                <ItemTemplate>
                                    <tr>
                                        <td class="text-muted"><%# Eval("CategoryID") %></td>
                                        <td class="fw-semibold"><%# Eval("CategoryName") %></td>
                                        <td class="text-muted"><%# Convert.ToDateTime(Eval("CreatedAt")).ToString("dd MMM yyyy") %></td>
                                        <td class="text-end">
                                            <asp:LinkButton ID="lnkDelete" runat="server" CommandName="DeleteCat" CommandArgument='<%# Eval("CategoryID") %>'
                                                CssClass="btn btn-sm btn-outline-danger" OnClientClick="return confirm('Are you sure you want to delete this category?');">
                                                <i class="bi bi-trash"></i> Delete
                                            </asp:LinkButton>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                            <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                                <tr><td colspan="4" class="text-center text-muted py-4">No categories found. Add your first category on the left.</td></tr>
                            </asp:PlaceHolder>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

<%@ Page Title="Suppliers" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SupplierList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Suppliers.SupplierList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div><div class="fw-bold">Suppliers Directory</div><div class="text-muted small fw-normal">Manage medicine distributors and GSTIN details</div></div>
            <a href="SupplierForm.aspx" class="btn btn-primary"><i class="bi bi-plus-lg me-1"></i> Add Supplier</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Supplier Name</th><th>Contact Person</th><th>Phone</th><th>Email</th><th>GSTIN</th><th class="text-end">Actions</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptSuppliers" runat="server" OnItemCommand="rptSuppliers_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("SupplierName") %></td>
                                <td><%# Eval("ContactPerson") %></td>
                                <td><%# Eval("Phone") %></td>
                                <td><%# Eval("Email") %></td>
                                <td><%# Eval("GSTIN") %></td>
                                <td class="text-end text-nowrap">
                                    <a href='<%# "SupplierForm.aspx?id=" + Eval("SupplierID") %>' class="btn btn-sm btn-outline-primary"><i class="bi bi-pencil"></i></a>
                                    <asp:LinkButton ID="lnkDelete" runat="server" CommandName="DeleteSupplier" CommandArgument='<%# Eval("SupplierID") %>'
                                        CssClass="btn btn-sm btn-outline-danger" OnClientClick="return confirm('Are you sure you want to delete this supplier?');"><i class="bi bi-trash"></i></asp:LinkButton>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="6" class="text-center text-muted py-4">No suppliers found. Add your first supplier to get started.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

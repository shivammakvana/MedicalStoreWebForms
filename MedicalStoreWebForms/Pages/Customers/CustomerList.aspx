<%@ Page Title="Customers" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CustomerList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Customers.CustomerList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div><div class="fw-bold">Customers Directory</div><div class="text-muted small fw-normal">Manage walk-in and regular pharmacy customers</div></div>
            <a href="CustomerForm.aspx" class="btn btn-primary"><i class="bi bi-plus-lg me-1"></i> Add Customer</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Name</th><th>Phone</th><th>Email</th><th>GSTIN</th><th>Address</th><th class="text-end">Actions</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptCustomers" runat="server" OnItemCommand="rptCustomers_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# (Eval("Title") + " " + Eval("FirstName") + " " + Eval("LastName")).Trim() %></td>
                                <td><%# Eval("Phone") %></td>
                                <td><%# Eval("Email") %></td>
                                <td><%# Eval("GSTIN") %></td>
                                <td><%# Eval("Address") %></td>
                                <td class="text-end text-nowrap">
                                    <a href='<%# "CustomerForm.aspx?id=" + Eval("CustomerID") %>' class="btn btn-sm btn-outline-primary"><i class="bi bi-pencil"></i></a>
                                    <asp:LinkButton ID="lnkDelete" runat="server" CommandName="DeleteCustomer" CommandArgument='<%# Eval("CustomerID") %>'
                                        CssClass="btn btn-sm btn-outline-danger" OnClientClick="return confirm('Are you sure you want to delete this customer?');"><i class="bi bi-trash"></i></asp:LinkButton>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="6" class="text-center text-muted py-4">No customers found.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

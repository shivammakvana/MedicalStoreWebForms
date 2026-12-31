<%@ Page Title="Customer Details" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CustomerForm.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Customers.CustomerForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card" style="max-width:780px;">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold"><asp:Literal ID="litFormTitle" runat="server" Text="Add New Customer" /></div>
            <a href="CustomerList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to List</a>
        </div>
        <div class="card-body">
            <asp:HiddenField ID="hfId" runat="server" Value="0" />
            <div class="row g-3">
                <div class="col-md-2"><label class="form-label">Title</label>
                    <asp:DropDownList ID="ddlTitle" runat="server" CssClass="form-select">
                        <asp:ListItem Text="" Value="" /><asp:ListItem Text="Mr." Value="Mr." /><asp:ListItem Text="Ms." Value="Ms." /><asp:ListItem Text="Dr." Value="Dr." />
                    </asp:DropDownList>
                </div>
                <div class="col-md-5"><label class="form-label">First Name *</label><asp:TextBox ID="txtFirstName" runat="server" CssClass="form-control" /></div>
                <div class="col-md-5"><label class="form-label">Last Name</label><asp:TextBox ID="txtLastName" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6"><label class="form-label">Phone</label><asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6"><label class="form-label">Email</label><asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" /></div>
                <div class="col-md-6"><label class="form-label">GSTIN</label><asp:TextBox ID="txtGSTIN" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6"><label class="form-label">Address</label><asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" /></div>
            </div>
            <div class="mt-4 d-flex gap-2">
                <asp:Button ID="btnSave" runat="server" Text="Save Customer" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
                <a href="CustomerList.aspx" class="btn btn-light-border">Cancel</a>
            </div>
        </div>
    </div>
</asp:Content>

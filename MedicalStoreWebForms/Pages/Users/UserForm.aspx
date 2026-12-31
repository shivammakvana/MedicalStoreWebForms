<%@ Page Title="User Details" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="UserForm.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Users.UserForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card" style="max-width:780px;">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold"><asp:Literal ID="litFormTitle" runat="server" Text="Create New User" /></div>
            <a href="UserList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Users</a>
        </div>
        <div class="card-body">
            <asp:HiddenField ID="hfId" runat="server" Value="0" />
            <div class="row g-3">
                <div class="col-md-6"><label class="form-label">Full Name *</label><asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6">
                    <label class="form-label">Username * <span class="text-muted fw-normal small"><asp:Literal ID="litUsernameHint" runat="server" /></span></label>
                    <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Unique username (cannot be changed later)" />
                </div>
                <div class="col-md-6">
                    <label class="form-label">Email Address (for OTP Verification) *</label>
                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" placeholder="user@example.com" />
                </div>
                <div class="col-md-6"><label class="form-label">Phone Number</label><asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6">
                    <label class="form-label">Password <span class="text-muted fw-normal small"><asp:Literal ID="litPwdHint" runat="server" Text="*" /></span></label>
                    <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Enter password" />
                </div>
                <div class="col-md-6">
                    <label class="form-label">Role</label>
                    <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-select">
                        <asp:ListItem Text="Staff" Value="Staff" />
                        <asp:ListItem Text="Pharmacist" Value="Pharmacist" />
                        <asp:ListItem Text="Admin" Value="Admin" />
                    </asp:DropDownList>
                </div>
                <div class="col-12"><label class="form-label">Address</label><asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" /></div>
            </div>
            <div class="mt-4 d-flex gap-2">
                <asp:Button ID="btnSave" runat="server" Text="Save &amp; Send Email OTP" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
                <a href="UserList.aspx" class="btn btn-light-border">Cancel</a>
            </div>
        </div>
    </div>
</asp:Content>

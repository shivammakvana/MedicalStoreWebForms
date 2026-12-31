<%@ Page Title="Change Password" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ChangePassword.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Users.ChangePassword" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex justify-content-center py-3">
        <div class="card" style="max-width:500px;width:100%;">
            <div class="card-header d-flex align-items-center gap-2">
                <i class="bi bi-key" style="color:var(--mc-primary);font-size:18px;"></i>
                <div class="fw-bold">Change Your Password</div>
            </div>
            <div class="card-body p-4">
                <p class="text-muted small mb-4">For your account security, enter your current password followed by a strong new password (minimum 6 characters).</p>

                <div class="mb-3">
                    <label class="form-label" for="txtCurrent">Current Password *</label>
                    <asp:TextBox ID="txtCurrent" runat="server" TextMode="Password" CssClass="form-control" placeholder="Enter current password" />
                </div>

                <div class="mb-3">
                    <label class="form-label" for="txtNew">New Password *</label>
                    <asp:TextBox ID="txtNew" runat="server" TextMode="Password" CssClass="form-control" placeholder="Enter new password" />
                </div>

                <div class="mb-4">
                    <label class="form-label" for="txtConfirm">Confirm New Password *</label>
                    <asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" CssClass="form-control" placeholder="Re-enter new password" />
                </div>

                <div class="d-flex gap-2">
                    <asp:Button ID="btnUpdate" runat="server" Text="Update Password" CssClass="btn btn-primary flex-fill py-2" OnClick="btnUpdate_Click" />
                    <a href='<%= ResolveUrl("~/Dashboard.aspx") %>' class="btn btn-light-border py-2">Cancel</a>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

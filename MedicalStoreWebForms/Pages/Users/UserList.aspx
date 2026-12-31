<%@ Page Title="Users &amp; Staff" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="UserList.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Users.UserList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex flex-wrap justify-content-between align-items-center gap-2">
            <div><div class="fw-bold">Users &amp; Staff</div><div class="text-muted small fw-normal">Manage accounts, roles, active status, and email OTP verification</div></div>
            <div class="d-flex gap-2">
                <a href="MenuPermissions.aspx" class="btn btn-light-border"><i class="bi bi-shield-lock me-1"></i> Menu Permissions</a>
                <a href="UserForm.aspx" class="btn btn-primary"><i class="bi bi-person-plus me-1"></i> Add User</a>
            </div>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Full Name</th><th>Username</th><th>Email</th><th>Role</th><th>Email Status</th><th>Account Status</th><th class="text-end">Actions</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptUsers" runat="server" OnItemCommand="rptUsers_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><%# Eval("FullName") %></td>
                                <td class="text-muted"><%# Eval("Username") %></td>
                                <td><%# Eval("Email") %></td>
                                <td><span class='mc-badge <%# Eval("Role").ToString() == "Admin" ? "mc-badge-teal" : "mc-badge-info" %>'><%# Eval("Role") %></span></td>
                                <td>
                                    <span class='mc-badge <%# Convert.ToBoolean(Eval("IsVerified")) ? "mc-badge-success" : "mc-badge-warning" %>'>
                                        <i class='bi <%# Convert.ToBoolean(Eval("IsVerified")) ? "bi-patch-check-fill" : "bi-clock" %>'></i>
                                        <%# Convert.ToBoolean(Eval("IsVerified")) ? "Verified" : "Pending" %>
                                    </span>
                                </td>
                                <td>
                                    <span class='mc-badge <%# Convert.ToBoolean(Eval("IsActive")) ? "mc-badge-success" : "mc-badge-danger" %>'>
                                        <%# Convert.ToBoolean(Eval("IsActive")) ? "Active" : "Inactive" %>
                                    </span>
                                </td>
                                <td class="text-end text-nowrap">
                                    <asp:LinkButton ID="lnkVerify" runat="server" Visible='<%# Convert.ToBoolean(Eval("IsActive")) && !Convert.ToBoolean(Eval("IsVerified")) %>'
                                        CommandName="SendOtp" CommandArgument='<%# Eval("UserID") + "|" + Eval("Email") + "|" + Eval("FullName") %>'
                                        CssClass="btn btn-sm btn-outline-primary">
                                        <i class="bi bi-envelope-check"></i> Verify Email
                                    </asp:LinkButton>
                                    <a href='<%# "UserForm.aspx?id=" + Eval("UserID") %>' class="btn btn-sm btn-light-border"><i class="bi bi-pencil"></i></a>
                                    <asp:LinkButton ID="lnkToggle" runat="server"
                                        CommandName='<%# Convert.ToBoolean(Eval("IsActive")) ? "DeactivateUser" : "ActivateUser" %>'
                                        CommandArgument='<%# Eval("UserID") %>'
                                        CssClass='<%# Convert.ToBoolean(Eval("IsActive")) ? "btn btn-sm btn-outline-danger" : "btn btn-sm btn-outline-success" %>'
                                        OnClientClick='<%# Convert.ToBoolean(Eval("IsActive")) ? "return confirm(\"Deactivate this user? Their records will remain safe, but they will no longer be able to log in.\");" : "return confirm(\"Re-activate this user account?\");" %>'>
                                        <i class='bi <%# Convert.ToBoolean(Eval("IsActive")) ? "bi-person-slash" : "bi-person-check" %>'></i>
                                        <%# Convert.ToBoolean(Eval("IsActive")) ? "Deactivate" : "Activate" %>
                                    </asp:LinkButton>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="7" class="text-center text-muted py-4">No users found.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

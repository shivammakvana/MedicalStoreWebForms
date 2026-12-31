<%@ Page Title="Menu Permissions" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MenuPermissions.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Users.MenuPermissions" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card mb-3">
        <div class="card-header d-flex flex-wrap justify-content-between align-items-center gap-2">
            <div>
                <div class="fw-bold">Staff Menu Permissions</div>
                <div class="text-muted small fw-normal">Select a staff member to control which sidebar menus and pages they can access.</div>
            </div>
            <a href="UserList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Users</a>
        </div>
        <div class="card-body">
            <div class="row g-3 align-items-end">
                <div class="col-md-5">
                    <label class="form-label" for="ddlStaff">Select Staff User</label>
                    <asp:DropDownList ID="ddlStaff" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlStaff_SelectedIndexChanged" />
                </div>
                <div class="col-md-7 d-flex flex-wrap gap-2">
                    <button type="button" class="btn btn-light-border" onclick="toggleAllPerms(true)"><i class="bi bi-check2-all me-1"></i> Select All</button>
                    <button type="button" class="btn btn-light-border" onclick="toggleAllPerms(false)"><i class="bi bi-x-lg me-1"></i> Clear All</button>
                    <asp:Button ID="btnSave" runat="server" Text="Save Permissions" CssClass="btn btn-primary px-4 ms-auto" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold">Available Menus</div>
            <span class="mc-badge mc-badge-info"><i class="bi bi-shield-check"></i> Dashboard &amp; Change Password are always enabled</span>
        </div>
        <div class="card-body">
            <div class="row g-3" id="permGrid">
                <asp:Repeater ID="rptMenus" runat="server">
                    <ItemTemplate>
                        <div class="col-12 col-md-6 col-xl-4">
                            <label class="d-flex align-items-center gap-3 p-3 border rounded-3 w-100 h-100"
                                   style="cursor:pointer;background:#F8FAFC;border-color:var(--mc-border)!important;">
                                <input type="checkbox" name="menuIds" value='<%# Eval("MenuID") %>'
                                       class="form-check-input m-0 perm-cb"
                                       style="width:18px;height:18px;flex-shrink:0;"
                                       <%# Convert.ToBoolean(Eval("IsChecked")) ? "checked" : "" %> />
                                <div class="d-flex align-items-center gap-2 flex-grow-1">
                                    <span class="mc-kpi-icon mc-icon-teal" style="width:36px;height:36px;font-size:16px;border-radius:9px;">
                                        <i class='bi <%# Eval("IconClass") %>'></i>
                                    </span>
                                    <div>
                                        <div class="fw-semibold" style="font-size:13.5px;"><%# Eval("MenuName") %></div>
                                        <div class="text-muted" style="font-size:11.5px;"><%# Eval("SectionName") %></div>
                                    </div>
                                </div>
                            </label>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
            <asp:PlaceHolder ID="phNoStaff" runat="server" Visible="false">
                <div class="text-center text-muted py-4">No staff users found. Create a staff user first from <strong>Users &amp; Staff</strong>.</div>
            </asp:PlaceHolder>
        </div>
    </div>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ScriptContent" runat="server">
    <script>
        function toggleAllPerms(state) {
            document.querySelectorAll('.perm-cb').forEach(cb => cb.checked = state);
        }
    </script>
</asp:Content>

<%@ Page Title="Medicine Details" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ItemForm.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Items.ItemForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card" style="max-width:860px;">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold"><asp:Literal ID="litFormTitle" runat="server" Text="Add New Medicine" /></div>
            <a href="ItemList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to List</a>
        </div>
        <div class="card-body">
            <asp:HiddenField ID="hfItemId" runat="server" Value="0" />
            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label">Medicine Name *</label>
                    <asp:TextBox ID="txtItemName" runat="server" CssClass="form-control" placeholder="e.g., Dolo 650" />
                </div>
                <div class="col-md-6">
                    <label class="form-label">Category</label>
                    <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select" />
                </div>
                <div class="col-md-6">
                    <label class="form-label">Generic Name</label>
                    <asp:TextBox ID="txtGenericName" runat="server" CssClass="form-control" placeholder="e.g., Paracetamol" />
                </div>
                <div class="col-md-6">
                    <label class="form-label">Company / Manufacturer</label>
                    <asp:TextBox ID="txtCompanyName" runat="server" CssClass="form-control" placeholder="e.g., Micro Labs" />
                </div>
                <div class="col-md-4">
                    <label class="form-label">Item Code</label>
                    <asp:TextBox ID="txtItemCode" runat="server" CssClass="form-control" placeholder="Optional code" />
                </div>
                <div class="col-md-4">
                    <label class="form-label">Unit</label>
                    <asp:TextBox ID="txtUnit" runat="server" CssClass="form-control" placeholder="Strip / Bottle / Box" />
                </div>
                <div class="col-md-4">
                    <label class="form-label">HSN Code</label>
                    <asp:TextBox ID="txtHSNCode" runat="server" CssClass="form-control" placeholder="e.g., 3004" />
                </div>
                <div class="col-md-4">
                    <label class="form-label">GST %</label>
                    <asp:TextBox ID="txtGST" runat="server" CssClass="form-control" Text="12" TextMode="Number" step="0.01" />
                </div>
                <div class="col-md-4">
                    <label class="form-label">Pack Size (Units / Strip)</label>
                    <asp:TextBox ID="txtPackSize" runat="server" CssClass="form-control" Text="10" TextMode="Number" />
                </div>
                <div class="col-md-4">
                    <label class="form-label">Sale Type</label>
                    <asp:DropDownList ID="ddlSaleType" runat="server" CssClass="form-select">
                        <asp:ListItem Text="Both (Strip & Loose)" Value="Both" />
                        <asp:ListItem Text="Strip Only" Value="Strip" />
                        <asp:ListItem Text="Loose Only" Value="Loose" />
                    </asp:DropDownList>
                </div>
            </div>
            <div class="mt-4 d-flex gap-2">
                <asp:Button ID="btnSave" runat="server" Text="Save Medicine" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
                <a href="ItemList.aspx" class="btn btn-light-border">Cancel</a>
            </div>
        </div>
    </div>
</asp:Content>

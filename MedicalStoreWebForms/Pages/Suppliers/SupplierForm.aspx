<%@ Page Title="Supplier Details" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SupplierForm.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Suppliers.SupplierForm" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card" style="max-width:780px;">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div class="fw-bold"><asp:Literal ID="litFormTitle" runat="server" Text="Add New Supplier" /></div>
            <a href="SupplierList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to List</a>
        </div>
        <div class="card-body">
            <asp:HiddenField ID="hfId" runat="server" Value="0" />
            <div class="row g-3">
                <div class="col-md-6"><label class="form-label">Supplier Name *</label><asp:TextBox ID="txtName" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6"><label class="form-label">Contact Person</label><asp:TextBox ID="txtContact" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6"><label class="form-label">Phone</label><asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6"><label class="form-label">Email</label><asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" /></div>
                <div class="col-md-6"><label class="form-label">GSTIN</label><asp:TextBox ID="txtGSTIN" runat="server" CssClass="form-control" /></div>
                <div class="col-md-6"><label class="form-label">Address</label><asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" /></div>
            </div>
            <div class="mt-4 d-flex gap-2">
                <asp:Button ID="btnSave" runat="server" Text="Save Supplier" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
                <a href="SupplierList.aspx" class="btn btn-light-border">Cancel</a>
            </div>
        </div>
    </div>
</asp:Content>

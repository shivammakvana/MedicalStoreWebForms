<%@ Page Title="Verify Email OTP" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="VerifyOtp.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Users.VerifyOtp" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="d-flex justify-content-center py-4">
        <div class="card" style="max-width:460px;width:100%;">
            <div class="card-body p-4 text-center">
                <div class="mx-auto mb-3 d-flex align-items-center justify-content-center"
                     style="width:56px;height:56px;border-radius:14px;background:var(--mc-primary-soft);color:var(--mc-primary);font-size:26px;">
                    <i class="bi bi-envelope-check"></i>
                </div>
                <h5 class="fw-bold mb-1">Verify Your Email Address</h5>
                <p class="text-muted small mb-4">
                    Enter the 6-digit verification code sent to<br />
                    <strong class="text-dark"><asp:Literal ID="litEmail" runat="server" /></strong>
                </p>

                <asp:HiddenField ID="hfUserId" runat="server" />
                <asp:HiddenField ID="hfEmail" runat="server" />

                <div class="mb-3">
                    <asp:TextBox ID="txtOtp" runat="server" CssClass="form-control text-center fw-bold" MaxLength="6"
                        placeholder="000000" style="font-size:24px;letter-spacing:0.35em;" />
                </div>

                <asp:Button ID="btnVerify" runat="server" Text="Verify Email" CssClass="btn btn-primary w-100 py-2 mb-2" OnClick="btnVerify_Click" />
                <asp:LinkButton ID="lnkResend" runat="server" CssClass="btn btn-light-border w-100" OnClick="lnkResend_Click">
                    <i class="bi bi-arrow-clockwise me-1"></i> Resend OTP Email
                </asp:LinkButton>

                <div class="mt-3">
                    <a href="UserList.aspx" class="small text-muted text-decoration-none"><i class="bi bi-arrow-left"></i> Back to Users</a>
                </div>
            </div>
        </div>
    </div>
</asp:Content>

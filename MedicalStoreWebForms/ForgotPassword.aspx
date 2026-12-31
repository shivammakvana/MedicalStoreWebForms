<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="ForgotPassword.aspx.cs" Inherits="MedicalStoreWebForms.ForgotPasswordPage" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Forgot Password — MediCare Pro</title>
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="anonymous" />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />
    <link href="~/Content/theme.css" runat="server" rel="stylesheet" />
    <style>
        body { min-height: 100vh; background: var(--mc-bg); display: flex; align-items: center; justify-content: center; padding: 24px; }
        .fp-card { width: 100%; max-width: 440px; background: #FFFFFF; border: 1px solid var(--mc-border); border-radius: 16px; box-shadow: var(--mc-shadow-lg); padding: 36px 32px; }
        .fp-brand { display: flex; align-items: center; justify-content: center; gap: 10px; margin-bottom: 24px; }
        .fp-brand img { width: 38px; height: 38px; }
    </style>
</head>
<body>
    <form id="formFp" runat="server" class="fp-card">
        <div class="fp-brand">
            <img src='<%= ResolveUrl("~/Images/logo.svg") %>' alt="MediCare Pro" />
            <div class="fw-bold fs-5" style="color:var(--mc-text);">MediCare Pro</div>
        </div>

        <asp:Panel ID="pnlAlert" runat="server" Visible="false" CssClass="alert d-flex align-items-center gap-2 py-2 px-3 small" style="border-radius:8px;">
            <asp:Literal ID="litAlert" runat="server" />
        </asp:Panel>

        <!-- Step 1: Enter Registered Email -->
        <asp:Panel ID="pnlStepEmail" runat="server">
            <h4 class="fw-bold text-center mb-1">Forgot Password?</h4>
            <p class="text-muted text-center small mb-4">Enter your registered email address to receive a 6-digit verification OTP.</p>
            <div class="mb-3">
                <label class="form-label" for="txtEmail">Registered Email Address</label>
                <div class="input-group">
                    <span class="input-group-text bg-light"><i class="bi bi-envelope"></i></span>
                    <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="form-control" placeholder="name@example.com" />
                </div>
            </div>
            <asp:Button ID="btnSendOtp" runat="server" Text="Send Verification OTP" CssClass="btn btn-primary w-100 py-2" OnClick="btnSendOtp_Click" />
        </asp:Panel>

        <!-- Step 2: Verify OTP -->
        <asp:Panel ID="pnlStepOtp" runat="server" Visible="false">
            <h4 class="fw-bold text-center mb-1">Enter OTP Code</h4>
            <p class="text-muted text-center small mb-4">We sent a 6-digit code to <strong class="text-dark"><asp:Literal ID="litMaskedEmail" runat="server" /></strong>.</p>
            <div class="mb-3">
                <asp:TextBox ID="txtOtp" runat="server" MaxLength="6" CssClass="form-control text-center fw-bold"
                    placeholder="000000" style="font-size:24px;letter-spacing:0.35em;" />
            </div>
            <asp:Button ID="btnVerifyOtp" runat="server" Text="Verify OTP" CssClass="btn btn-primary w-100 py-2 mb-2" OnClick="btnVerifyOtp_Click" />
            <asp:LinkButton ID="lnkResend" runat="server" CssClass="btn btn-light-border w-100" OnClick="lnkResend_Click">
                <i class="bi bi-arrow-clockwise me-1"></i> Resend OTP
            </asp:LinkButton>
        </asp:Panel>

        <!-- Step 3: Set New Password -->
        <asp:Panel ID="pnlStepReset" runat="server" Visible="false">
            <h4 class="fw-bold text-center mb-1">Set New Password</h4>
            <p class="text-muted text-center small mb-4">OTP verified! Choose a new password for your account.</p>
            <div class="mb-3">
                <label class="form-label" for="txtNewPwd">New Password *</label>
                <asp:TextBox ID="txtNewPwd" runat="server" TextMode="Password" CssClass="form-control" placeholder="Minimum 6 characters" />
            </div>
            <div class="mb-4">
                <label class="form-label" for="txtConfirmPwd">Confirm New Password *</label>
                <asp:TextBox ID="txtConfirmPwd" runat="server" TextMode="Password" CssClass="form-control" placeholder="Re-enter new password" />
            </div>
            <asp:Button ID="btnResetPwd" runat="server" Text="Reset Password" CssClass="btn btn-primary w-100 py-2" OnClick="btnResetPwd_Click" />
        </asp:Panel>

        <div class="text-center mt-4">
            <a href='<%= ResolveUrl("~/Default.aspx") %>' class="small text-decoration-none" style="color:var(--mc-primary);font-weight:600;">
                <i class="bi bi-arrow-left"></i> Back to Sign In
            </a>
        </div>
    </form>
</body>
</html>

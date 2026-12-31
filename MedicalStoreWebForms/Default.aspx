<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="MedicalStoreWebForms.DefaultPage" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Sign In — MediCare Pro</title>
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="anonymous" />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />
    <link href="~/Content/theme.css" runat="server" rel="stylesheet" />
    <style>
        body { min-height: 100vh; background: var(--mc-bg); display: flex; }
        .login-wrapper { display: flex; width: 100%; min-height: 100vh; }
        .login-visual {
            flex: 1.05; position: relative;
            background: #0B2533 url('<%= ResolveUrl("~/Images/login-banner.jpg") %>') center/cover no-repeat;
            display: flex; flex-direction: column; justify-content: flex-end;
            padding: 48px; color: #FFFFFF; overflow: hidden;
        }
        .login-visual::before {
            content: ""; position: absolute; inset: 0;
            background: linear-gradient(180deg, rgba(11,37,51,0.25) 0%, rgba(11,37,51,0.88) 100%);
        }
        .login-visual-content { position: relative; z-index: 1; max-width: 440px; }
        .login-visual-content h2 { font-size: 30px; font-weight: 700; line-height: 1.25; margin-bottom: 12px; letter-spacing: -0.02em; }
        .login-visual-content p { color: #CBD5E1; font-size: 14.5px; margin-bottom: 24px; }
        .login-feature-pills { display: flex; flex-wrap: wrap; gap: 8px; }
        .login-pill {
            display: inline-flex; align-items: center; gap: 6px; padding: 6px 12px;
            border-radius: 999px; background: rgba(255,255,255,0.12);
            border: 1px solid rgba(255,255,255,0.18); backdrop-filter: blur(8px);
            font-size: 12px; font-weight: 500; color: #F8FAFC;
        }
        .login-panel {
            flex: 0.95; display: flex; align-items: center; justify-content: center;
            padding: 40px 28px; background: #FFFFFF;
        }
        .login-form-box { width: 100%; max-width: 400px; }
        .login-brand { display: flex; align-items: center; gap: 12px; margin-bottom: 32px; }
        .login-brand img { width: 42px; height: 42px; }
        .login-brand-name { font-size: 20px; font-weight: 700; color: var(--mc-text); line-height: 1.1; }
        .login-brand-tag { font-size: 12px; color: var(--mc-text-muted); }
        .input-group-text { background: #F8FAFC; border-color: var(--mc-border); color: var(--mc-text-muted); }
        .btn-login-submit { width: 100%; padding: 11px 18px; font-size: 14.5px; font-weight: 600; border-radius: 8px; }
        @media (max-width: 991.98px) {
            .login-visual { display: none; }
            .login-panel { background: var(--mc-bg); }
            .login-form-box {
                background: #FFFFFF; padding: 32px 24px; border-radius: 16px;
                border: 1px solid var(--mc-border); box-shadow: var(--mc-shadow-lg);
            }
        }
    </style>
</head>
<body>
    <form id="formLogin" runat="server" class="login-wrapper">
        <div class="login-visual">
            <div class="login-visual-content">
                <div class="mb-3">
                    <span class="mc-badge" style="background:rgba(20,184,166,0.22);color:#5EEAD4;border:1px solid rgba(94,234,212,0.35);">
                        <i class="bi bi-shield-check"></i> Trusted Pharmacy Management
                    </span>
                </div>
                <h2>Manage inventory, billing &amp; expiry alerts with precision.</h2>
                <p>Built for modern medical stores to streamline strip &amp; loose sales, batch-wise stock ledgers, GST billing, and daily reporting.</p>
                <div class="login-feature-pills">
                    <span class="login-pill"><i class="bi bi-receipt"></i> Fast GST Billing</span>
                    <span class="login-pill"><i class="bi bi-capsule"></i> Strip &amp; Loose Stock</span>
                    <span class="login-pill"><i class="bi bi-envelope-check"></i> Email OTP Security</span>
                </div>
            </div>
        </div>

        <div class="login-panel">
            <div class="login-form-box">
                <div class="login-brand">
                    <img src='<%= ResolveUrl("~/Images/logo.svg") %>' alt="MediCare Pro Logo" />
                    <div>
                        <div class="login-brand-name">MediCare Pro</div>
                        <div class="login-brand-tag">Pharmacy Management System</div>
                    </div>
                </div>

                <h3 class="fw-bold mb-1" style="font-size:22px;letter-spacing:-0.01em;">Welcome back</h3>
                <p class="text-muted mb-4" style="font-size:13.5px;">Sign in to your pharmacy account to continue.</p>

                <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger d-flex align-items-center gap-2 py-2 px-3 small" style="border-radius:8px;">
                    <i class="bi bi-x-circle-fill flex-shrink-0"></i>
                    <asp:Literal ID="litError" runat="server" />
                </asp:Panel>

                <div class="mb-3">
                    <label class="form-label" for="txtUsername">Username</label>
                    <div class="input-group">
                        <span class="input-group-text"><i class="bi bi-person"></i></span>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Enter your username" />
                    </div>
                </div>

                <div class="mb-2">
                    <label class="form-label" for="txtPassword">Password</label>
                    <div class="input-group">
                        <span class="input-group-text"><i class="bi bi-lock"></i></span>
                        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control" placeholder="Enter your password" />
                        <button type="button" class="btn btn-outline-secondary" id="togglePwd" style="border-color:var(--mc-border);" aria-label="Show password">
                            <i class="bi bi-eye" id="togglePwdIcon"></i>
                        </button>
                    </div>
                </div>

                <div class="text-end mb-4">
                    <a href='<%= ResolveUrl("~/ForgotPassword.aspx") %>' class="small text-decoration-none" style="color:var(--mc-primary);font-weight:600;">
                        Forgot password?
                    </a>
                </div>

                <asp:Button ID="btnLogin" runat="server" Text="Sign In" CssClass="btn btn-primary btn-login-submit" OnClick="btnLogin_Click" />

                <div class="text-center mt-4 text-muted" style="font-size:12px;">
                    &copy; <%= DateTime.Now.Year %> MediCare Pro. All rights reserved.
                </div>
            </div>
        </div>
    </form>

    <script>
        document.getElementById('togglePwd')?.addEventListener('click', function () {
            const pwd = document.getElementById('txtPassword');
            const icon = document.getElementById('togglePwdIcon');
            if (pwd.type === 'password') {
                pwd.type = 'text';
                icon.className = 'bi bi-eye-slash';
            } else {
                pwd.type = 'password';
                icon.className = 'bi bi-eye';
            }
        });
    </script>
</body>
</html>

<%@ Page Title="Due / Credit Bills" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DueReport.aspx.cs" Inherits="MedicalStoreWebForms.Pages.Sales.DueReport" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="card">
        <div class="card-header d-flex justify-content-between align-items-center">
            <div><div class="fw-bold">Pending Credit Bills</div><div class="text-muted small fw-normal">Total Due: <strong class="text-danger">&#8377;<asp:Literal ID="litTotalDue" runat="server" Text="0.00" /></strong></div></div>
            <a href="SaleList.aspx" class="btn btn-sm btn-light-border"><i class="bi bi-arrow-left me-1"></i> Back to Sales</a>
        </div>
        <div class="table-responsive">
            <table class="table table-hover mb-0">
                <thead><tr><th>Bill No</th><th>Customer</th><th>Date</th><th>Remarks</th><th class="text-end">Amount</th><th class="text-end">Action</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptDue" runat="server" OnItemCommand="rptDue_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td class="fw-semibold"><a href='<%# "SaleDetail.aspx?id=" + Eval("SaleID") %>' style="color:var(--mc-primary);"><%# Eval("BillNo") %></a></td>
                                <td><%# Eval("CustomerName") %></td>
                                <td class="text-muted"><%# Convert.ToDateTime(Eval("SaleDate")).ToString("dd MMM yyyy") %></td>
                                <td class="text-muted"><%# Eval("Remarks") %></td>
                                <td class="text-end fw-semibold">&#8377;<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></td>
                                <td class="text-end">
                                    <asp:LinkButton runat="server" CommandName="MarkPaid" CommandArgument='<%# Eval("SaleID") + "|" + Eval("TotalAmount") %>'
                                        CssClass="btn btn-sm btn-success" OnClientClick="return confirm('Mark this credit bill as Paid (Cash)?');">
                                        <i class="bi bi-check-circle"></i> Mark Paid
                                    </asp:LinkButton>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:PlaceHolder ID="phEmpty" runat="server" Visible="false">
                        <tr><td colspan="6" class="text-center text-success py-4"><i class="bi bi-check-circle-fill me-1"></i> All clear — no pending due bills.</td></tr>
                    </asp:PlaceHolder>
                </tbody>
            </table>
        </div>
    </div>
</asp:Content>

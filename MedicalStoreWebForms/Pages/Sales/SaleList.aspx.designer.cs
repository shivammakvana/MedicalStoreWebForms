namespace MedicalStoreWebForms.Pages.Sales
{
    public partial class SaleList
    {
        protected global::System.Web.UI.WebControls.TextBox txtFromDate;
        protected global::System.Web.UI.WebControls.TextBox txtToDate;
        protected global::System.Web.UI.WebControls.DropDownList ddlStatus;
        protected global::System.Web.UI.WebControls.TextBox txtSearch;
        protected global::System.Web.UI.WebControls.Button btnSearch;
        protected global::System.Web.UI.WebControls.Button btnReset;
        protected global::System.Web.UI.WebControls.LinkButton lnkToday;
        protected global::System.Web.UI.WebControls.LinkButton lnkYesterday;
        protected global::System.Web.UI.WebControls.LinkButton lnkLast7;
        protected global::System.Web.UI.WebControls.LinkButton lnkThisMonth;
        protected global::System.Web.UI.WebControls.LinkButton lnkAllDates;
        protected global::System.Web.UI.WebControls.Literal litBillCount;
        protected global::System.Web.UI.WebControls.Literal litTotalBilled;
        protected global::System.Web.UI.WebControls.Literal litTotalPaid;
        protected global::System.Web.UI.WebControls.Literal litTotalDue;
        protected global::System.Web.UI.WebControls.Literal litTableTitle;
        protected global::System.Web.UI.WebControls.Repeater rptSales;
        protected global::System.Web.UI.WebControls.PlaceHolder phEmpty;
    }
}

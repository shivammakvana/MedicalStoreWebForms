using System;
using System.Data;
using System.Linq;
using System.Web.Security;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserID"] == null)
            {
                FormsAuthentication.SignOut();
                Response.Redirect("~/Login.aspx", true);
                return;
            }

            int userId = DbHelper.CurrentUserId();
            string role = Session["Role"] as string ?? "Staff";
            string fullName = Session["FullName"] as string ?? (Page.User?.Identity?.Name ?? "User");
            string currentPath = Request.AppRelativeCurrentExecutionFilePath ?? "";

            // Server-side URL authorization guard
            if (!PermissionHelper.CanAccessUrl(userId, role, currentPath))
            {
                ToastHelper.Set("You do not have permission to access that page.", "warning");
                Response.Redirect("~/Dashboard.aspx", true);
                return;
            }

            var initials = string.Concat(fullName
                .Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)
                .Take(2)
                .Select(w => char.ToUpper(w[0])));
            if (string.IsNullOrEmpty(initials)) initials = "US";

            litFullName.Text = Server.HtmlEncode(fullName);
            litRole.Text = Server.HtmlEncode(role);
            litInitials.Text = Server.HtmlEncode(initials);

            BindDynamicSidebar(userId, role);
            ToastHelper.ShowIfPending(this.Page);
        }

        private void BindDynamicSidebar(int userId, string role)
        {
            var dt = PermissionHelper.GetUserMenus(userId, role);
            dt.Columns.Add("ShowSection", typeof(bool));
            string lastSection = "";
            foreach (DataRow row in dt.Rows)
            {
                string sec = row["SectionName"]?.ToString() ?? "";
                bool show = !string.Equals(sec, lastSection, StringComparison.OrdinalIgnoreCase);
                row["ShowSection"] = show;
                lastSection = sec;
            }
            rptSidebarMenus.DataSource = dt;
            rptSidebarMenus.DataBind();
        }

        protected string GetNavClass(string folderKey)
        {
            string path = (Request.AppRelativeCurrentExecutionFilePath ?? "").ToLowerInvariant();
            string seg = (folderKey ?? "").ToLowerInvariant();
            bool active = !string.IsNullOrEmpty(seg) && path.Contains(seg);
            return active ? "mc-nav-link active" : "mc-nav-link";
        }
    }
}

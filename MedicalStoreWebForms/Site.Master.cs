using System;
using System.Linq;
using System.Web.UI;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms
{
    public partial class SiteMaster : MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string fullName = Session["FullName"] as string;
            if (string.IsNullOrWhiteSpace(fullName))
                fullName = Page.User?.Identity?.Name ?? "Admin";

            string role = Session["Role"] as string ?? "Staff";
            var initials = string.Concat(fullName
                .Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries)
                .Take(2)
                .Select(w => char.ToUpper(w[0])));
            if (string.IsNullOrEmpty(initials)) initials = "AD";

            litFullName.Text = Server.HtmlEncode(fullName);
            litRole.Text = Server.HtmlEncode(role);
            litInitials.Text = Server.HtmlEncode(initials);

            ToastHelper.ShowIfPending(this.Page);
        }

        protected string GetNavClass(string segment)
        {
            string path = (Request.AppRelativeCurrentExecutionFilePath ?? "").ToLowerInvariant();
            string seg = (segment ?? "").ToLowerInvariant();
            bool active = path.Contains(seg);
            return active ? "mc-nav-link active" : "mc-nav-link";
        }
    }
}

using System.Web;
using System.Web.UI;

namespace MedicalStoreWebForms.Helpers
{
    public static class ToastHelper
    {
        public static void Set(string message, string type = "success")
        {
            if (HttpContext.Current?.Session == null) return;
            HttpContext.Current.Session["ToastMessage"] = message;
            HttpContext.Current.Session["ToastType"] = type;
        }

        public static void ShowNow(Page page, string message, string type = "success")
        {
            if (page == null || string.IsNullOrEmpty(message)) return;
            var safe = HttpUtility.JavaScriptStringEncode(message);
            var script = $"document.addEventListener('DOMContentLoaded', function() {{ showToast('{safe}', '{type}'); }});";
            ScriptManager.RegisterStartupScript(page, page.GetType(), "mcToastNow", script, true);
        }

        public static void ShowIfPending(Page page)
        {
            var ctx = HttpContext.Current;
            if (ctx?.Session == null || page == null) return;

            var msg = ctx.Session["ToastMessage"] as string;
            var type = ctx.Session["ToastType"] as string ?? "success";

            if (!string.IsNullOrEmpty(msg))
            {
                ctx.Session.Remove("ToastMessage");
                ctx.Session.Remove("ToastType");
                ShowNow(page, msg, type);
            }
        }
    }
}

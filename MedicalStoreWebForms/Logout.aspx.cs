using System;
using System.Web.UI;

namespace MedicalStoreWebForms
{
    public partial class LogoutPage : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Default.aspx", true);
        }
    }
}

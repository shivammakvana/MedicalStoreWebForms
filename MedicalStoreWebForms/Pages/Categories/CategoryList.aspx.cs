using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Categories
{
    public partial class CategoryList : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) BindData();
        }

        private void BindData()
        {
            var dt = DbHelper.GetDataTable("SELECT CategoryID, CategoryName, CreatedAt FROM Categories WHERE IsActive = 1 ORDER BY CategoryName");
            rptCategories.DataSource = dt;
            rptCategories.DataBind();
            litCount.Text = dt.Rows.Count.ToString();
            phEmpty.Visible = dt.Rows.Count == 0;
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            string name = (txtCategoryName.Text ?? "").Trim();
            if (string.IsNullOrEmpty(name))
            {
                ToastHelper.ShowNow(this, "Please enter a category name.", "warning");
                return;
            }

            DbHelper.ExecuteNonQuery(
                "INSERT INTO Categories (CategoryName, IsActive, CreatedAt) VALUES (@Name, 1, @Now)",
                new SqlParameter("@Name", name),
                new SqlParameter("@Now", DateTime.Now));

            txtCategoryName.Text = "";
            ToastHelper.ShowNow(this, "Category added successfully.", "success");
            BindData();
        }

        protected void rptCategories_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteCat" && int.TryParse(e.CommandArgument.ToString(), out int id))
            {
                DbHelper.ExecuteNonQuery("UPDATE Categories SET IsActive = 0 WHERE CategoryID = @ID",
                    new SqlParameter("@ID", id));
                ToastHelper.ShowNow(this, "Category deleted successfully.", "success");
                BindData();
            }
        }
    }
}

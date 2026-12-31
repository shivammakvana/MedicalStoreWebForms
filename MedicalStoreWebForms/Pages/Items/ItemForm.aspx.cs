using System;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Items
{
    public partial class ItemForm : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var dtCat = DbHelper.GetDataTable("SELECT CategoryID, CategoryName FROM Categories WHERE IsActive = 1 ORDER BY CategoryName");
                ddlCategory.DataSource = dtCat;
                ddlCategory.DataTextField = "CategoryName";
                ddlCategory.DataValueField = "CategoryID";
                ddlCategory.DataBind();
                ddlCategory.Items.Insert(0, new ListItem("-- Select Category --", ""));

                if (int.TryParse(Request.QueryString["id"], out int id) && id > 0)
                {
                    LoadItem(id);
                }
            }
        }

        private void LoadItem(int id)
        {
            var r = DbHelper.GetSingleRow("SELECT * FROM Items WHERE ItemId = @ID", new SqlParameter("@ID", id));
            if (r == null) return;
            hfItemId.Value = id.ToString();
            litFormTitle.Text = "Edit Medicine";
            txtItemName.Text = r["ItemName"].ToString();
            txtGenericName.Text = r["GenericName"]?.ToString() ?? "";
            txtCompanyName.Text = r["CompanyName"]?.ToString() ?? "";
            txtItemCode.Text = r["ItemCode"]?.ToString() ?? "";
            txtUnit.Text = r["Unit"]?.ToString() ?? "";
            txtHSNCode.Text = r["HSNCode"]?.ToString() ?? "";
            txtGST.Text = r["GSTPercent"]?.ToString() ?? "0";
            txtPackSize.Text = r["PackSize"]?.ToString() ?? "1";
            if (r["CategoryID"] != DBNull.Value) ddlCategory.SelectedValue = r["CategoryID"].ToString();
            if (r["SaleType"] != DBNull.Value) ddlSaleType.SelectedValue = r["SaleType"].ToString();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string name = (txtItemName.Text ?? "").Trim();
            if (string.IsNullOrEmpty(name))
            {
                ToastHelper.ShowNow(this, "Please enter the medicine name.", "warning");
                return;
            }

            int id = int.TryParse(hfItemId.Value, out int parsedId) ? parsedId : 0;
            object catId = int.TryParse(ddlCategory.SelectedValue, out int cId) ? (object)cId : DBNull.Value;
            decimal gst = decimal.TryParse(txtGST.Text, out decimal g) ? g : 0;
            int packSize = int.TryParse(txtPackSize.Text, out int ps) && ps > 0 ? ps : 1;

            if (id == 0)
            {
                DbHelper.ExecuteNonQuery(
                    @"INSERT INTO Items (CategoryID, ItemName, ItemCode, GenericName, CompanyName, Unit, HSNCode, GSTPercent, PackSize, SaleType, IsActive, CreatedAt)
                      VALUES (@Cat, @Name, @Code, @Gen, @Comp, @Unit, @HSN, @GST, @Pack, @SaleType, 1, @Now)",
                    new SqlParameter("@Cat", catId),
                    new SqlParameter("@Name", name),
                    new SqlParameter("@Code", DbHelper.DbNullIfEmpty(txtItemCode.Text)),
                    new SqlParameter("@Gen", DbHelper.DbNullIfEmpty(txtGenericName.Text)),
                    new SqlParameter("@Comp", DbHelper.DbNullIfEmpty(txtCompanyName.Text)),
                    new SqlParameter("@Unit", DbHelper.DbNullIfEmpty(txtUnit.Text)),
                    new SqlParameter("@HSN", DbHelper.DbNullIfEmpty(txtHSNCode.Text)),
                    new SqlParameter("@GST", gst),
                    new SqlParameter("@Pack", packSize),
                    new SqlParameter("@SaleType", ddlSaleType.SelectedValue),
                    new SqlParameter("@Now", DateTime.Now));
                ToastHelper.Set("Medicine item added successfully.", "success");
            }
            else
            {
                DbHelper.ExecuteNonQuery(
                    @"UPDATE Items SET CategoryID=@Cat, ItemName=@Name, ItemCode=@Code, GenericName=@Gen, CompanyName=@Comp,
                      Unit=@Unit, HSNCode=@HSN, GSTPercent=@GST, PackSize=@Pack, SaleType=@SaleType WHERE ItemId=@ID",
                    new SqlParameter("@ID", id),
                    new SqlParameter("@Cat", catId),
                    new SqlParameter("@Name", name),
                    new SqlParameter("@Code", DbHelper.DbNullIfEmpty(txtItemCode.Text)),
                    new SqlParameter("@Gen", DbHelper.DbNullIfEmpty(txtGenericName.Text)),
                    new SqlParameter("@Comp", DbHelper.DbNullIfEmpty(txtCompanyName.Text)),
                    new SqlParameter("@Unit", DbHelper.DbNullIfEmpty(txtUnit.Text)),
                    new SqlParameter("@HSN", DbHelper.DbNullIfEmpty(txtHSNCode.Text)),
                    new SqlParameter("@GST", gst),
                    new SqlParameter("@Pack", packSize),
                    new SqlParameter("@SaleType", ddlSaleType.SelectedValue));
                ToastHelper.Set("Medicine item updated successfully.", "success");
            }

            Response.Redirect("ItemList.aspx", true);
        }
    }
}

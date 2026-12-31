using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Pages.Users
{
    public partial class MenuPermissions : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadStaffDropdown();
                BindMenus();
            }
        }

        private void LoadStaffDropdown()
        {
            var dt = DbHelper.GetDataTable(
                @"SELECT UserID, FullName + ' (' + ISNULL(Username, '') + ')' + CASE WHEN IsActive = 0 THEN ' [Inactive]' ELSE '' END AS DisplayName
                  FROM Users
                  WHERE Role <> 'Admin'
                  ORDER BY IsActive DESC, FullName ASC");

            ddlStaff.DataSource = dt;
            ddlStaff.DataTextField = "DisplayName";
            ddlStaff.DataValueField = "UserID";
            ddlStaff.DataBind();

            if (dt.Rows.Count == 0)
            {
                phNoStaff.Visible = true;
                btnSave.Enabled = false;
            }
        }

        protected void ddlStaff_SelectedIndexChanged(object sender, EventArgs e) => BindMenus();

        private void BindMenus()
        {
            if (!int.TryParse(ddlStaff.SelectedValue, out int userId) || userId <= 0)
            {
                rptMenus.DataSource = null;
                rptMenus.DataBind();
                return;
            }

            var dt = DbHelper.GetDataTable(
                @"SELECT m.MenuID, m.MenuKey, m.MenuName, m.SectionName, m.IconClass,
                         CAST(CASE WHEN p.PermissionID IS NOT NULL THEN 1 ELSE 0 END AS BIT) AS IsChecked
                  FROM Menus m
                  LEFT JOIN UserMenuPermissions p ON p.MenuID = m.MenuID AND p.UserID = @UserID AND p.CanAccess = 1
                  WHERE m.IsActive = 1 AND m.IsAdminOnly = 0
                    AND m.MenuKey NOT IN ('Dashboard', 'ChangePassword')
                  ORDER BY m.SortOrder ASC",
                new SqlParameter("@UserID", userId));

            rptMenus.DataSource = dt;
            rptMenus.DataBind();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(ddlStaff.SelectedValue, out int userId) || userId <= 0)
            {
                ToastHelper.ShowNow(this, "Please select a staff user.", "warning");
                return;
            }

            var selectedIds = new List<int>();
            string[] posted = Request.Form.GetValues("menuIds");
            if (posted != null)
            {
                foreach (var val in posted)
                {
                    if (int.TryParse(val, out int mid))
                        selectedIds.Add(mid);
                }
            }

            // Always ensure Dashboard is included
            object dashObj = DbHelper.ExecuteScalar("SELECT MenuID FROM Menus WHERE MenuKey = 'Dashboard'");
            if (dashObj != null && int.TryParse(dashObj.ToString(), out int dashId) && !selectedIds.Contains(dashId))
                selectedIds.Add(dashId);

            int adminId = DbHelper.CurrentUserId();

            using (var con = new SqlConnection(DbHelper.ConnStr))
            {
                con.Open();
                using (var tx = con.BeginTransaction())
                {
                    try
                    {
                        DbHelper.ExecuteNonQuery(con, tx,
                            "DELETE FROM UserMenuPermissions WHERE UserID = @UserID",
                            new SqlParameter("@UserID", userId));

                        foreach (int menuId in selectedIds)
                        {
                            DbHelper.ExecuteNonQuery(con, tx,
                                @"INSERT INTO UserMenuPermissions (UserID, MenuID, CanAccess, AssignedBy, AssignedAt)
                                  VALUES (@UserID, @MenuID, 1, @AdminID, @Now)",
                                new SqlParameter("@UserID", userId),
                                new SqlParameter("@MenuID", menuId),
                                new SqlParameter("@AdminID", adminId),
                                new SqlParameter("@Now", DateTime.Now));
                        }

                        tx.Commit();
                        ToastHelper.ShowNow(this, "Menu permissions updated successfully.", "success");
                    }
                    catch (Exception ex)
                    {
                        tx.Rollback();
                        ToastHelper.ShowNow(this, "Failed to save permissions: " + ex.Message, "error");
                    }
                }
            }

            BindMenus();
        }
    }
}

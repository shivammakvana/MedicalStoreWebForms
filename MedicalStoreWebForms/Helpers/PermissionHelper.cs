using System;
using System.Data;
using System.Data.SqlClient;

namespace MedicalStoreWebForms.Helpers
{
    public static class PermissionHelper
    {
        public static DataTable GetUserMenus(int userId, string role)
        {
            if (string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase))
            {
                return DbHelper.GetDataTable(
                    @"SELECT MenuID, MenuKey, MenuName, SectionName, MenuUrl, FolderKey, IconClass, SortOrder, IsAdminOnly
                      FROM Menus
                      WHERE IsActive = 1
                      ORDER BY SortOrder ASC");
            }

            return DbHelper.GetDataTable(
                @"SELECT m.MenuID, m.MenuKey, m.MenuName, m.SectionName, m.MenuUrl, m.FolderKey, m.IconClass, m.SortOrder, m.IsAdminOnly
                  FROM Menus m
                  LEFT JOIN UserMenuPermissions p ON p.MenuID = m.MenuID AND p.UserID = @UserID AND p.CanAccess = 1
                  WHERE m.IsActive = 1
                    AND m.IsAdminOnly = 0
                    AND (p.PermissionID IS NOT NULL OR m.MenuKey IN ('Dashboard', 'ChangePassword'))
                  ORDER BY m.SortOrder ASC",
                new SqlParameter("@UserID", userId));
        }

        public static bool CanAccessUrl(int userId, string role, string appRelativePath)
        {
            if (string.Equals(role, "Admin", StringComparison.OrdinalIgnoreCase))
                return true;

            string path = (appRelativePath ?? "").ToLowerInvariant();

            // Always allow Dashboard and Change Password for any active logged-in user
            if (path.Contains("dashboard.aspx") || path.Contains("changepassword.aspx") || path.Contains("logout.aspx"))
                return true;

            // Block admin-only pages immediately
            if (path.Contains("menupermissions.aspx") || path.Contains("/pages/users/userlist.aspx")
                || path.Contains("/pages/users/userform.aspx") || path.Contains("/pages/users/verifyotp.aspx"))
                return false;

            var allowed = GetUserMenus(userId, role);
            foreach (DataRow r in allowed.Rows)
            {
                string folderKey = (r["FolderKey"]?.ToString() ?? "").ToLowerInvariant();
                if (!string.IsNullOrEmpty(folderKey) && path.Contains(folderKey))
                    return true;
            }

            // StockHistory belongs to StockLedger permission
            if (path.Contains("stockhistory.aspx"))
            {
                foreach (DataRow r in allowed.Rows)
                {
                    if ((r["MenuKey"]?.ToString() ?? "") == "StockLedger")
                        return true;
                }
            }

            return false;
        }
    }
}

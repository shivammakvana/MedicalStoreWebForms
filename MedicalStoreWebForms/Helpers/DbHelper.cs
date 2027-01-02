using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace MedicalStoreWebForms.Helpers
{
    public static class DbHelper
    {
        public static string ConnStr =>
            ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;

        public static DataTable GetDataTable(string sql, params SqlParameter[] parameters)
        {
            var dt = new DataTable();
            using (var con = new SqlConnection(ConnStr))
            using (var cmd = new SqlCommand(sql, con))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);
                using (var da = new SqlDataAdapter(cmd))
                    da.Fill(dt);
            }
            return dt;
        }

        public static DataRow GetSingleRow(string sql, params SqlParameter[] parameters)
        {
            var dt = GetDataTable(sql, parameters);
            return dt.Rows.Count > 0 ? dt.Rows[0] : null;
        }

        public static int ExecuteNonQuery(string sql, params SqlParameter[] parameters)
        {
            using (var con = new SqlConnection(ConnStr))
            using (var cmd = new SqlCommand(sql, con))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);
                con.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        public static object ExecuteScalar(string sql, params SqlParameter[] parameters)
        {
            using (var con = new SqlConnection(ConnStr))
            using (var cmd = new SqlCommand(sql, con))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);
                con.Open();
                return cmd.ExecuteScalar();
            }
        }

        public static object ExecuteScalar(SqlConnection con, SqlTransaction tx, string sql, params SqlParameter[] parameters)
        {
            using (var cmd = new SqlCommand(sql, con, tx))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);
                return cmd.ExecuteScalar();
            }
        }

        public static int ExecuteNonQuery(SqlConnection con, SqlTransaction tx, string sql, params SqlParameter[] parameters)
        {
            using (var cmd = new SqlCommand(sql, con, tx))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);
                return cmd.ExecuteNonQuery();
            }
        }

        public static DataRow GetSingleRow(SqlConnection con, SqlTransaction tx, string sql, params SqlParameter[] parameters)
        {
            var dt = new DataTable();
            using (var cmd = new SqlCommand(sql, con, tx))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);
                using (var da = new SqlDataAdapter(cmd))
                    da.Fill(dt);
            }
            return dt.Rows.Count > 0 ? dt.Rows[0] : null;
        }

        public static int CurrentUserId()
        {
            var ctx = System.Web.HttpContext.Current;
            if (ctx?.Session?["UserID"] != null && int.TryParse(ctx.Session["UserID"].ToString(), out int uid))
                return uid;
            return 1;
        }

        public static string P(object value) => value?.ToString() ?? string.Empty;

        public static object DbNullIfEmpty(string value)
        {
            return string.IsNullOrWhiteSpace(value) ? (object)DBNull.Value : value.Trim();
        }

        public static string GetCurrentFinancialYear(DateTime? date = null)
        {
            DateTime d = date ?? DateTime.Now;
            int startYear = d.Month >= 4 ? d.Year : d.Year - 1;
            int endYear = startYear + 1;
            return $"{startYear % 100:D2}-{endYear % 100:D2}";
        }

        public static string PreviewNextBillNo()
        {
            string fy = GetCurrentFinancialYear();
            string prefix = $"MCP/{fy}/";
            object maxObj = ExecuteScalar(
                @"SELECT ISNULL(MAX(TRY_CAST(SUBSTRING(BillNo, LEN(@Prefix) + 1, 20) AS INT)), 0)
                  FROM Sales
                  WHERE BillNo LIKE @LikePrefix",
                new SqlParameter("@Prefix", prefix),
                new SqlParameter("@LikePrefix", prefix + "%"));
            int nextNum = (maxObj != null && maxObj != DBNull.Value ? Convert.ToInt32(maxObj) : 0) + 1;
            return $"{prefix}{nextNum:D5}";
        }

        public static string GenerateNextBillNo(SqlConnection con, SqlTransaction tx)
        {
            string fy = GetCurrentFinancialYear();
            string prefix = $"MCP/{fy}/";
            object maxObj = ExecuteScalar(con, tx,
                @"SELECT ISNULL(MAX(TRY_CAST(SUBSTRING(BillNo, LEN(@Prefix) + 1, 20) AS INT)), 0)
                  FROM Sales WITH (UPDLOCK, HOLDLOCK)
                  WHERE BillNo LIKE @LikePrefix",
                new SqlParameter("@Prefix", prefix),
                new SqlParameter("@LikePrefix", prefix + "%"));
            int nextNum = (maxObj != null && maxObj != DBNull.Value ? Convert.ToInt32(maxObj) : 0) + 1;
            return $"{prefix}{nextNum:D5}";
        }
    }
}

<%@ WebHandler Language="C#" Class="MedicalStoreWebForms.Handlers.PharmacyApi" %>
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web;
using System.Web.Script.Serialization;
using MedicalStoreWebForms.Helpers;

namespace MedicalStoreWebForms.Handlers
{
    public class PharmacyApi : IHttpHandler
    {
        public bool IsReusable => false;

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";
            var js = new JavaScriptSerializer();
            string action = (context.Request.QueryString["action"] ?? "").ToLowerInvariant();

            try
            {
                if (action == "searchitems")
                {
                    string q = (context.Request.QueryString["q"] ?? "").Trim();
                    string likeQ = "%" + q + "%";
                    var dt = DbHelper.GetDataTable(
                        @"SELECT TOP 30
                                 i.ItemId,
                                 ISNULL(i.ItemCode, '') AS ItemCode,
                                 i.ItemName,
                                 ISNULL(i.Unit, 'Strip') AS Unit,
                                 ISNULL(i.GSTPercent, 0) AS GSTPercent,
                                 ISNULL(i.PackSize, 1) AS PackSize,
                                 ISNULL(i.SaleType, 'Both') AS SaleType,
                                 ISNULL(c.CategoryName, '') AS CategoryName,
                                 ISNULL((SELECT SUM(b.StripQty) FROM ItemBatches b WHERE b.ItemId = i.ItemId AND b.IsActive = 1), 0) AS TotalStripStock,
                                 ISNULL((SELECT SUM(b.LooseQty) FROM ItemBatches b WHERE b.ItemId = i.ItemId AND b.IsActive = 1), 0) AS TotalLooseStock
                          FROM Items i
                          LEFT JOIN Categories c ON c.CategoryID = i.CategoryID
                          WHERE i.IsActive = 1
                            AND (@Q = '' OR i.ItemName LIKE @LikeQ OR ISNULL(i.ItemCode, '') LIKE @LikeQ)
                          ORDER BY
                            CASE WHEN ISNULL((SELECT SUM(b.StripQty + b.LooseQty) FROM ItemBatches b WHERE b.ItemId = i.ItemId AND b.IsActive = 1), 0) > 0 THEN 0 ELSE 1 END,
                            i.ItemName ASC",
                        new SqlParameter("@Q", q),
                        new SqlParameter("@LikeQ", likeQ));

                    var list = new List<object>();
                    foreach (DataRow r in dt.Rows)
                    {
                        int ps = Convert.ToInt32(r["PackSize"]);
                        if (ps <= 0) ps = 1;
                        list.Add(new
                        {
                            itemId = Convert.ToInt32(r["ItemId"]),
                            itemCode = r["ItemCode"].ToString(),
                            itemName = r["ItemName"].ToString(),
                            unit = r["Unit"].ToString(),
                            gstPercent = Convert.ToDecimal(r["GSTPercent"]),
                            packSize = ps,
                            saleType = r["SaleType"].ToString(),
                            categoryName = r["CategoryName"].ToString(),
                            totalStripStock = Convert.ToInt32(r["TotalStripStock"]),
                            totalLooseStock = Convert.ToInt32(r["TotalLooseStock"])
                        });
                    }
                    context.Response.Write(js.Serialize(list));
                    return;
                }

                if (action == "getbatches" && int.TryParse(context.Request.QueryString["itemId"], out int itemId))
                {
                    bool inStockOnly = (context.Request.QueryString["inStockOnly"] ?? "1") != "0";
                    string sql = inStockOnly
                        ? @"SELECT BatchId, BatchNo, StripQty, LooseQty, PurchaseRate, SaleRate, LooseSaleRate, MRP, ExpiryDate
                            FROM ItemBatches
                            WHERE ItemId = @ID AND IsActive = 1 AND (StripQty > 0 OR LooseQty > 0)
                            ORDER BY ExpiryDate ASC, BatchId DESC"
                        : @"SELECT BatchId, BatchNo, StripQty, LooseQty, PurchaseRate, SaleRate, LooseSaleRate, MRP, ExpiryDate
                            FROM ItemBatches
                            WHERE ItemId = @ID AND IsActive = 1
                            ORDER BY ExpiryDate ASC, BatchId DESC";

                    var dt = DbHelper.GetDataTable(sql, new SqlParameter("@ID", itemId));

                    var list = new List<object>();
                    foreach (DataRow r in dt.Rows)
                    {
                        list.Add(new
                        {
                            batchId = Convert.ToInt32(r["BatchId"]),
                            batchNo = r["BatchNo"]?.ToString() ?? "",
                            stripQty = Convert.ToInt32(r["StripQty"]),
                            looseQty = Convert.ToInt32(r["LooseQty"]),
                            purchaseRate = Convert.ToDecimal(r["PurchaseRate"]),
                            saleRate = Convert.ToDecimal(r["SaleRate"]),
                            looseSaleRate = Convert.ToDecimal(r["LooseSaleRate"]),
                            mrp = Convert.ToDecimal(r["MRP"]),
                            expiry = r["ExpiryDate"] == DBNull.Value ? "" : Convert.ToDateTime(r["ExpiryDate"]).ToString("MM/yy"),
                            expiryFull = r["ExpiryDate"] == DBNull.Value ? "" : Convert.ToDateTime(r["ExpiryDate"]).ToString("MM/yyyy")
                        });
                    }
                    context.Response.Write(js.Serialize(list));
                    return;
                }

                if (action == "getitemdetails" && int.TryParse(context.Request.QueryString["itemId"], out int detailId))
                {
                    var r = DbHelper.GetSingleRow(
                        "SELECT ItemId, ItemName, ISNULL(Unit,'Strip') AS Unit, GSTPercent, PackSize, SaleType FROM Items WHERE ItemId = @ID",
                        new SqlParameter("@ID", detailId));
                    if (r == null)
                    {
                        context.Response.Write("{}");
                        return;
                    }
                    context.Response.Write(js.Serialize(new
                    {
                        itemId = Convert.ToInt32(r["ItemId"]),
                        itemName = r["ItemName"].ToString(),
                        unit = r["Unit"].ToString(),
                        gstPercent = Convert.ToDecimal(r["GSTPercent"]),
                        packSize = Convert.ToInt32(r["PackSize"]),
                        saleType = r["SaleType"]?.ToString() ?? "Both"
                    }));
                    return;
                }

                if (action == "quickaddcustomer" && context.Request.HttpMethod == "POST")
                {
                    using (var reader = new StreamReader(context.Request.InputStream))
                    {
                        var body = js.Deserialize<Dictionary<string, string>>(reader.ReadToEnd()) ?? new Dictionary<string, string>();
                        string title = body.ContainsKey("title") ? (body["title"] ?? "").Trim() : "";
                        string name = body.ContainsKey("name") ? (body["name"] ?? "").Trim() : "";
                        string phone = body.ContainsKey("phone") ? (body["phone"] ?? "").Trim() : "";
                        string address = body.ContainsKey("address") ? (body["address"] ?? "").Trim() : "";
                        if (string.IsNullOrEmpty(name))
                        {
                            context.Response.Write(js.Serialize(new { success = false, message = "Customer name is required." }));
                            return;
                        }
                        var parts = name.Split(new[] { ' ' }, 2);
                        string first = parts[0];
                        string last = parts.Length > 1 ? parts[1] : "";

                        int cid = Convert.ToInt32(DbHelper.ExecuteScalar(
                            @"INSERT INTO Customers (Title, FirstName, LastName, Phone, Address, CreatedAt)
                              OUTPUT INSERTED.CustomerID
                              VALUES (@T, @F, @L, @P, @A, @Now)",
                            new SqlParameter("@T", DbHelper.DbNullIfEmpty(title)),
                            new SqlParameter("@F", first),
                            new SqlParameter("@L", DbHelper.DbNullIfEmpty(last)),
                            new SqlParameter("@P", DbHelper.DbNullIfEmpty(phone)),
                            new SqlParameter("@A", DbHelper.DbNullIfEmpty(address)),
                            new SqlParameter("@Now", DateTime.Now)));

                        string display = string.IsNullOrEmpty(title) ? name : (title + " " + name);
                        context.Response.Write(js.Serialize(new { success = true, customerId = cid, fullName = display }));
                        return;
                    }
                }

                context.Response.StatusCode = 400;
                context.Response.Write(js.Serialize(new { error = "Unknown action." }));
            }
            catch (Exception ex)
            {
                context.Response.StatusCode = 500;
                context.Response.Write(js.Serialize(new { error = ex.Message }));
            }
        }
    }
}

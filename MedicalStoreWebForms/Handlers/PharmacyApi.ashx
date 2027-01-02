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
                if (action == "getbatches" && int.TryParse(context.Request.QueryString["itemId"], out int itemId))
                {
                    var dt = DbHelper.GetDataTable(
                        @"SELECT BatchId, BatchNo, StripQty, LooseQty, SaleRate, LooseSaleRate, MRP, ExpiryDate
                          FROM ItemBatches
                          WHERE ItemId = @ID AND IsActive = 1 AND (StripQty > 0 OR LooseQty > 0)
                          ORDER BY ExpiryDate ASC, BatchId DESC",
                        new SqlParameter("@ID", itemId));

                    var list = new List<object>();
                    foreach (DataRow r in dt.Rows)
                    {
                        list.Add(new
                        {
                            batchId = Convert.ToInt32(r["BatchId"]),
                            batchNo = r["BatchNo"]?.ToString() ?? "",
                            stripQty = Convert.ToInt32(r["StripQty"]),
                            looseQty = Convert.ToInt32(r["LooseQty"]),
                            saleRate = Convert.ToDecimal(r["SaleRate"]),
                            looseSaleRate = Convert.ToDecimal(r["LooseSaleRate"]),
                            mrp = Convert.ToDecimal(r["MRP"]),
                            expiry = r["ExpiryDate"] == DBNull.Value ? "" : Convert.ToDateTime(r["ExpiryDate"]).ToString("MMM yyyy")
                        });
                    }
                    context.Response.Write(js.Serialize(list));
                    return;
                }

                if (action == "getitemdetails" && int.TryParse(context.Request.QueryString["itemId"], out int detailId))
                {
                    var r = DbHelper.GetSingleRow(
                        "SELECT ItemId, ItemName, GSTPercent, PackSize, SaleType FROM Items WHERE ItemId = @ID",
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

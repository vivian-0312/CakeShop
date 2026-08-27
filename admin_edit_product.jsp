<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  if (session.getAttribute("admin") == null) {
    response.sendRedirect("admin_login.jsp"); return;
  }
  String editError = null;
  if ("POST".equals(request.getMethod())) {
    int id       = Integer.parseInt(request.getParameter("id"));
    String name  = request.getParameter("name");
    int price    = Integer.parseInt(request.getParameter("price"));
    int stock    = Integer.parseInt(request.getParameter("stock"));
    String image = request.getParameter("image");
    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
         PreparedStatement ps = conn.prepareStatement(
           "UPDATE product SET name=?, base_price=?, stock=?, image_url=? WHERE id=?")) {
      ps.setString(1, name); ps.setInt(2, price); ps.setInt(3, stock);
      ps.setString(4, image); ps.setInt(5, id);
      ps.executeUpdate();
    } catch (Exception e) { e.printStackTrace(); editError = "更新失敗，請稍後再試"; }
    if (editError == null) { response.sendRedirect("admin_products.jsp"); return; }
  }
  // Load product for GET (or after error)
  Map<String,Object> p = new HashMap<>();
  String idParam = request.getParameter("id");
  if (idParam == null && "POST".equals(request.getMethod())) idParam = request.getParameter("id");
  if (idParam != null) {
    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
         PreparedStatement ps = conn.prepareStatement(
           "SELECT id, name, base_price, stock, image_url FROM product WHERE id=?")) {
      ps.setInt(1, Integer.parseInt(idParam));
      try (ResultSet rs = ps.executeQuery()) {
        if (rs.next()) {
          p.put("id", rs.getInt("id"));
          p.put("name", rs.getString("name") != null ? rs.getString("name") : "");
          p.put("base_price", rs.getInt("base_price"));
          p.put("stock", rs.getInt("stock"));
          p.put("image_url", rs.getString("image_url") != null ? rs.getString("image_url") : "");
        }
      }
    } catch (Exception e) { e.printStackTrace(); }
  }
  if (p.isEmpty()) { response.sendRedirect("admin_products.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="UTF-8">
<title>編輯商品</title>
<style>
body { margin: 0; font-family: "Microsoft JhengHei"; background: #fff7f8; }
.container { width: 500px; margin: 60px auto; background: white; padding: 40px; border-radius: 20px; box-shadow: 0 5px 20px rgba(0,0,0,0.05); }
.title { font-size: 32px; color: #d98c9b; margin-bottom: 30px; text-align: center; }
.error { color: red; margin-bottom: 15px; text-align: center; }
input { width: 100%; padding: 14px; margin-bottom: 20px; border: 1px solid #f1cfd5; border-radius: 12px; font-size: 16px; box-sizing: border-box; }
button { width: 100%; padding: 14px; border: none; border-radius: 12px; background: #e8a7b1; color: white; font-size: 18px; cursor: pointer; }
button:hover { opacity: 0.9; }
.back { display: block; text-align: center; margin-top: 20px; color: #999; text-decoration: none; }
</style>
</head>
<body>
<div class="container">
  <div class="title">編輯商品</div>
  <% if (editError != null) { %><div class="error"><%= editError %></div><% } %>
  <form method="post" action="admin_edit_product.jsp">
    <input type="hidden" name="id" value="<%= p.get("id") %>">
    <input type="text" name="name" value="<%= p.get("name") %>" placeholder="商品名稱" required>
    <input type="number" name="price" value="<%= p.get("base_price") %>" placeholder="商品價格" required>
    <input type="number" name="stock" value="<%= p.get("stock") %>" placeholder="庫存" min="0" required>
    <input type="text" name="image" value="<%= p.get("image_url") %>" placeholder="圖片路徑">
    <button type="submit">更新商品</button>
  </form>
  <a class="back" href="admin_products.jsp">返回商品管理</a>
</div>
</body>
</html>

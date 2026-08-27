<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
  if (session.getAttribute("admin") == null) {
    response.sendRedirect("admin_login.jsp"); return;
  }
  String addError = null;
  if ("POST".equals(request.getMethod())) {
    String name   = request.getParameter("name");
    int catId     = Integer.parseInt(request.getParameter("category_id"));
    int price     = Integer.parseInt(request.getParameter("price"));
    int stock     = Integer.parseInt(request.getParameter("stock"));
    String image  = request.getParameter("image");
    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
         PreparedStatement ps = conn.prepareStatement(
           "INSERT INTO product (name, category_id, base_price, stock, image_url) VALUES (?,?,?,?,?)")) {
      ps.setString(1, name); ps.setInt(2, catId); ps.setInt(3, price);
      ps.setInt(4, stock);   ps.setString(5, image);
      ps.executeUpdate();
    } catch (Exception e) { e.printStackTrace(); addError = "新增失敗，請稍後再試"; }
    if (addError == null) { response.sendRedirect("admin_products.jsp"); return; }
  }
%>
<!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="UTF-8">
<title>新增商品</title>
<style>
body { margin: 0; font-family: "Microsoft JhengHei"; background: #fff7f8; }
.container { width: 500px; margin: 60px auto; background: white; padding: 40px; border-radius: 20px; box-shadow: 0 5px 20px rgba(0,0,0,0.05); }
.title { font-size: 32px; color: #d98c9b; margin-bottom: 30px; text-align: center; }
.error { color: red; margin-bottom: 15px; text-align: center; }
input, select { width: 100%; padding: 14px; margin-bottom: 20px; border: 1px solid #f1cfd5; border-radius: 12px; font-size: 16px; box-sizing: border-box; background: #fff; }
button { width: 100%; padding: 14px; border: none; border-radius: 12px; background: #e8a7b1; color: white; font-size: 18px; cursor: pointer; }
button:hover { opacity: 0.9; }
.back { display: block; text-align: center; margin-top: 20px; color: #999; text-decoration: none; }
</style>
</head>
<body>
<div class="container">
  <div class="title">新增商品</div>
  <% if (addError != null) { %><div class="error"><%= addError %></div><% } %>
  <form method="post" action="admin_add_product.jsp">
    <input type="text" name="name" placeholder="商品名稱" required>
    <select name="category_id" required>
      <option value="">-- 選擇分類 --</option>
      <option value="1">女士蛋糕</option>
      <option value="2">男士蛋糕</option>
      <option value="3">鮮果蛋糕</option>
      <option value="4">冰淇淋蛋糕</option>
      <option value="5">雙層蛋糕</option>
      <option value="6">氛圍配件</option>
    </select>
    <input type="number" name="price" placeholder="商品價格" min="1" required>
    <input type="number" name="stock" placeholder="庫存" min="0" required>
    <input type="text" name="image" placeholder="圖片路徑（例如 images/product_75.png）" required>
    <button type="submit">新增商品</button>
  </form>
  <a class="back" href="admin_products.jsp">返回商品管理</a>
</div>
</body>
</html>

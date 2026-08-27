<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  String categoryId = request.getParameter("category");
  String keyword    = request.getParameter("keyword");
  if (keyword != null) keyword = keyword.trim();

  List<Map<String, Object>> products   = new ArrayList<>();
  List<Map<String, Object>> categories = new ArrayList<>();
  String error = null;

  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
    try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM Category ORDER BY id");
         ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String, Object> cat = new HashMap<>();
        cat.put("category_id", rs.getInt("id"));
        cat.put("name", rs.getString("name"));
        categories.add(cat);
      }
    }
    StringBuilder sb = new StringBuilder("SELECT * FROM Product WHERE 1=1");
    if (categoryId != null && !categoryId.isEmpty()) sb.append(" AND category_id = ?");
    if (keyword != null && !keyword.isEmpty()) sb.append(" AND name LIKE ?");
    sb.append(" ORDER BY category_id, id");
    try (PreparedStatement ps = conn.prepareStatement(sb.toString())) {
      int idx = 1;
      if (categoryId != null && !categoryId.isEmpty()) ps.setInt(idx++, Integer.parseInt(categoryId));
      if (keyword != null && !keyword.isEmpty()) ps.setString(idx, "%" + keyword + "%");
      try (ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
          Map<String, Object> p = new HashMap<>();
          p.put("product_id", rs.getInt("id"));
          p.put("category_id", rs.getInt("category_id"));
          p.put("name", rs.getString("name"));
          p.put("base_price", rs.getInt("base_price"));
          p.put("stock", rs.getInt("stock"));
          p.put("has_filling", rs.getInt("has_filling"));
          p.put("image_url", rs.getString("image_url"));
          products.add(p);
        }
      }
    }
  } catch (SQLException e) {
    e.printStackTrace();
    error = "資料庫連線失敗：" + e.getMessage();
  }
  String selectedCategory = categoryId;
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>全部商品 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }

 	/* header 樣式已移至 header.jsp */

    .category-bar {
      background: #ffffff;
      border-bottom: 1px solid #f5d0da;
      padding: 12px 40px;
      display: flex;
      gap: 10px;
      flex-wrap: wrap;
    }
    .category-bar a {
      padding: 6px 18px;
      border-radius: 20px;
      text-decoration: none;
      color: #c47a8a;
      border: 1.5px solid #e8b4bf;
      font-size: 0.88rem;
      background: white;
      transition: all 0.2s;
    }
    .category-bar a.active, .category-bar a:hover { background: #e8919e; color: white; border-color: #e8919e; }

    .product-grid {
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(190px, 1fr));
      gap: 20px;
      padding: 28px 40px 50px;
    }
    .product-card {
      background: #ffffff;
      border-radius: 16px;
      padding: 20px 16px;
      text-align: center;
      border: 1px solid #f5e0e6;
      transition: box-shadow 0.2s;
    }
    .product-card:hover { box-shadow: 0 4px 16px rgba(200,120,140,0.15); }
    .product-card img { width: 100%; height: 160px; object-fit: cover; border-radius: 10px; margin-bottom: 12px; background: #f5e0e6; }
    .product-card .no-img { width: 100%; height: 160px; border-radius: 10px; margin-bottom: 12px; background: #f9eef2; display: flex; align-items: center; justify-content: center; font-size: 2rem; }
    .product-card .name { font-size: 0.85rem; color: #555; margin-bottom: 10px; line-height: 1.5; }
    .product-card .price { color: #e8919e; font-weight: bold; font-size: 1.05rem; margin-bottom: 14px; }
    .product-card a {
      display: inline-block;
      padding: 6px 20px;
      background: #f9e0e6;
      color: #c47a8a;
      border-radius: 20px;
      text-decoration: none;
      font-size: 0.85rem;
      transition: all 0.2s;
    }
    .product-card a:hover { background: #e8919e; color: white; }
    .error { color: #e8919e; padding: 24px 40px; }

  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="category-bar">
  <a href="products.jsp" class="<%= selectedCategory == null && (keyword == null || keyword.isEmpty()) ? "active" : "" %>">全部</a>
  <% if (categories != null) { for (Map<String, Object> cat : categories) { %>
    <a href="products.jsp?category=<%= cat.get("category_id") %>"
       class="<%= String.valueOf(cat.get("category_id")).equals(selectedCategory) ? "active" : "" %>">
      <%= cat.get("name") %>
    </a>
  <% }} %>
  <form method="get" action="products.jsp" style="margin-left:auto;display:flex;gap:6px;align-items:center;">
    <input type="text" name="keyword" value="<%= keyword != null ? keyword : "" %>"
           placeholder="搜尋商品名稱..."
           style="padding:5px 14px;border:1.5px solid #e8b4bf;border-radius:20px;font-size:0.88rem;outline:none;width:180px;">
    <button type="submit"
            style="padding:5px 16px;background:#e8919e;color:white;border:none;border-radius:20px;font-size:0.88rem;cursor:pointer;">搜尋</button>
  </form>
</div>

<% if (error != null) { %>
  <p class="error"><%= error %></p>
<% } else { %>
<div class="product-grid">
  <% if (products != null) { for (Map<String, Object> p : products) { %>
    <div class="product-card">
      <% String imgUrl = (String) p.get("image_url"); %>
      <% if (imgUrl != null) { %>
        <img src="<%= imgUrl %>" alt="<%= p.get("name") %>">
      <% } else { %>
        <div class="no-img">🎂</div>
      <% } %>
      <div class="name"><%= p.get("name") %></div>
      <div class="price">NT$ <%= p.get("base_price") %> 起</div>
      <% int pStock = (int) p.get("stock"); %>
      <% if (pStock <= 5 && pStock > 0) { %>
        <div style="font-size:0.75rem;color:#e8919e;margin:2px 0 4px;">僅剩 <%= pStock %> 件</div>
      <% } else if (pStock == 0) { %>
        <div style="font-size:0.75rem;color:#bbb;margin:2px 0 4px;">已售完</div>
      <% } %>
      <a href="product.jsp?id=<%= p.get("product_id") %>" <%= pStock == 0 ? "style='pointer-events:none;opacity:0.5;'" : "" %>>選購</a>
    </div>
  <% }} %>
</div>
<% } %>

</body>
</html>
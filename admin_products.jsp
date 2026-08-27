<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  if (session.getAttribute("admin") == null) {
    response.sendRedirect("admin_login.jsp"); return;
  }
  if ("POST".equals(request.getMethod())) {
    String postAction = request.getParameter("action");
    if ("toggleFeatured".equals(postAction)) {
      int id = Integer.parseInt(request.getParameter("id"));
      int current = Integer.parseInt(request.getParameter("current"));
      int newVal = (current == 1) ? 0 : 1;
      try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
           PreparedStatement ps = conn.prepareStatement("UPDATE product SET featured=? WHERE id=?")) {
        ps.setInt(1, newVal); ps.setInt(2, id); ps.executeUpdate();
      } catch (Exception e) { e.printStackTrace(); }
    } else if ("deleteProduct".equals(postAction)) {
      int id = Integer.parseInt(request.getParameter("id"));
      try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
           PreparedStatement ps = conn.prepareStatement("DELETE FROM product WHERE id=?")) {
        ps.setInt(1, id); ps.executeUpdate();
      } catch (Exception e) { e.printStackTrace(); }
    }
    response.sendRedirect("admin_products.jsp"); return;
  }
  List<Map<String,Object>> products = new ArrayList<>();
  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
       PreparedStatement ps = conn.prepareStatement(
         "SELECT id, name, base_price, stock, featured, image_url FROM product ORDER BY id DESC");
       ResultSet rs = ps.executeQuery()) {
    while (rs.next()) {
      Map<String,Object> row = new HashMap<>();
      row.put("id", rs.getInt("id"));
      row.put("name", rs.getString("name"));
      row.put("base_price", rs.getInt("base_price"));
      row.put("stock", rs.getInt("stock"));
      row.put("featured", rs.getInt("featured"));
      row.put("image_url", rs.getString("image_url"));
      products.add(row);
    }
  } catch (Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="UTF-8">
<title>商品管理</title>
<style>
* { box-sizing: border-box; margin: 0; padding: 0; }
body { font-family: "Microsoft JhengHei", sans-serif; background: #fff7f8; }
.container { display: flex; min-height: 100vh; }
.sidebar { width: 220px; background: white; padding: 28px 20px; box-shadow: 2px 0 10px rgba(0,0,0,0.05); flex-shrink: 0; }
.sidebar h2 { color: #d98c9b; margin-bottom: 32px; font-size: 1.1rem; }
.sidebar a { display: block; padding: 11px 14px; margin-bottom: 8px; border-radius: 10px; text-decoration: none; color: #666; font-size: 0.92rem; transition: background 0.15s; }
.sidebar a:hover { background: #f7d7dc; }
.sidebar a.active { background: #f7d7dc; color: #c47a8a; font-weight: 600; }
.content { flex: 1; padding: 32px 36px; }
.title { font-size: 1.5rem; color: #d98c9b; margin-bottom: 24px; }
.toolbar { display: flex; gap: 12px; align-items: center; margin-bottom: 24px; flex-wrap: wrap; }
.search-box { flex: 1; min-width: 200px; max-width: 340px; padding: 9px 16px; border: 1.5px solid #e8d0d8; border-radius: 20px; font-size: 0.92rem; outline: none; }
.search-box:focus { border-color: #e8919e; }
.add-btn { background: #e8a7b1; color: white; border: none; padding: 10px 22px; border-radius: 20px; cursor: pointer; font-size: 0.92rem; white-space: nowrap; }
.add-btn:hover { background: #d4778a; }
.result-count { font-size: 0.85rem; color: #aaa; }
.product-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 16px; }
.product-card { background: white; border-radius: 14px; overflow: hidden; box-shadow: 0 2px 8px rgba(0,0,0,0.06); display: flex; flex-direction: column; }
.product-card img { width: 100%; height: 120px; object-fit: cover; }
.product-card .no-img { width: 100%; height: 120px; background: #f9eef2; display: flex; align-items: center; justify-content: center; font-size: 1.8rem; }
.product-info { padding: 12px; flex: 1; display: flex; flex-direction: column; gap: 6px; }
.product-name { font-size: 0.85rem; font-weight: 600; color: #3a3a3a; line-height: 1.4; }
.price { color: #e8919e; font-size: 0.9rem; font-weight: bold; }
.stock { color: #999; font-size: 0.78rem; }
.featured-badge { display: inline-block; font-size: 0.72rem; padding: 2px 8px; border-radius: 10px; font-weight: 600; margin-bottom: 2px; }
.featured-badge.on  { background: #fff3cd; color: #b8860b; }
.featured-badge.off { background: #f0f0f0; color: #999; }
.btn-group { display: flex; gap: 6px; margin-top: auto; padding-top: 8px; flex-wrap: wrap; }
.edit-btn, .delete-btn, .feature-btn { width: 100%; border: none; padding: 7px 4px; border-radius: 8px; cursor: pointer; font-size: 0.78rem; }
.edit-btn    { background: #f7d7dc; color: #c47a8a; }
.delete-btn  { background: #eee; color: #666; }
.feature-btn.on  { background: #fff3cd; color: #b8860b; }
.feature-btn.off { background: #f0f0f0; color: #888; }
.edit-btn:hover    { background: #f0c0cc; }
.delete-btn:hover  { background: #ddd; }
.feature-btn:hover { opacity: 0.8; }
.product-card.hidden { display: none; }
</style>
</head>
<body>
<div class="container">
  <div class="sidebar">
    <h2>管理後台</h2>
    <a href="admin_dashboard.jsp">📊 儀表板</a>
    <a href="admin_products.jsp" class="active">📦 商品管理</a>
    <a href="admin_orders.jsp">🧾 訂單管理</a>
    <a href="admin_users.jsp">👥 會員列表</a>
    <a href="admin_logout.jsp">🚪 登出</a>
  </div>
  <div class="content">
    <div class="title">商品管理</div>
    <div class="toolbar">
      <input class="search-box" id="searchInput" type="text" placeholder="🔍 搜尋商品名稱…" oninput="filterProducts()">
      <span class="result-count" id="resultCount"></span>
      <button class="add-btn" onclick="location.href='admin_add_product.jsp'">＋ 新增商品</button>
    </div>
    <div class="product-grid" id="productGrid">
    <% for (Map<String,Object> p : products) {
         int isFeatured = (int) p.get("featured"); %>
      <div class="product-card" data-name="<%= p.get("name") %>">
        <% String imgUrl = (String) p.get("image_url"); %>
        <% if (imgUrl != null && !imgUrl.isEmpty()) { %>
          <img src="<%= request.getContextPath() %>/<%= imgUrl %>" alt="">
        <% } else { %>
          <div class="no-img">🎂</div>
        <% } %>
        <div class="product-info">
          <div class="product-name"><%= p.get("name") %></div>
          <div class="price">NT$ <%= p.get("base_price") %></div>
          <div class="stock">庫存：<%= p.get("stock") %></div>
          <span class="featured-badge <%= isFeatured == 1 ? "on" : "off" %>">
            <%= isFeatured == 1 ? "⭐ 精選中" : "未精選" %>
          </span>
          <div class="btn-group">
            <a href="admin_edit_product.jsp?id=<%= p.get("id") %>" style="flex:1;display:block">
              <button class="edit-btn">編輯</button>
            </a>
            <form action="admin_products.jsp" method="post" style="flex:1">
              <input type="hidden" name="action" value="toggleFeatured">
              <input type="hidden" name="id" value="<%= p.get("id") %>">
              <input type="hidden" name="current" value="<%= isFeatured %>">
              <button type="submit" class="feature-btn <%= isFeatured == 1 ? "on" : "off" %>">
                <%= isFeatured == 1 ? "取消精選" : "設為精選" %>
              </button>
            </form>
            <form action="admin_products.jsp" method="post" style="flex:1" onsubmit="return confirm('確定要下架此商品？')">
              <input type="hidden" name="action" value="deleteProduct">
              <input type="hidden" name="id" value="<%= p.get("id") %>">
              <button type="submit" class="delete-btn">下架</button>
            </form>
          </div>
        </div>
      </div>
    <% } %>
    </div>
  </div>
</div>
<script>
function filterProducts() {
  const q = document.getElementById('searchInput').value.trim().toLowerCase();
  const cards = document.querySelectorAll('.product-card');
  let count = 0;
  cards.forEach(card => {
    const name = card.dataset.name.toLowerCase();
    if (name.includes(q)) { card.classList.remove('hidden'); count++; }
    else card.classList.add('hidden');
  });
  const total = cards.length;
  document.getElementById('resultCount').textContent =
    q ? `顯示 ${count} / ${total} 筆` : `共 ${total} 筆商品`;
}
window.addEventListener('DOMContentLoaded', filterProducts);
</script>
</body>
</html>

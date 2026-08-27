<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  HttpSession detailSess = request.getSession(false);
  if (detailSess == null || detailSess.getAttribute("memberId") == null) {
    response.sendRedirect("login.jsp"); return;
  }
  int detailMemberId = (int) detailSess.getAttribute("memberId");
  String orderIdParam = request.getParameter("id");
  if (orderIdParam == null) { response.sendRedirect("order_history.jsp"); return; }
  int orderId;
  try { orderId = Integer.parseInt(orderIdParam); }
  catch (NumberFormatException e) { response.sendRedirect("order_history.jsp"); return; }

  Map<String, Object> orderInfo = null;
  List<Map<String, Object>> items = new ArrayList<>();
  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
    try (PreparedStatement ps = conn.prepareStatement(
        "SELECT o.id, o.total_price, o.status, o.pickup_date, o.created_at,"
        + " p.payment_method, p.payment_status"
        + " FROM `order` o LEFT JOIN payment p ON o.id = p.order_id"
        + " WHERE o.id = ? AND o.member_id = ?")) {
      ps.setInt(1, orderId); ps.setInt(2, detailMemberId);
      ResultSet rs = ps.executeQuery();
      if (rs.next()) {
        orderInfo = new java.util.HashMap<>();
        orderInfo.put("id", rs.getInt("id")); orderInfo.put("total_price", rs.getInt("total_price"));
        orderInfo.put("status", rs.getString("status")); orderInfo.put("pickup_date", rs.getString("pickup_date"));
        orderInfo.put("created_at", rs.getString("created_at")); orderInfo.put("payment_method", rs.getString("payment_method"));
        orderInfo.put("payment_status", rs.getString("payment_status"));
      } else { response.sendRedirect("order_history.jsp"); return; }
    }
    try (PreparedStatement ps = conn.prepareStatement(
        "SELECT od.id AS detail_id, od.quantity, od.unit_price,"
        + " p.name AS product_name, p.image_url, p.category_id,"
        + " s.name AS size_name, ct.name AS cream_name, l.name AS layer_name"
        + " FROM orderdetail od JOIN product p ON od.product_id=p.id"
        + " JOIN size s ON od.size_id=s.id JOIN creamtype ct ON od.cream_type_id=ct.id"
        + " JOIN layer l ON od.layer_id=l.id WHERE od.order_id=?")) {
      ps.setInt(1, orderId);
      ResultSet rs = ps.executeQuery();
      while (rs.next()) {
        Map<String, Object> item = new HashMap<>();
        int detailId = rs.getInt("detail_id");
        item.put("detail_id", detailId); item.put("product_name", rs.getString("product_name"));
        item.put("image_url", rs.getString("image_url")); item.put("category_id", rs.getInt("category_id"));
        item.put("size", rs.getString("size_name")); item.put("cream", rs.getString("cream_name"));
        item.put("layer", rs.getString("layer_name")); item.put("quantity", rs.getInt("quantity")); item.put("unit_price", rs.getInt("unit_price"));
        StringBuilder fillings = new StringBuilder();
        try (PreparedStatement fps = conn.prepareStatement(
            "SELECT f.name FROM orderdetailfilling odf JOIN filling f ON odf.filling_id=f.id WHERE odf.order_detail_id=?")) {
          fps.setInt(1, detailId); ResultSet frs = fps.executeQuery();
          while (frs.next()) { if (fillings.length() > 0) fillings.append("、"); fillings.append(frs.getString("name")); }
        }
        item.put("fillings", fillings.length() > 0 ? fillings.toString() : null);
        items.add(item);
      }
    }
  } catch (SQLException e) { e.printStackTrace(); response.sendRedirect("order_history.jsp"); return; }
  int totalPrice = (int) orderInfo.get("total_price");
  int subtotal = totalPrice - 100;
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>訂單詳情 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }
    .container { max-width: 800px; margin: 40px auto; padding: 0 20px 80px; }
    .page-title { font-size: 1.3rem; font-weight: 700; color: #c47a8a; margin-bottom: 28px; }
    
    /* 訂單資訊卡片 */
    .order-info-card {
      background: #fff;
      border: 1px solid #f5e0e6;
      border-radius: 16px;
      padding: 24px 28px;
      margin-bottom: 20px;
    }
    .order-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 20px;
      padding-bottom: 16px;
      border-bottom: 1px solid #f5e0e6;
    }
    .order-number { font-size: 1.2rem; font-weight: 700; color: #3a3a3a; }
    .order-number span { color: #e8919e; }
    
    /* 狀態徽章 */
    .badge {
      display: inline-block;
      padding: 5px 16px;
      border-radius: 20px;
      font-size: 0.85rem;
      font-weight: 600;
    }
    .badge-paid { background: #e8f5e9; color: #2e7d32; }
    
    .info-grid {
      display: grid;
      grid-template-columns: repeat(2, 1fr);
      gap: 16px;
    }
    .info-item {
      display: flex;
      flex-direction: column;
      gap: 4px;
    }
    .info-label { font-size: 0.82rem; color: #999; }
    .info-value { font-size: 0.95rem; color: #3a3a3a; font-weight: 600; }
    
    /* 商品列表 */
    .items-section {
      background: #fff;
      border: 1px solid #f5e0e6;
      border-radius: 16px;
      padding: 24px 28px;
      margin-bottom: 20px;
    }
    .section-title {
      font-size: 1rem;
      font-weight: 700;
      color: #c47a8a;
      margin-bottom: 18px;
      padding-bottom: 12px;
      border-bottom: 1px solid #f5e0e6;
    }
    
    .item-card {
      display: flex;
      align-items: center;
      gap: 16px;
      padding: 16px 0;
      border-bottom: 1px dashed #f5e0e6;
    }
    .item-card:last-child { border-bottom: none; }
    
    .item-image {
      width: 80px;
      height: 80px;
      object-fit: cover;
      border-radius: 12px;
      flex-shrink: 0;
    }
    .item-no-img {
      width: 80px;
      height: 80px;
      background: #f9eef2;
      border-radius: 12px;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 2rem;
      flex-shrink: 0;
    }
    .item-info { flex: 1; }
    .item-name {
      font-size: 1rem;
      font-weight: 700;
      color: #3a3a3a;
      margin-bottom: 8px;
    }
    .item-specs {
      font-size: 0.85rem;
      color: #888;
      line-height: 1.6;
    }
    .item-price {
      font-size: 1.1rem;
      font-weight: 700;
      color: #e8919e;
      white-space: nowrap;
    }
    
    /* 價格摘要 */
    .summary-box {
      background: #fff0f4;
      border-radius: 12px;
      padding: 20px 24px;
      margin-top: 20px;
    }
    .summary-row {
      display: flex;
      justify-content: space-between;
      font-size: 0.95rem;
      color: #666;
      margin-bottom: 10px;
    }
    .summary-row:last-child { margin-bottom: 0; }
    .summary-row.total {
      border-top: 1.5px solid #f5c0cc;
      padding-top: 14px;
      margin-top: 10px;
      font-size: 1.15rem;
      font-weight: 700;
      color: #3a3a3a;
    }
    .summary-row.total span:last-child { color: #e8919e; font-size: 1.3rem; }
    
    /* 返回按鈕 */
    .back-btn {
      display: inline-block;
      padding: 12px 32px;
      background: #e8919e;
      color: #fff;
      border-radius: 30px;
      text-decoration: none;
      font-size: 0.95rem;
      transition: background 0.2s;
      margin-top: 20px;
    }
    .back-btn:hover { background: #d4778a; }
  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="container">
  <p class="page-title">📦 訂單詳情</p>

  <!-- 訂單資訊 -->
  <div class="order-info-card">
    <div class="order-header">
      <p class="order-number">訂單編號 <span>#<%= orderInfo.get("id") %></span></p>
      <span class="badge badge-paid"><%= orderInfo.get("payment_status") %></span>
    </div>
    
    <div class="info-grid">
      <div class="info-item">
        <span class="info-label">訂單狀態</span>
        <span class="info-value"><%= orderInfo.get("status") %></span>
      </div>
      <div class="info-item">
        <span class="info-label">付款方式</span>
        <span class="info-value"><%= orderInfo.get("payment_method") %></span>
      </div>
      <div class="info-item">
        <span class="info-label">取件日期</span>
        <span class="info-value"><%= orderInfo.get("pickup_date") != null ? orderInfo.get("pickup_date") : "—" %></span>
      </div>
      <div class="info-item">
        <span class="info-label">建立時間</span>
        <span class="info-value"><%= orderInfo.get("created_at") %></span>
      </div>
    </div>
  </div>

  <!-- 商品明細 -->
  <div class="items-section">
    <p class="section-title">🎂 訂購商品</p>
    
    <% if (items != null && !items.isEmpty()) {
         for (Map<String, Object> item : items) {
           String img = (String) item.get("image_url");
           String fillings = (String) item.get("fillings");
    %>
    <div class="item-card">
      <% if (img != null && !img.isEmpty()) { %>
        <img class="item-image" src="<%= img %>" alt="<%= item.get("product_name") %>">
      <% } else { %>
        <div class="item-no-img">🎂</div>
      <% } %>
      
      <div class="item-info">
        <p class="item-name"><%= item.get("product_name") %></p>
        <div class="item-specs">
          <% if ((int) item.get("category_id") != 6) { %>
            尺寸：<%= item.get("size") %><br>
            奶油：<%= item.get("cream") %>　｜　層數：<%= item.get("layer") %><br>
            <% if (fillings != null) { %>
              夾心：<%= fillings %>
            <% } %>
          <% } %>
        </div>
      </div>
      
      <div class="item-price">NT$ <%= item.get("unit_price") %></div>
    </div>
    <% }} else { %>
      <p style="text-align:center;color:#aaa;padding:20px 0;">無商品資訊</p>
    <% } %>
    
    <!-- 價格摘要 -->
    <div class="summary-box">
      <div class="summary-row">
        <span>商品小計</span>
        <span>NT$ <%= subtotal %></span>
      </div>
      <div class="summary-row">
        <span>運費</span>
        <span>NT$ 100</span>
      </div>
      <div class="summary-row total">
        <span>訂單總額</span>
        <span>NT$ <%= totalPrice %></span>
      </div>
    </div>
  </div>

  <a class="back-btn" href="order_history.jsp">← 返回訂單列表</a>
</div>

</body>
</html>
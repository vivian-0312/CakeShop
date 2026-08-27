<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  HttpSession orderSess = request.getSession(false);
  if (orderSess == null || orderSess.getAttribute("memberId") == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  int orderMemberId = (int) orderSess.getAttribute("memberId");
  List<Map<String, Object>> orders = new ArrayList<>();
  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
    String sql = "SELECT o.id, o.total_price, o.status, o.pickup_date, o.created_at,"
               + " p.payment_method, p.payment_status"
               + " FROM `order` o LEFT JOIN payment p ON o.id = p.order_id"
               + " WHERE o.member_id = ? ORDER BY o.id DESC";
    try (PreparedStatement ps = conn.prepareStatement(sql)) {
      ps.setInt(1, orderMemberId);
      ResultSet rs = ps.executeQuery();
      while (rs.next()) {
        Map<String, Object> order = new HashMap<>();
        order.put("id",             rs.getInt("id"));
        order.put("total_price",    rs.getInt("total_price"));
        order.put("status",         rs.getString("status"));
        order.put("pickup_date",    rs.getString("pickup_date"));
        order.put("created_at",     rs.getString("created_at"));
        order.put("payment_method", rs.getString("payment_method"));
        order.put("payment_status", rs.getString("payment_status"));
        orders.add(order);
      }
    }
  } catch (SQLException e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>訂單紀錄 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }
    .container { max-width: 760px; margin: 40px auto; padding: 0 20px 80px; }
    .page-title { font-size: 1.3rem; font-weight: 700; color: #c47a8a; margin-bottom: 28px; }

    /* 訂單卡片 */
    .order-card {
      background: #fff;
      border: 1px solid #f5e0e6;
      border-radius: 16px;
      padding: 24px 28px;
      margin-bottom: 20px;
    }
    .order-card-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 16px;
      padding-bottom: 14px;
      border-bottom: 1px solid #f5e0e6;
    }
    .order-id { font-size: 1rem; font-weight: 700; color: #3a3a3a; }
    .order-id span { color: #c47a8a; }
    .order-date { font-size: 0.82rem; color: #bbb; margin-top: 4px; }

    /* 狀態徽章 */
    .badge {
      display: inline-block;
      padding: 4px 14px;
      border-radius: 20px;
      font-size: 0.8rem;
      font-weight: 600;
    }
    .badge-paid { background: #e8f5e9; color: #2e7d32; }

    /* 訂單詳細列 */
    .order-rows { display: flex; flex-direction: column; gap: 8px; }
    .order-row {
      display: flex;
      justify-content: space-between;
      font-size: 0.88rem;
      color: #888;
    }
    .order-row span:last-child { color: #3a3a3a; font-weight: 600; }
    .order-row.total-row { 
      margin-top: 8px;
      padding-top: 12px;
      border-top: 1px dashed #f5e0e6;
      font-size: 1rem;
    }
    .order-row.total-row span:last-child { color: #e8919e; font-size: 1.1rem; }

    /* 查看詳情按鈕 */
    .detail-btn {
      display: inline-block;
      width: 100%;
      padding: 10px;
      margin-top: 14px;
      background: #fff;
      border: 1.5px solid #e8919e;
      border-radius: 24px;
      color: #e8919e;
      text-align: center;
      text-decoration: none;
      font-size: 0.9rem;
      font-weight: 600;
      transition: all 0.2s;
    }
    .detail-btn:hover {
      background: #e8919e;
      color: #fff;
    }

    /* 空訂單 */
    .empty-box {
      text-align: center;
      padding: 70px 20px;
    }
    .empty-box .empty-icon { font-size: 3.5rem; display: block; margin-bottom: 16px; }
    .empty-box p { color: #bbb; font-size: 0.95rem; margin-bottom: 24px; }
    .empty-box a {
      display: inline-block;
      padding: 10px 28px;
      background: #e8919e;
      color: white;
      border-radius: 30px;
      text-decoration: none;
      font-size: 0.95rem;
      transition: background 0.2s;
    }
    .empty-box a:hover { background: #d4778a; }
  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="container">
  <p class="page-title">📋 訂單紀錄</p>

  <% if (orders == null || orders.isEmpty()) { %>

    <div class="empty-box">
      <span class="empty-icon">🎂</span>
      <p>還沒有任何訂單，快去挑選你喜歡的蛋糕吧！</p>
      <a href="products.jsp">前往選購</a>
    </div>

  <% } else {
       for (Map<String, Object> o : orders) {
         String payStatus = (String) o.get("payment_status");
         String ordStatus = (String) o.get("status");
         String badgeClass = "已付款".equals(payStatus) ? "badge-paid" : "badge-pending";
  %>
    <div class="order-card">
      <div class="order-card-header">
        <div>
          <p class="order-id">訂單 <span>#<%= o.get("id") %></span></p>
          <p class="order-date">建立時間：<%= o.get("created_at") %></p>
        </div>
        <span class="badge <%= badgeClass %>"><%= payStatus != null ? payStatus : "待付款" %></span>
      </div>
      <div class="order-rows">
        <div class="order-row">
          <span>訂單狀態</span>
          <span><%= ordStatus %></span>
        </div>
        <div class="order-row">
          <span>付款方式</span>
          <span><%= o.get("payment_method") != null ? o.get("payment_method") : "—" %></span>
        </div>
        <% if (o.get("pickup_date") != null) { %>
        <div class="order-row">
          <span>取件日期</span>
          <span><%= o.get("pickup_date") %></span>
        </div>
        <% } %>
        <div class="order-row total-row">
          <span>應付金額</span>
          <span>NT$ <%= o.get("total_price") %></span>
        </div>
      </div>
      
      <!-- 查看詳情按鈕 -->
      <a class="detail-btn" href="order_detail.jsp?id=<%= o.get("id") %>">查看詳情</a>
    </div>
  <% }} %>

</div>

</body>
</html>
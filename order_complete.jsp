<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
  HttpSession completeSess = request.getSession(false);
  if (completeSess == null || completeSess.getAttribute("memberId") == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  int completeMemberId = (int) completeSess.getAttribute("memberId");
  String orderIdParam = request.getParameter("orderId");
  Integer orderId = null;
  Integer totalPrice = null;
  String orderStatus = null, paymentMethod = null, paymentStatus = null, pickupDate = null, createdAt = null;
  if (orderIdParam != null) {
    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
      String sql = "SELECT o.id, o.total_price, o.status, o.pickup_date, o.created_at,"
                 + " p.payment_method, p.payment_status"
                 + " FROM `order` o LEFT JOIN payment p ON o.id = p.order_id"
                 + " WHERE o.id = ? AND o.member_id = ?";
      try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setInt(1, Integer.parseInt(orderIdParam));
        ps.setInt(2, completeMemberId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
          orderId = rs.getInt("id"); totalPrice = rs.getInt("total_price");
          orderStatus = rs.getString("status"); paymentMethod = rs.getString("payment_method");
          paymentStatus = rs.getString("payment_status"); pickupDate = rs.getString("pickup_date");
          createdAt = rs.getString("created_at");
        }
      }
    } catch (SQLException e) { e.printStackTrace(); }
  }
  String paymentLabel = (paymentMethod != null) ? paymentMethod : "信用卡";
  String statusLabel  = "已付款".equals(paymentStatus) ? "已付款" : "待付款";
  String badgeBg      = "已付款".equals(paymentStatus) ? "#e8f5e9" : "#fff3e0";
  String badgeColor   = "已付款".equals(paymentStatus) ? "#2e7d32" : "#e67e22";
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>訂單完成 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }
    .container { max-width: 860px; margin: 40px auto; padding: 0 20px 80px; }
    .page-title { font-size: 1.3rem; font-weight: 700; color: #c47a8a; margin-bottom: 28px; }
    .steps { display: flex; align-items: center; margin-bottom: 36px; gap: 12px; }
    .step {
      flex: 1; text-align: center; font-size: 0.85rem;
      padding: 10px 0; text-decoration: none;
      border: 1.5px solid #e8d0d8; border-radius: 20px;
      color: #ccc; position: relative;
    }
    .step.active { color: #fff; font-weight: 700; background: #e8919e; border-color: #e8919e; }
    .step.done { color: #c47a8a; border-color: #c9e6c9; background: #f0faf0; }
    .step::after {
      content: '›'; position: absolute; right: -10px; top: 50%;
      transform: translateY(-50%); color: #ddd; font-size: 1.2rem;
    }
    .step:last-child::after { display: none; }

    .complete-box {
      background: #fff; border: 1px solid #f5e0e6; border-radius: 20px;
      padding: 50px 40px; text-align: center;
    }
    .complete-icon { font-size: 4rem; display: block; margin-bottom: 14px; }
    .complete-box h2 { font-size: 1.4rem; color: #c47a8a; margin-bottom: 32px; }

    .info-grid {
      display: grid; grid-template-columns: 1fr 1fr; gap: 20px;
      max-width: 680px; margin: 0 auto 28px; text-align: left;
    }
    .info-panel {
      background: #fff8fa; border: 1px solid #f5e0e6;
      border-radius: 14px; padding: 22px 24px;
    }
    .info-panel h4 {
      font-size: 0.85rem; color: #c47a8a; font-weight: 700;
      margin-bottom: 14px; padding-bottom: 10px; border-bottom: 1px solid #f5e0e6;
    }
    .info-row {
      display: flex; justify-content: space-between;
      font-size: 0.88rem; color: #888; margin-bottom: 10px;
    }
    .info-row:last-child { margin-bottom: 0; }
    .info-row span:last-child { font-weight: 600; color: #3a3a3a; }
    .info-row.highlight span:last-child { color: #e8919e; font-size: 1.05rem; }

    .status-badge {
      display: inline-block; padding: 3px 12px;
      border-radius: 10px; font-size: 0.82rem; font-weight: 600;
    }

    /* 付款說明區塊 */
    .payment-detail {
      max-width: 680px; margin: 0 auto 28px; text-align: left;
      border-radius: 14px; padding: 22px 28px;
      font-size: 0.9rem; line-height: 2;
    }
    .payment-detail.credit { background: #f0f7ff; border: 1px solid #c8dff7; }
    .payment-detail.atm    { background: #f0f4ff; border: 1px solid #c5ceee; }
    .payment-detail.cod    { background: #f3fff0; border: 1px solid #b8e8b0; }
    .payment-detail h4 {
      font-size: 0.9rem; font-weight: 700; color: #3a3a3a;
      margin-bottom: 10px; padding-bottom: 8px;
      border-bottom: 1px solid rgba(0,0,0,0.07);
    }
    .payment-detail table { width: 100%; border-collapse: collapse; }
    .payment-detail td { padding: 4px 0; color: #555; vertical-align: top; }
    .payment-detail td:first-child { width: 110px; color: #888; font-size: 0.85rem; }
    .payment-detail td strong { color: #3a3a3a; }

    /* 按鈕群組 */
    .btn-group { display: flex; gap: 14px; justify-content: center; flex-wrap: wrap; }
    .home-btn {
      display: inline-block; padding: 13px 44px;
      background: #e8919e; color: #fff; border-radius: 30px;
      text-decoration: none; font-size: 0.95rem; transition: background 0.2s;
    }
    .home-btn:hover { background: #d4778a; }
    .order-btn {
      display: inline-block; padding: 13px 44px;
      background: #fff; color: #e8919e;
      border: 1.5px solid #e8919e; border-radius: 30px;
      text-decoration: none; font-size: 0.95rem; transition: all 0.2s;
    }
    .order-btn:hover { background: #fff0f4; }
  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="container">
  <p class="page-title">🛍️ 訂單完成</p>

  <div class="steps">
    <div class="step done">① 購物車</div>
    <div class="step done">② 確認訂單</div>
    <div class="step active">③ 付款完成</div>
  </div>

  <div class="complete-box">
    <span class="complete-icon">🎉</span>
    <h2>訂單已成立，感謝您的購買！</h2>

    <% if (orderId != null) { %>

    <div class="info-grid">
      <div class="info-panel">
        <h4>📦 訂單資訊</h4>
        <div class="info-row">
          <span>訂單編號</span><span>#<%= orderId %></span>
        </div>
        <div class="info-row">
          <span>訂單狀態</span><span><%= orderStatus %></span>
        </div>
        <% if (pickupDate != null) { %>
        <div class="info-row">
          <span>取件日期</span><span><%= pickupDate %></span>
        </div>
        <% } %>
        <div class="info-row">
          <span>建立時間</span><span><%= createdAt != null ? createdAt : "—" %></span>
        </div>
        <div class="info-row highlight">
          <span>訂單總額</span><span>NT$ <%= totalPrice %></span>
        </div>
      </div>

      <div class="info-panel">
        <h4>💳 付款資訊</h4>
        <div class="info-row">
          <span>付款方式</span><span><%= paymentLabel %></span>
        </div>
        <div class="info-row">
          <span>付款狀態</span>
          <span>
            <span class="status-badge" style="background:<%= badgeBg %>;color:<%= badgeColor %>;">
              <%= statusLabel %>
            </span>
          </span>
        </div>
        <div class="info-row highlight">
          <span>付款金額</span><span>NT$ <%= totalPrice %></span>
        </div>
      </div>
    </div>

    <%-- 依付款方式顯示對應的收據資訊 --%>
    <% if ("到店付款".equals(paymentMethod)) { %>
    <div class="payment-detail cod">
      <h4>🏪 到店付款資訊</h4>
      <table>
        <tr><td>付款方式</td><td><strong>取件時現場付款</strong></td></tr>
        <tr><td>應付金額</td><td><strong>NT$ <%= totalPrice %></strong></td></tr>
        <tr><td>取件日期</td><td><strong><%= pickupDate != null ? pickupDate : "—" %></strong></td></tr>
        <tr><td>注意事項</td><td><strong>取件時請出示訂單編號 #<%= orderId %> 並付清款項</strong></td></tr>
      </table>
    </div>

    <% } else if ("信用卡".equals(paymentMethod)) { %>
    <div class="payment-detail credit">
      <h4>💳 信用卡付款成功</h4>
      <table>
        <tr><td>授權碼</td><td><strong>TW<%= orderId %>AUTH</strong></td></tr>
        <tr><td>付款金額</td><td><strong>NT$ <%= totalPrice %></strong></td></tr>
        <tr><td>付款時間</td><td><strong><%= createdAt %></strong></td></tr>
        <tr><td>備註</td><td><strong>款項已成功從您的信用卡扣除</strong></td></tr>
      </table>
    </div>

    <% } else if ("ATM轉帳".equals(paymentMethod)) { %>
    <div class="payment-detail atm">
      <h4>🏦 ATM 轉帳付款成功</h4>
      <table>
        <tr><td>轉帳帳號</td><td><strong>玉山銀行（808）1234-5678-9012-3456</strong></td></tr>
        <tr><td>付款金額</td><td><strong>NT$ <%= totalPrice %></strong></td></tr>
        <tr><td>付款時間</td><td><strong><%= createdAt %></strong></td></tr>
        <tr><td>備註</td><td><strong>款項已確認入帳，訂單正在等待店家確認</strong></td></tr>
      </table>
    </div>

    <% } %>

    <% } else { %>
      <p style="color:#aaa;margin-top:16px;">找不到訂單資訊，請至訂單紀錄查看。</p>
    <% } %>

    <!-- 按鈕群組：回首頁 + 查看訂單 -->
    <div class="btn-group">
      <a class="order-btn" href="order_history.jsp">查看訂單紀錄</a>
      <a class="home-btn" href="home.jsp">回到首頁</a>
    </div>
  </div>
</div>

</body>
</html>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, java.sql.Types, java.time.LocalDate" %>
<%
  request.setCharacterEncoding("UTF-8");
  HttpSession checkoutSess = request.getSession(false);
  if (checkoutSess == null || checkoutSess.getAttribute("memberId") == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  int memberId = (int) checkoutSess.getAttribute("memberId");
  String errorMsg = null;
  List<Map<String, Object>> cartItems = new ArrayList<>();
  int subtotal = 0;

  if ("POST".equals(request.getMethod())) {
    String receiverName  = request.getParameter("receiver_name");
    String receiverPhone = request.getParameter("receiver_phone");
    String paymentMethod = request.getParameter("payment_method");
    String pickupDate    = request.getParameter("pickup_date");
    String note          = request.getParameter("note");
    if (receiverName == null || receiverName.isBlank() || receiverPhone == null || receiverPhone.isBlank()) {
      errorMsg = "請填寫完整訂購資料";
    } else if (pickupDate == null || pickupDate.isBlank()) {
      errorMsg = "請選擇取件日期";
    } else {
      try {
        LocalDate chosen = LocalDate.parse(pickupDate);
        if (chosen.isBefore(LocalDate.now().plusDays(3))) errorMsg = "取件日期需至少提前 3 天";
      } catch (Exception e) { errorMsg = "取件日期格式不正確"; }
    }
    if (errorMsg == null) {
      try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
        conn.setAutoCommit(false);
        try {
          String cartSql = "SELECT c.id AS cart_id, c.product_id, c.size_id, c.cream_type_id, c.layer_id,"
                         + " p.base_price, s.extra_price AS size_extra, ct.extra_price AS cream_extra, l.extra_price AS layer_extra"
                         + " FROM cart c JOIN product p ON c.product_id=p.id JOIN size s ON c.size_id=s.id"
                         + " JOIN creamtype ct ON c.cream_type_id=ct.id JOIN layer l ON c.layer_id=l.id"
                         + " WHERE c.member_id=? ORDER BY c.id";
          List<Map<String, Object>> cartRows = new ArrayList<>();
          int totalPrice = 0;
          try (PreparedStatement ps = conn.prepareStatement(cartSql)) {
            ps.setInt(1, memberId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
              Map<String, Object> row = new HashMap<>();
              int unitPrice = rs.getInt("base_price") + rs.getInt("size_extra") + rs.getInt("cream_extra") + rs.getInt("layer_extra");
              row.put("cart_id", rs.getInt("cart_id")); row.put("product_id", rs.getInt("product_id"));
              row.put("size_id", rs.getInt("size_id")); row.put("cream_type_id", rs.getInt("cream_type_id"));
              row.put("layer_id", rs.getInt("layer_id")); row.put("unit_price", unitPrice);
              totalPrice += unitPrice; cartRows.add(row);
            }
          }
          if (cartRows.isEmpty()) { response.sendRedirect("cart.jsp"); return; }
          for (Map<String, Object> row : cartRows) {
            int pid = (int) row.get("product_id");
            try (PreparedStatement ps = conn.prepareStatement("SELECT name, stock FROM Product WHERE id=?")) {
              ps.setInt(1, pid); ResultSet rs = ps.executeQuery();
              if (rs.next() && rs.getInt("stock") <= 0) {
                checkoutSess.setAttribute("flashMessage", "「" + rs.getString("name") + "」庫存不足，請移除後再結帳");
                checkoutSess.setAttribute("flashType", "error");
                response.sendRedirect("cart.jsp"); return;
              }
            }
          }
          totalPrice += 100;
          int orderId;
          try (PreparedStatement ps = conn.prepareStatement(
              "INSERT INTO `order` (member_id, total_price, status, pickup_date, note, created_at) VALUES (?,?,'待確認',?,?,NOW())",
              Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, memberId); ps.setInt(2, totalPrice);
            if (pickupDate != null && !pickupDate.isBlank()) ps.setString(3, pickupDate); else ps.setNull(3, Types.DATE);
            if (note != null && !note.isBlank()) ps.setString(4, note); else ps.setNull(4, Types.VARCHAR);
            ps.executeUpdate(); ResultSet keys = ps.getGeneratedKeys(); keys.next(); orderId = keys.getInt(1);
          }
          String detailSql = "INSERT INTO orderdetail (order_id, product_id, size_id, cream_type_id, layer_id, quantity, unit_price) VALUES (?,?,?,?,?,1,?)";
          for (Map<String, Object> row : cartRows) {
            int detailId;
            try (PreparedStatement ps = conn.prepareStatement(detailSql, Statement.RETURN_GENERATED_KEYS)) {
              ps.setInt(1, orderId); ps.setInt(2, (int)row.get("product_id")); ps.setInt(3, (int)row.get("size_id"));
              ps.setInt(4, (int)row.get("cream_type_id")); ps.setInt(5, (int)row.get("layer_id")); ps.setInt(6, (int)row.get("unit_price"));
              ps.executeUpdate(); ResultSet keys = ps.getGeneratedKeys(); keys.next(); detailId = keys.getInt(1);
            }
            try (PreparedStatement gps = conn.prepareStatement("SELECT filling_id FROM cartfilling WHERE cart_id=?")) {
              gps.setInt(1, (int)row.get("cart_id")); ResultSet fr = gps.executeQuery();
              try (PreparedStatement fps = conn.prepareStatement("INSERT INTO orderdetailfilling (order_detail_id, filling_id) VALUES (?,?)")) {
                boolean hasFills = false;
                while (fr.next()) { fps.setInt(1, detailId); fps.setInt(2, fr.getInt("filling_id")); fps.addBatch(); hasFills = true; }
                if (hasFills) fps.executeBatch();
              }
            }
          }
          for (Map<String, Object> row : cartRows) {
            try (PreparedStatement ps = conn.prepareStatement("UPDATE product SET stock = stock - 1 WHERE id = ? AND stock > 0")) {
              ps.setInt(1, (int)row.get("product_id")); ps.executeUpdate();
            }
          }
          String payStatus = "到店付款".equals(paymentMethod) ? "待付款" : "已付款";
          try (PreparedStatement ps = conn.prepareStatement(
              "INSERT INTO payment (order_id, payment_method, payment_status, created_at) VALUES (?,?,?,NOW())")) {
            ps.setInt(1, orderId); ps.setString(2, paymentMethod); ps.setString(3, payStatus); ps.executeUpdate();
          }
          try (PreparedStatement ps = conn.prepareStatement("DELETE FROM cartfilling WHERE cart_id IN (SELECT id FROM cart WHERE member_id=?)")) {
            ps.setInt(1, memberId); ps.executeUpdate();
          }
          try (PreparedStatement ps = conn.prepareStatement("DELETE FROM cart WHERE member_id=?")) {
            ps.setInt(1, memberId); ps.executeUpdate();
          }
          checkoutSess.setAttribute("cartCount", 0);
          conn.commit();
          response.sendRedirect("order_complete.jsp?orderId=" + orderId);
          return;
        } catch (SQLException e) { conn.rollback(); e.printStackTrace(); errorMsg = "下單失敗，請稍後再試：" + e.getMessage(); }
      } catch (SQLException e) { e.printStackTrace(); errorMsg = "資料庫連線失敗"; }
    }
  }

  // GET 或 POST 有錯誤：載入購物車顯示
  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
    String sql = "SELECT c.id AS cart_id, p.name, p.image_url, p.base_price, p.category_id,"
               + " s.name AS size_name, s.extra_price AS size_extra,"
               + " ct.name AS cream_name, ct.extra_price AS cream_extra,"
               + " l.name AS layer_name, l.extra_price AS layer_extra"
               + " FROM cart c JOIN product p ON c.product_id=p.id JOIN size s ON c.size_id=s.id"
               + " JOIN creamtype ct ON c.cream_type_id=ct.id JOIN layer l ON c.layer_id=l.id"
               + " WHERE c.member_id=? ORDER BY c.id";
    try (PreparedStatement ps = conn.prepareStatement(sql)) {
      ps.setInt(1, memberId); ResultSet rs = ps.executeQuery();
      while (rs.next()) {
        Map<String, Object> item = new HashMap<>();
        int total = rs.getInt("base_price") + rs.getInt("size_extra") + rs.getInt("cream_extra") + rs.getInt("layer_extra");
        item.put("cart_id", rs.getInt("cart_id")); item.put("name", rs.getString("name"));
        item.put("image_url", rs.getString("image_url")); item.put("category_id", rs.getInt("category_id"));
        item.put("size", rs.getString("size_name")); item.put("cream", rs.getString("cream_name"));
        item.put("layer", rs.getString("layer_name")); item.put("price", total);
        StringBuilder sb = new StringBuilder();
        try (PreparedStatement fp = conn.prepareStatement("SELECT f.name FROM cartfilling cf JOIN filling f ON cf.filling_id=f.id WHERE cf.cart_id=?")) {
          fp.setInt(1, rs.getInt("cart_id")); ResultSet fr = fp.executeQuery();
          while (fr.next()) { if (sb.length() > 0) sb.append("、"); sb.append(fr.getString("name")); }
        }
        item.put("fillings", sb.length() > 0 ? sb.toString() : null);
        subtotal += total; cartItems.add(item);
      }
    }
  } catch (SQLException e) { e.printStackTrace(); }
  if (cartItems.isEmpty() && errorMsg == null) { response.sendRedirect("cart.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>結帳 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }
    .container { max-width: 760px; margin: 40px auto; padding: 0 20px 80px; }
    .page-title { font-size: 1.3rem; font-weight: 700; color: #c47a8a; margin-bottom: 28px; }
    .steps { display: flex; align-items: center; margin-bottom: 36px; gap: 12px; }
    .step {
      flex: 1; text-align: center; font-size: 0.85rem;
      padding: 10px 0; text-decoration: none;
      border: 1.5px solid #e8d0d8; border-radius: 20px;
      color: #ccc; position: relative;
    }
    .step.active {
      color: #fff; font-weight: 700;
      background: #e8919e; border-color: #e8919e;
    }
    .step.done {
      color: #c47a8a; border-color: #e8d0d8;
      cursor: pointer; transition: all 0.2s;
    }
    .step.done:hover {
      background: #ffe0e6; border-color: #e8919e; color: #e8919e;
    }
    .step::after {
      content: '›'; position: absolute; right: -10px; top: 50%;
      transform: translateY(-50%); color: #ddd; font-size: 1.2rem;
    }
    .step:last-child::after { display: none; }
    .order-item {
      background: #fff; border: 1px solid #f5e0e6; border-radius: 14px;
      padding: 16px 20px; margin-bottom: 12px;
      display: flex; align-items: center; gap: 16px;
    }
    .order-item img { width: 64px; height: 64px; object-fit: cover; border-radius: 8px; flex-shrink: 0; }
    .order-item .no-img {
      width: 64px; height: 64px; background: #f9eef2; border-radius: 8px;
      display: flex; align-items: center; justify-content: center; font-size: 1.5rem; flex-shrink: 0;
    }
    .order-item .info { flex: 1; }
    .order-item .iname { font-weight: 700; font-size: 0.95rem; margin-bottom: 6px; }
    .order-item .specs { font-size: 0.8rem; color: #a06070; }
    .order-item .iprice { font-weight: 700; color: #e8919e; font-size: 1.05rem; white-space: nowrap; }
    .section-card {
      background: #fff; border: 1px solid #f5e0e6; border-radius: 14px;
      padding: 20px 24px; margin-top: 20px;
    }
    .section-card h3 { font-size: 0.95rem; color: #c47a8a; font-weight: 700; margin-bottom: 16px; }
    .form-row { margin-bottom: 14px; }
    .form-row label { display: block; font-size: 0.85rem; color: #c47a8a; font-weight: 600; margin-bottom: 6px; }
    .form-row input, .form-row textarea, .form-row select {
      width: 100%; padding: 10px 14px; border: 1.5px solid #e8d0d8;
      border-radius: 10px; font-size: 0.92rem; outline: none; color: #3a3a3a; background: #fff;
    }
    .form-row input:focus, .form-row textarea:focus { border-color: #e8919e; }
    .summary-box {
      background: #fff0f4; border-radius: 12px; padding: 16px 20px; margin-top: 16px;
    }
    .summary-row { display: flex; justify-content: space-between; font-size: 0.9rem; color: #888; margin-bottom: 8px; }
    .summary-row.total { border-top: 1.5px solid #f5c0cc; padding-top: 12px; margin-bottom: 0; font-size: 1.1rem; font-weight: 700; color: #3a3a3a; }
    .summary-row.total span:last-child { color: #e8919e; }
    .submit-btn {
      width: 100%; padding: 15px; background: #e8919e; color: #fff;
      border: none; border-radius: 30px; font-size: 1rem; cursor: pointer;
      transition: background 0.2s; margin-top: 20px;
    }
    .submit-btn:hover { background: #d4778a; }
    .back-link { display: block; text-align: center; margin-top: 14px; font-size: 0.88rem; color: #c47a8a; text-decoration: none; }
    .back-link:hover { color: #e8919e; }
    /* 錯誤訊息樣式 */
    .error-msg {
      background: #fff0f0; border: 1px solid #f5c0c0; border-radius: 10px;
      color: #d9534f; font-size: 0.88rem; padding: 12px 16px;
      margin-bottom: 20px; text-align: center;
    }
  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="container">
  <p class="page-title">🛍️ 確認訂單</p>

  <div class="steps">
    <a class="step done" href="cart.jsp">① 購物車</a>
    <div class="step active">② 確認訂單</div>
    <div class="step">③ 付款完成</div>
  </div>

  <% if (errorMsg != null) { %>
    <div class="error-msg">⚠️ <%= errorMsg %></div>
  <% } %>

  <% if (cartItems != null) { for (Map<String, Object> item : cartItems) {
       String img = (String) item.get("image_url");
       String fillings = (String) item.get("fillings");
  %>
  <div class="order-item">
    <% if (img != null) { %>
      <img src="<%= img %>" alt="<%= item.get("name") %>">
    <% } else { %>
      <div class="no-img">🎂</div>
    <% } %>
    <div class="info">
      <p class="iname"><%= item.get("name") %></p>
      <% if ((int) item.get("category_id") != 6) { %>
      <p class="specs">
        尺寸：<%= item.get("size") %>　奶油：<%= item.get("cream") %>　層數：<%= item.get("layer") %>
        <% if (fillings != null) { %>　夾心：<%= fillings %><% } %>
      </p>
      <% } %>
    </div>
    <span class="iprice">NT$ <%= item.get("price") %></span>
  </div>
  <% }} %>

  <div class="section-card">
    <h3>📦 收件資料</h3>
    <form action="checkout.jsp" method="post">

      <div class="form-row">
        <label>訂購人姓名</label>
        <input type="text" name="receiver_name"
               value="<%= session.getAttribute("memberName") != null ? session.getAttribute("memberName") : "" %>"
               readonly style="background:#f9f0f3;cursor:not-allowed;">
      </div>
      <div class="form-row">
        <label>聯絡電話</label>
        <input type="tel" name="receiver_phone"
               value="<%= session.getAttribute("memberPhone") != null ? session.getAttribute("memberPhone") : "" %>"
               readonly style="background:#f9f0f3;cursor:not-allowed;">
      </div>
      <div class="form-row">
        <label>付款方式</label>
        <select name="payment_method">
          <%-- value 直接對應資料庫 payment_method enum 定義 --%>
          <option value="信用卡">信用卡</option>
          <option value="ATM轉帳">ATM 轉帳</option>
          <option value="到店付款">到店付款</option>
        </select>
      </div>
      <div class="form-row">
        <label>取件日期（需提前至少 3 天預訂）</label>
        <input type="date" name="pickup_date" id="pickup_date" required>
      </div>
      <script>
        (function(){
          var d = new Date();
          d.setDate(d.getDate() + 3);
          var min = d.toISOString().split('T')[0];
          document.getElementById('pickup_date').setAttribute('min', min);
        })();
      </script>
      <div class="form-row">
        <label>備註（選填）</label>
        <textarea name="note" rows="2" placeholder="有特殊需求請在此說明"></textarea>
      </div>

      <div class="summary-box">
        <div class="summary-row"><span>商品小計</span><span>NT$ <%= subtotal %></span></div>
        <div class="summary-row"><span>包裝費</span><span>NT$ 100</span></div>
        <div class="summary-row total"><span>應付總額</span><span>NT$ <%= subtotal + 100 %></span></div>
      </div>

      <button type="submit" class="submit-btn">確認下單</button>
    </form>
  </div>

  <a class="back-link" href="cart.jsp">← 返回購物車</a>
</div>

</body>
</html>
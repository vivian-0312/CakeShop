<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  HttpSession cartSess = request.getSession(false);
  if (cartSess == null || cartSess.getAttribute("memberId") == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  int memberId = (int) cartSess.getAttribute("memberId");

  if ("POST".equals(request.getMethod())) {
    String cartAction = request.getParameter("action");
    if ("remove".equals(cartAction)) {
      int cartId = Integer.parseInt(request.getParameter("cart_id"));
      try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
        try (PreparedStatement ps = conn.prepareStatement("DELETE FROM CartFilling WHERE cart_id = ?")) {
          ps.setInt(1, cartId); ps.executeUpdate();
        }
        try (PreparedStatement ps = conn.prepareStatement("DELETE FROM Cart WHERE id = ? AND member_id = ?")) {
          ps.setInt(1, cartId); ps.setInt(2, memberId); ps.executeUpdate();
        }
        try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM cart WHERE member_id = ?")) {
          ps.setInt(1, memberId);
          ResultSet rs = ps.executeQuery();
          if (rs.next()) cartSess.setAttribute("cartCount", rs.getInt(1));
        }
      } catch (SQLException e) { e.printStackTrace(); }
      response.sendRedirect("cart.jsp");
      return;
    } else {
      // 加入購物車
      int productId = Integer.parseInt(request.getParameter("product_id"));
      String sizeParam  = request.getParameter("size_id");
      String creamParam = request.getParameter("cream_type_id");
      String layerParam = request.getParameter("layer_id");
      int sizeId  = (sizeParam  != null && !sizeParam.isEmpty())  ? Integer.parseInt(sizeParam)  : 1;
      int creamId = (creamParam != null && !creamParam.isEmpty()) ? Integer.parseInt(creamParam) : 1;
      int layerId = (layerParam != null && !layerParam.isEmpty()) ? Integer.parseInt(layerParam) : 1;
      String[] fillingIds = request.getParameterValues("filling_ids");
      try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
        try (PreparedStatement ps = conn.prepareStatement("SELECT stock FROM Product WHERE id=?")) {
          ps.setInt(1, productId);
          ResultSet rs = ps.executeQuery();
          if (rs.next() && rs.getInt("stock") <= 0) {
            cartSess.setAttribute("flashMessage", "此商品已售完，無法加入購物車");
            cartSess.setAttribute("flashType", "error");
            response.sendRedirect("product.jsp?id=" + productId);
            return;
          }
        }
        String insertSql = "INSERT INTO Cart (member_id, product_id, size_id, cream_type_id, layer_id) VALUES (?,?,?,?,?)";
        try (PreparedStatement ps = conn.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
          ps.setInt(1, memberId); ps.setInt(2, productId); ps.setInt(3, sizeId);
          ps.setInt(4, creamId); ps.setInt(5, layerId);
          ps.executeUpdate();
          if (fillingIds != null) {
            ResultSet keys = ps.getGeneratedKeys();
            if (keys.next()) {
              int newCartId = keys.getInt(1);
              try (PreparedStatement fps = conn.prepareStatement(
                  "INSERT INTO CartFilling (cart_id, filling_id) VALUES (?, ?)")) {
                for (String fid : fillingIds) {
                  fps.setInt(1, newCartId); fps.setInt(2, Integer.parseInt(fid)); fps.addBatch();
                }
                fps.executeBatch();
              }
            }
          }
        }
        try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM cart WHERE member_id = ?")) {
          ps.setInt(1, memberId);
          ResultSet rs = ps.executeQuery();
          if (rs.next()) cartSess.setAttribute("cartCount", rs.getInt(1));
        }
      } catch (SQLException e) { e.printStackTrace(); }
      cartSess.setAttribute("flashMessage", "已加入購物車！");
      response.sendRedirect("home.jsp");
      return;
    }
  }

  // GET：讀取購物車清單
  List<Map<String, Object>> cartItems = new ArrayList<>();
  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
    String sql = "SELECT c.id AS cart_id, p.name, p.base_price, p.image_url, p.category_id,"
               + " s.name AS size_name, s.extra_price AS size_extra,"
               + " ct.name AS cream_name, ct.extra_price AS cream_extra,"
               + " l.name AS layer_name, l.extra_price AS layer_extra"
               + " FROM Cart c"
               + " JOIN Product p  ON c.product_id = p.id"
               + " JOIN Size s     ON c.size_id = s.id"
               + " JOIN CreamType ct ON c.cream_type_id = ct.id"
               + " JOIN Layer l    ON c.layer_id = l.id"
               + " WHERE c.member_id = ? ORDER BY c.id";
    try (PreparedStatement ps = conn.prepareStatement(sql)) {
      ps.setInt(1, memberId);
      ResultSet rs = ps.executeQuery();
      while (rs.next()) {
        Map<String, Object> item = new HashMap<>();
        int cId = rs.getInt("cart_id");
        int total = rs.getInt("base_price") + rs.getInt("size_extra")
                  + rs.getInt("cream_extra") + rs.getInt("layer_extra");
        item.put("cart_id",     cId);
        item.put("name",        rs.getString("name"));
        item.put("image_url",   rs.getString("image_url"));
        item.put("category_id", rs.getInt("category_id"));
        item.put("size",        rs.getString("size_name"));
        item.put("cream",       rs.getString("cream_name"));
        item.put("layer",       rs.getString("layer_name"));
        item.put("price",       total);
        StringBuilder fillSb = new StringBuilder();
        String fillSql = "SELECT f.name FROM CartFilling cf JOIN Filling f ON cf.filling_id = f.id WHERE cf.cart_id = ?";
        try (PreparedStatement fps = conn.prepareStatement(fillSql)) {
          fps.setInt(1, cId);
          ResultSet frs = fps.executeQuery();
          while (frs.next()) {
            if (fillSb.length() > 0) fillSb.append("、");
            fillSb.append(frs.getString("name"));
          }
        }
        item.put("fillings", fillSb.length() > 0 ? fillSb.toString() : null);
        cartItems.add(item);
      }
    }
    try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM cart WHERE member_id = ?")) {
      ps.setInt(1, memberId);
      ResultSet rs = ps.executeQuery();
      if (rs.next()) cartSess.setAttribute("cartCount", rs.getInt(1));
    }
  } catch (SQLException e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>購物車 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }

    .container { max-width: 720px; margin: 40px auto; padding: 0 20px 60px; }
    .page-title { font-size: 1.3rem; font-weight: 700; color: #c47a8a; margin-bottom: 24px; }

    /* 商品卡片 */
    .cart-card {
      background: #ffffff;
      border: 1px solid #f5e0e6;
      border-radius: 16px;
      padding: 20px 24px;
      margin-bottom: 16px;
      display: flex;
      justify-content: space-between;
      align-items: flex-start;
      gap: 16px;
    }
    .cart-card .info { flex: 1; }
    .cart-card .product-name { font-size: 1.05rem; font-weight: 700; color: #3a3a3a; margin-bottom: 10px; }

    /* 規格標籤：每個獨立一行 */
    .cart-card .specs { display: flex; flex-direction: column; gap: 5px; }
    .cart-card .spec-item {
      font-size: 0.82rem;
      color: #a06070;
      background: #fff0f4;
      border-radius: 8px;
      padding: 3px 10px;
      display: inline-block;
      width: fit-content;
    }

    /* 右側價格＋移除 */
    .cart-card .right {
      display: flex;
      flex-direction: column;
      align-items: flex-end;
      gap: 12px;
      min-width: 90px;
    }
    .cart-card .price { font-size: 1.2rem; font-weight: 700; color: #e8919e; }
    .remove-btn {
      background: none;
      border: 1px solid #e8b4bf;
      color: #c47a8a;
      border-radius: 20px;
      padding: 4px 14px;
      font-size: 0.8rem;
      cursor: pointer;
      transition: all 0.2s;
    }
    .remove-btn:hover { background: #ffe0e6; border-color: #e8919e; }

    /* 小計區塊 */
    .summary-box {
      background: #ffffff;
      border: 1px solid #f5e0e6;
      border-radius: 16px;
      padding: 20px 24px;
      margin-top: 8px;
    }
    .summary-row {
      display: flex;
      justify-content: space-between;
      font-size: 0.92rem;
      color: #888;
      margin-bottom: 12px;
    }
    .summary-row.total {
      border-top: 1.5px solid #f5e0e6;
      padding-top: 14px;
      margin-bottom: 0;
      font-size: 1.1rem;
      font-weight: 700;
      color: #3a3a3a;
    }
    .summary-row.total span:last-child { color: #e8919e; }

    /* 結帳按鈕 */
    .checkout-btn {
      width: 100%;
      padding: 14px;
      background: #e8919e;
      color: white;
      border: none;
      border-radius: 30px;
      font-size: 1rem;
      cursor: pointer;
      transition: background 0.2s;
      margin-top: 16px;
    }
    .checkout-btn:hover { background: #d4778a; }

    .continue-shopping {
      display: block;
      text-align: center;
      margin-top: 14px;
      font-size: 0.88rem;
      color: #c47a8a;
      text-decoration: none;
    }
    .continue-shopping:hover { color: #e8919e; }

    /* 空購物車 */
    .empty-cart { text-align: center; padding: 60px 20px; }
    .empty-cart .empty-icon { font-size: 3.5rem; display: block; margin-bottom: 16px; }
    .empty-cart p { color: #bbb; font-size: 0.95rem; margin-bottom: 24px; }
    .empty-cart a {
      display: inline-block;
      padding: 10px 28px;
      background: #e8919e;
      color: white;
      border-radius: 30px;
      text-decoration: none;
      font-size: 0.95rem;
      transition: background 0.2s;
    }
    .empty-cart a:hover { background: #d4778a; }
  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="container">
  <p class="page-title">🛒 購物車</p>

  <% if (cartItems == null || cartItems.isEmpty()) { %>

    <!-- 空購物車 -->
    <div class="empty-cart">
      <span class="empty-icon">🎂</span>
      <p>購物車還是空的，快去挑選你喜歡的蛋糕吧！</p>
      <a href="products.jsp">前往選購</a>
    </div>

  <% } else { %>

    <%
      int subtotal = 0;
      for (Map<String, Object> item : cartItems) {
        int price = (int) item.get("price");
        subtotal += price;
        String fillings = (String) item.get("fillings");
    %>
    <div class="cart-card">
      <%-- 商品縮圖 --%>
      <% String cartImg = (String) item.get("image_url"); %>
      <% if (cartImg != null) { %>
        <img src="<%= cartImg %>" style="width:80px;height:80px;object-fit:cover;border-radius:10px;flex-shrink:0;">
      <% } %>
      <div class="info">
        <p class="product-name"><%= item.get("name") %></p>
        <div class="specs">
          <% if ((int) item.get("category_id") != 6) { %>
            <span class="spec-item">尺寸：<%= item.get("size") %></span>
            <span class="spec-item">奶油：<%= item.get("cream") %></span>
            <span class="spec-item">層數：<%= item.get("layer") %></span>
            <% if (fillings != null) { %>
              <span class="spec-item">夾心：<%= fillings %></span>
            <% } %>
          <% } %>
        </div>
      </div>
      <div class="right">
        <span class="price">NT$ <%= price %></span>
        <form action="cart.jsp" method="post">
          <input type="hidden" name="action" value="remove">
          <input type="hidden" name="cart_id" value="<%= item.get("cart_id") %>">
          <button type="submit" class="remove-btn">移除</button>
        </form>
      </div>
    </div>
    <% } %>

    <!-- 小計 -->
    <div class="summary-box">
      <div class="summary-row">
        <span>商品小計</span>
        <span>NT$ <%= subtotal %></span>
      </div>
      <div class="summary-row">
        <span>包裝費</span>
        <span>NT$ 100</span>
      </div>
      <div class="summary-row total">
        <span>合計</span>
        <span>NT$ <%= subtotal + 100 %></span>
      </div>
       <button class="checkout-btn" onclick="location.href='checkout.jsp'">前往結帳</button>
    </div>

    <a class="continue-shopping" href="products.jsp">← 繼續選購</a>

  <% } %>
</div>

</body>
</html>
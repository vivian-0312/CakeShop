<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  String idStr = request.getParameter("id");
  if (idStr == null) { response.sendRedirect("products.jsp"); return; }

  Map<String, Object> product  = null;
  List<Map<String, Object>> sizes    = new ArrayList<>();
  List<Map<String, Object>> creams   = new ArrayList<>();
  List<Map<String, Object>> layers   = new ArrayList<>();
  List<Map<String, Object>> fillings = new ArrayList<>();

  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
    try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM Product WHERE id=?")) {
      ps.setInt(1, Integer.parseInt(idStr));
      ResultSet rs = ps.executeQuery();
      if (rs.next()) {
        product = new HashMap<>();
        product.put("id",          rs.getInt("id"));
        product.put("name",        rs.getString("name"));
        product.put("base_price",  rs.getInt("base_price"));
        product.put("has_filling", rs.getInt("has_filling"));
        product.put("category_id", rs.getInt("category_id"));
        product.put("stock",       rs.getInt("stock"));
      }
    }
    if (product == null) { response.sendRedirect("products.jsp"); return; }

    try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM Size ORDER BY id");
         ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String, Object> m = new HashMap<>();
        m.put("id", rs.getInt("id")); m.put("name", rs.getString("name")); m.put("extra_price", rs.getInt("extra_price"));
        sizes.add(m);
      }
    }
    try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM CreamType ORDER BY id");
         ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String, Object> m = new HashMap<>();
        m.put("id", rs.getInt("id")); m.put("name", rs.getString("name")); m.put("extra_price", rs.getInt("extra_price"));
        creams.add(m);
      }
    }
    try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM Layer ORDER BY id");
         ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String, Object> m = new HashMap<>();
        m.put("id", rs.getInt("id")); m.put("name", rs.getString("name")); m.put("extra_price", rs.getInt("extra_price"));
        layers.add(m);
      }
    }
    try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM Filling ORDER BY id");
         ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String, Object> m = new HashMap<>();
        m.put("id", rs.getInt("id")); m.put("name", rs.getString("name"));
        fillings.add(m);
      }
    }
  } catch (SQLException e) {
    e.printStackTrace();
  }

  int hasFilling   = (int) product.get("has_filling");
  int basePrice    = (int) product.get("base_price");
  int categoryId   = (int) product.get("category_id");
  int productStock = product.get("stock") != null ? (int) product.get("stock") : 0;
  boolean isAccessory = (categoryId == 6);
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>商品詳細 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }

	/* header 樣式已移至 header.jsp */

    .container { max-width: 700px; margin: 40px auto; padding: 0 20px 60px; }

    .product-name { font-size: 1.4rem; font-weight: bold; color: #3a3a3a; margin-bottom: 8px; }
    .base-price { color: #aaa; font-size: 0.95rem; margin-bottom: 28px; }

    .section { margin-bottom: 24px; }
    .section label { display: block; font-size: 0.9rem; color: #c47a8a; font-weight: 600; margin-bottom: 10px; }

    .btn-group { display: flex; gap: 10px; flex-wrap: wrap; }

    /* 單選按鈕：白底 + 粉框 → 選中變深粉底白字 */
    .opt-btn {
      padding: 8px 20px;
      border-radius: 20px;
      border: 1.5px solid #ddd;
      background: #ffffff;
      color: #888;
      cursor: pointer;
      font-size: 0.88rem;
      transition: all 0.15s;
    }
    .opt-btn:hover { border-color: #e8919e; color: #e8919e; }
    .opt-btn.active { background: #e8919e; color: #ffffff; border-color: #e8919e; font-weight: 600; }

    /* 夾心多選按鈕：同樣風格 */
    .filling-btn {
      padding: 8px 20px;
      border-radius: 20px;
      border: 1.5px solid #ddd;
      background: #ffffff;
      color: #888;
      cursor: pointer;
      font-size: 0.88rem;
      transition: all 0.15s;
    }
    .filling-btn:hover { border-color: #e8919e; color: #e8919e; }
    .filling-btn.active { background: #e8919e; color: #ffffff; border-color: #e8919e; font-weight: 600; }

    .total-box {
      background: #fff0f4;
      border-radius: 16px;
      padding: 20px 24px;
      margin: 32px 0 24px;
      display: flex; align-items: center; justify-content: space-between;
    }
    .total-box span { color: #a06070; font-size: 0.95rem; }
    .total-price { font-size: 1.5rem; font-weight: bold; color: #e8919e; }

    .add-btn {
      width: 100%;
      padding: 14px;
      background: #e8919e;
      color: white;
      border: none;
      border-radius: 30px;
      font-size: 1rem;
      cursor: pointer;
      transition: background 0.2s;
    }
    .add-btn:hover { background: #d4778a; }
    .notice { font-size: 0.8rem; color: #aaa; text-align: center; margin-top: 12px; }

  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="container">
  <p class="product-name"><%= product.get("name") %></p>
  <p class="base-price">售價 NT$ <%= basePrice %></p>

  <form id="cartForm" action="cart.jsp" method="post">
    <input type="hidden" name="product_id" value="<%= product.get("id") %>">

    <% if (!isAccessory) { %>

    <!-- 尺寸（單選） -->
    <div class="section">
      <label>尺寸選擇</label>
      <div class="btn-group">
        <% for (Map<String, Object> s : sizes) {
             int ep = (int) s.get("extra_price");
             String lbl = s.get("name") + (ep > 0 ? " (+" + ep + ")" : "");
        %>
          <button type="button" class="opt-btn" data-group="size" data-id="<%= s.get("id") %>" data-price="<%= ep %>"><%= lbl %></button>
        <% } %>
      </div>
      <input type="hidden" name="size_id" id="size_id">
    </div>

    <!-- 奶油（單選） -->
    <div class="section">
      <label>奶油種類</label>
      <div class="btn-group">
        <% for (Map<String, Object> c : creams) {
             int ep = (int) c.get("extra_price");
             String lbl = c.get("name") + (ep > 0 ? " (+" + ep + ")" : "");
        %>
          <button type="button" class="opt-btn" data-group="cream" data-id="<%= c.get("id") %>" data-price="<%= ep %>"><%= lbl %></button>
        <% } %>
      </div>
      <input type="hidden" name="cream_type_id" id="cream_id">
    </div>

    <!-- 層數（單選） -->
    <div class="section">
      <label>層數選擇</label>
      <div class="btn-group">
        <% for (Map<String, Object> l : layers) {
             int ep = (int) l.get("extra_price");
             String lbl = l.get("name") + (ep > 0 ? " (+" + ep + ")" : "");
        %>
          <button type="button" class="opt-btn" data-group="layer" data-id="<%= l.get("id") %>" data-price="<%= ep %>"><%= lbl %></button>
        <% } %>
      </div>
      <input type="hidden" name="layer_id" id="layer_id">
    </div>

    <% if (hasFilling == 1) { %>
    <!-- 夾心（可複選） -->
    <div class="section">
      <label>夾心選擇（請選 2 種）</label>
      <div class="btn-group">
        <% for (Map<String, Object> f : fillings) { %>
          <button type="button" class="filling-btn" data-id="<%= f.get("id") %>"><%= f.get("name") %></button>
        <% } %>
      </div>
      <div id="fillingInputs"></div>
    </div>
    <% } %>

    <!-- 總價 -->
    <div class="total-box">
      <span>目前總價</span>
      <span class="total-price">NT$ <span id="totalPrice"><%= basePrice %></span></span>
    </div>

    <% } else { %>
    <!-- 氛圍配件：直接加購，不顯示選項 -->
    <div class="total-box">
      <span>售價</span>
      <span class="total-price">NT$ <%= basePrice %></span>
    </div>
    <% } %>

    <% if (productStock <= 5 && productStock > 0) { %>
      <p style="color:#e8919e;font-size:0.88rem;margin-bottom:8px;">⚠️ 僅剩 <%= productStock %> 件，請把握機會！</p>
    <% } else if (productStock == 0) { %>
      <p style="color:#bbb;font-size:0.88rem;margin-bottom:8px;">此商品目前已售完</p>
    <% } %>
    <button type="submit" class="add-btn" <%= productStock == 0 ? "disabled style='opacity:0.5;cursor:not-allowed;'" : "" %>>
      <%= productStock == 0 ? "已售完" : "加入購物車" %>
    </button>
    <p class="notice">請先登入會員才能加入購物車</p>
  </form>
</div>

<script>
  const basePrice = <%= basePrice %>;
  const extra = { size: 0, cream: 0, layer: 0 };

  document.querySelectorAll('.opt-btn').forEach(btn => {
    btn.addEventListener('click', function() {
      const group = this.dataset.group;
      document.querySelectorAll('.opt-btn[data-group="' + group + '"]').forEach(b => b.classList.remove('active'));
      this.classList.add('active');
      extra[group] = parseInt(this.dataset.price);
      document.getElementById(group + '_id').value = this.dataset.id;
      updateTotal();
    });
  });

  document.querySelectorAll('.filling-btn').forEach(btn => {
    btn.addEventListener('click', function() {
      const selected = document.querySelectorAll('.filling-btn.active');
      if (this.classList.contains('active')) {
        this.classList.remove('active');
      } else if (selected.length < 2) {
        this.classList.add('active');
      }
    });
  });

  document.getElementById('cartForm').addEventListener('submit', function(e) {
    const container = document.getElementById('fillingInputs');
    if (container) {
      const selected = document.querySelectorAll('.filling-btn.active');
      if (selected.length !== 2) {
        e.preventDefault();
        alert('請選擇 2 種夾心');
        return;
      }
      container.innerHTML = '';
      selected.forEach(btn => {
        const inp = document.createElement('input');
        inp.type = 'hidden'; inp.name = 'filling_ids'; inp.value = btn.dataset.id;
        container.appendChild(inp);
      });
    }
  });

  function updateTotal() {
    const total = basePrice + extra.size + extra.cream + extra.layer;
    document.getElementById('totalPrice').textContent = total;
  }

  // 預設選第一個
  const firstSize  = document.querySelector('.opt-btn[data-group="size"]');
  const firstCream = document.querySelector('.opt-btn[data-group="cream"]');
  const firstLayer = document.querySelector('.opt-btn[data-group="layer"]');
  if (firstSize)  firstSize.click();
  if (firstCream) firstCream.click();
  if (firstLayer) firstLayer.click();
</script>

</body>
</html>
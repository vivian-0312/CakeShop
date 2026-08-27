<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  List<Map<String, Object>> featured   = new ArrayList<>();
  List<Map<String, Object>> categories = new ArrayList<>();
  int visitCount = 0;
  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
    try (PreparedStatement ps = conn.prepareStatement(
        "UPDATE site_counter SET count = count + 1 WHERE id = 1")) {
      ps.executeUpdate();
    }
    try (PreparedStatement ps = conn.prepareStatement(
        "SELECT count FROM site_counter WHERE id = 1");
         ResultSet rs = ps.executeQuery()) {
      if (rs.next()) visitCount = rs.getInt("count");
    }
    try (PreparedStatement ps = conn.prepareStatement("SELECT * FROM Category ORDER BY id");
         ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String, Object> cat = new HashMap<>();
        cat.put("category_id", rs.getInt("id"));
        cat.put("name", rs.getString("name"));
        categories.add(cat);
      }
    }
    try (PreparedStatement ps = conn.prepareStatement(
        "SELECT * FROM Product WHERE featured = 1 ORDER BY id");
         ResultSet rs = ps.executeQuery()) {
      while (rs.next()) {
        Map<String, Object> p = new HashMap<>();
        p.put("product_id", rs.getInt("id"));
        p.put("name", rs.getString("name"));
        p.put("base_price", rs.getInt("base_price"));
        p.put("image_url", rs.getString("image_url"));
        featured.add(p);
      }
    }
  } catch (SQLException e) {
    e.printStackTrace();
  }
  int featuredCount = featured.size();
  boolean _isLoggedIn = (session.getAttribute("memberId") != null);
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }

    /* Hero */
    .hero {
      background: linear-gradient(135deg, #fff0f4 0%, #ffe4ec 60%, #ffd6e5 100%);
      padding: 60px 40px 50px; text-align: center;
    }
    .hero h2 { font-size: 2rem; color: #c47a8a; margin-bottom: 12px; }
    .hero p { color: #a06070; font-size: 1rem; margin-bottom: 32px; }
    .hero a {
      display: inline-block; padding: 12px 32px;
      background: #e8919e; color: white; border-radius: 30px;
      text-decoration: none; font-size: 1rem;
    }
    .hero a:hover { background: #d4778a; }

    /* Hero 輪播 */
    .hero-carousel {
      position: relative; max-width: 520px; margin: 0 auto 32px;
    }
    .hero-slide {
      display: none; animation: fadeIn 0.7s ease;
      background: white; border-radius: 20px;
      overflow: hidden; box-shadow: 0 8px 32px rgba(200,120,140,0.18);
    }
    .hero-slide.active { display: block; }
    @keyframes fadeIn { from { opacity: 0; transform: scale(0.97); } to { opacity: 1; transform: scale(1); } }
    .hero-slide img {
      width: 100%; height: 280px; object-fit: cover; display: block;
    }
    .hero-slide .no-img {
      width: 100%; height: 280px; background: #f9eef2;
      display: flex; align-items: center; justify-content: center; font-size: 4rem;
    }
    .hero-slide-info {
      padding: 18px 24px; display: flex; align-items: center;
      justify-content: space-between;
    }
    .hero-slide-info .sname { font-size: 1.1rem; font-weight: 700; color: #3a3a3a; }
    .hero-slide-info .sprice { font-size: 1.2rem; font-weight: bold; color: #e8919e; }
    .hero-slide-info a {
      display: inline-block; padding: 6px 18px;
      background: #f9e0e6; color: #c47a8a;
      border-radius: 20px; text-decoration: none; font-size: 0.85rem;
      transition: all 0.2s; white-space: nowrap;
    }
    .hero-slide-info a:hover { background: #e8919e; color: white; }

    /* 點點 */
    .hero-dots {
      display: flex; justify-content: center; gap: 8px; margin-top: 14px;
    }
    .hero-dot {
      width: 8px; height: 8px; border-radius: 50%;
      background: #e8b4bf; cursor: pointer; transition: all 0.3s;
    }
    .hero-dot.active { background: #e8919e; width: 22px; border-radius: 4px; }

    /* 分類 */
    .section { padding: 40px 40px 0; }
    .section h3 { font-size: 1.1rem; color: #c47a8a; margin-bottom: 16px; font-weight: 600; }
    .category-grid { display: flex; gap: 12px; flex-wrap: wrap; }
    .category-grid a {
      padding: 8px 20px; border-radius: 20px;
      border: 1.5px solid #e8b4bf; color: #c47a8a;
      text-decoration: none; font-size: 0.9rem; background: #fff; transition: all 0.2s;
    }
    .category-grid a:hover { background: #e8919e; color: white; border-color: #e8919e; }

  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="hero">
  <h2>每一口都是幸福的味道</h2>
  <p>精選手作蛋糕，為你的每個特別時刻增添甜蜜</p>

  <% if (featuredCount > 0) { %>
  <div class="hero-carousel">
    <% int hIdx = 0; for (Map<String, Object> p : featured) { %>
      <div class="hero-slide <%= hIdx == 0 ? "active" : "" %>" id="heroSlide<%= hIdx %>">
        <% String hImg = (String) p.get("image_url"); %>
        <% if (hImg != null && !hImg.isEmpty()) { %>
          <img src="<%= hImg %>" alt="<%= p.get("name") %>">
        <% } else { %>
          <div class="no-img">🎂</div>
        <% } %>
        <div class="hero-slide-info">
          <div>
            <div class="sname"><%= p.get("name") %></div>
            <div class="sprice">NT$ <%= p.get("base_price") %> 起</div>
          </div>
          <a href="<%= _isLoggedIn ? "product.jsp?id=" + p.get("product_id") : "login.jsp" %>">馬上選購</a>
        </div>
      </div>
    <% hIdx++; } %>
    <div class="hero-dots" id="heroDots"></div>
  </div>
  <% } %>

  <a href="<%= _isLoggedIn ? "products.jsp" : "login.jsp" %>">立即選購</a>
</div>

<div class="section">
  <h3>商品分類</h3>
  <div class="category-grid">
    <% if (categories != null) { for (Map<String, Object> cat : categories) { %>
      <a href="products.jsp?category=<%= cat.get("category_id") %>"><%= cat.get("name") %></a>
    <% }} %>
  </div>
</div>


<% if (featuredCount > 0) { %>
<script>
(function() {
  const total   = <%= featuredCount %>;
  const dotsWrap = document.getElementById('heroDots');
  let current   = 0;
  let timer;

  // 建點點
  for (let i = 0; i < total; i++) {
    const d = document.createElement('div');
    d.className = 'hero-dot' + (i === 0 ? ' active' : '');
    d.addEventListener('click', () => { clearInterval(timer); goTo(i); startAuto(); });
    dotsWrap.appendChild(d);
  }

  function goTo(idx) {
    document.getElementById('heroSlide' + current).classList.remove('active');
    dotsWrap.children[current].classList.remove('active');
    current = (idx + total) % total;
    document.getElementById('heroSlide' + current).classList.add('active');
    dotsWrap.children[current].classList.add('active');
  }

  function startAuto() {
    timer = setInterval(() => goTo(current + 1), 5000);
  }

  startAuto();
})();
</script>
<% } %>

<%-- 組員介紹連結 --%>
<div style="text-align:center; padding: 32px 0 0;">
  <a href="team.jsp" style="display:inline-block; padding:12px 32px; background:#fff; border:1.5px solid #f5c0cc; color:#c47a8a; border-radius:30px; text-decoration:none; font-size:0.92rem; transition:all 0.2s;"
     onmouseover="this.style.background='#e8919e';this.style.color='#fff';this.style.borderColor='#e8919e';"
     onmouseout="this.style.background='#fff';this.style.color='#c47a8a';this.style.borderColor='#f5c0cc';">
    ✨ 認識我們的團隊
  </a>
</div>

<%-- 網頁計數器 --%>
<% if (visitCount > 0) { %>
<div style="text-align:center; padding: 20px 0 36px; color:#c9a0ac; font-size:0.85rem; letter-spacing:0.03em;">
  本站累計瀏覽次數：<strong style="color:#e8919e;"><%= visitCount %></strong> 次
</div>
<% } %>

</body>
</html>

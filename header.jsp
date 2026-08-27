<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
  /* 共用導覽列組件 */
  String _headerMemberName = (String) session.getAttribute("memberName");
  Integer _headerCartCount = (Integer) session.getAttribute("cartCount");
  int _headerCartNum = (_headerCartCount != null) ? _headerCartCount : 0;
%>
<style>
  /* 導覽列共用樣式 */
  header {
    background: #ffffff;
    border-bottom: 1px solid #f5d0da;
    padding: 16px 40px;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .logo {
    display: flex;
    align-items: center;
    gap: 10px;
    text-decoration: none;
    color: #c47a8a;
    font-size: 1.3rem;
    font-weight: bold;
  }
  header nav {
    display: flex;
    align-items: center;
  }
  header nav a {
    color: #c47a8a;
    text-decoration: none;
    margin-left: 24px;
    font-size: 0.95rem;
  }
  header nav a:hover {
    color: #e8919e;
  }
  
  /* 會員選單：移除頭像圖示，只留名稱 + 修正 hover 空隙 */
  .member-menu {
    position: relative;
    display: inline-block;
    margin-left: 24px;
  }
  .member-avatar {
    display: inline-flex;
    align-items: center;
    padding: 6px 14px;
    background: #fff;
    border: 1.5px solid #e8b4bf;
    border-radius: 10px;
    color: #c47a8a;
    font-size: 0.9rem;
    cursor: pointer;
    font-weight: 600;
    transition: all 0.2s;
  }
  .member-avatar:hover {
    background: #fff0f4;
    border-color: #e8919e;
  }
  .member-dropdown {
    display: none;
    position: absolute;
    right: 0;
    top: 100%;
    padding-top: 8px;
    background: transparent;
    min-width: 140px;
    z-index: 100;
  }
  .member-dropdown-inner {
    background: #fff;
    border: 1.5px solid #f5d0da;
    border-radius: 12px;
    box-shadow: 0 8px 24px rgba(200,120,140,0.12);
    overflow: hidden;
  }
  .member-dropdown a {
    display: block;
    padding: 10px 16px;
    color: #c47a8a;
    text-decoration: none;
    font-size: 0.88rem;
    margin-left: 0;
    transition: background 0.15s;
  }
  .member-dropdown a:hover {
    background: #fff0f4;
    color: #e8919e;
  }
  .member-menu:hover .member-dropdown {
    display: block;
  }
</style>

<header>
  <a class="logo" href="home.jsp">🎂 手作蛋糕</a>
  <nav>
    <a href="products.jsp">全部商品</a>
    <a href="comment.jsp">留言板</a>
    <a href="team.jsp">組員介紹</a>
    <a href="admin_login.jsp">管理員入口</a>
    <% if (_headerMemberName != null) { %>
      <a href="cart.jsp" style="position:relative">
        購物車
        <% if (_headerCartNum > 0) { %>
          <span style="position:absolute;top:-8px;right:-14px;background:#e8919e;color:#fff;border-radius:50%;font-size:0.7rem;padding:1px 5px;"><%= _headerCartNum %></span>
        <% } %>
      </a>
      <%-- 登入後顯示訂單紀錄連結 --%>
      <a href="order_history.jsp">訂單紀錄</a>
      <div class="member-menu">
        <div class="member-avatar"><%= _headerMemberName %></div>
        <div class="member-dropdown">
          <div class="member-dropdown-inner">
            <a href="member_profile.jsp">修改會員資料</a>
            <a href="logout.jsp">登出</a>
          </div>
        </div>
      </div>
    <% } else { %>
      <a href="cart.jsp">購物車</a>
      <a href="login.jsp">登入</a>
    <% } %>
  </nav>
</header>
<%-- Flash Toast 顯示 --%>
<%
  String _flash     = (String) session.getAttribute("flashMessage");
  String _flashType = (String) session.getAttribute("flashType");
  if (_flash != null) {
    session.removeAttribute("flashMessage");
    session.removeAttribute("flashType");
  }
%>

<% if (_flash != null) { %>
<style>
  .toast {
    position: fixed;
    bottom: 32px;
    left: 50%;
    transform: translateX(-50%) translateY(20px);
    padding: 14px 28px;
    border-radius: 30px;
    font-size: 0.95rem;
    font-weight: 600;
    box-shadow: 0 6px 24px rgba(0,0,0,0.12);
    z-index: 9999;
    opacity: 0;
    transition: opacity 0.35s ease, transform 0.35s ease;
    white-space: nowrap;
  }
  .toast.success { background: #e6f9ec; color: #2e7d32; border: 1px solid #b2dfdb; }
  .toast.error   { background: #fff0f0; color: #c62828; border: 1px solid #ffcdd2; }
  .toast.show    { opacity: 1; transform: translateX(-50%) translateY(0); }
</style>
<div id="toast" class="toast <%= "error".equals(_flashType) ? "error" : "success" %>">
  <%= _flash %>
</div>
<script>
  const toast = document.getElementById('toast');
  requestAnimationFrame(() => toast.classList.add('show'));
  setTimeout(() => {
    toast.classList.remove('show');
    toast.addEventListener('transitionend', () => toast.remove());
  }, 3000);
</script>
<% } %>

<%-- Cookie 同意橫幅 --%>
<style>
  .cookie-banner {
    position: fixed;
    bottom: 0; left: 0; right: 0;
    background: #fff;
    border-top: 1.5px solid #f5d0da;
    padding: 14px 40px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    box-shadow: 0 -4px 20px rgba(200,120,140,0.10);
    z-index: 9990;
    font-size: 0.87rem;
    color: #666;
    gap: 20px;
  }
  .cookie-banner a { color: #e8919e; text-decoration: underline; }
  .cookie-accept-btn {
    background: #e8919e;
    color: #fff;
    border: none;
    padding: 8px 22px;
    border-radius: 20px;
    cursor: pointer;
    font-size: 0.87rem;
    white-space: nowrap;
    flex-shrink: 0;
    transition: background 0.2s;
  }
  .cookie-accept-btn:hover { background: #d4778a; }
</style>
<div id="cookieBanner" class="cookie-banner" style="display:none">
  <span>
    本網站使用 Cookie 以提升使用體驗，並依據《個人資料保護法》蒐集必要資料以提供會員服務。
    繼續使用本網站即表示您同意我們的 <a href="privacy.jsp" target="_blank">隱私權政策</a>。
  </span>
  <button class="cookie-accept-btn" onclick="acceptCookie()">我知道了</button>
</div>
<script>
  (function () {
    if (!localStorage.getItem('cookieConsent')) {
      document.getElementById('cookieBanner').style.display = 'flex';
    }
  })();
  function acceptCookie() {
    localStorage.setItem('cookieConsent', '1');
    document.getElementById('cookieBanner').style.display = 'none';
  }
</script>

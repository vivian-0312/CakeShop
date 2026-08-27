<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  String errorMsg = null;
  if ("POST".equals(request.getMethod())) {
    String name     = request.getParameter("name");
    String email    = request.getParameter("email");
    String phone    = request.getParameter("phone");
    String password = request.getParameter("password");
    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
      String checkSql = "SELECT id FROM member WHERE email = ?";
      try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
        ps.setString(1, email);
        if (ps.executeQuery().next()) {
          errorMsg = "此電子郵件已被註冊，請直接登入";
        }
      }
      if (errorMsg == null) {
        String sql = "INSERT INTO member (name, email, phone, password, role) VALUES (?,?,?,?,?)";
        try (PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
          ps.setString(1, name);
          ps.setString(2, email);
          ps.setString(3, phone);
          ps.setString(4, password);
          ps.setString(5, "user");
          ps.executeUpdate();
          ResultSet keys = ps.getGeneratedKeys();
          if (keys.next()) {
            int newId = keys.getInt(1);
            HttpSession sess = request.getSession();
            sess.setAttribute("memberId",    newId);
            sess.setAttribute("memberName",  name);
            sess.setAttribute("memberEmail", email);
            sess.setAttribute("memberPhone", phone);
            sess.setAttribute("cartCount",   0);
          }
        }
        response.sendRedirect("home.jsp");
        return;
      }
    } catch (SQLException e) {
      errorMsg = "系統發生錯誤：" + e.getMessage();
    }
  }
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>會員註冊 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }

    .register-wrapper {
      display: flex;
      justify-content: center;
      padding: 40px 20px 60px;
    }
    .register-card {
      background: #ffffff;
      border-radius: 20px;
      border: 1px solid #f5e0e6;
      padding: 44px 40px;
      width: 100%;
      max-width: 480px;
      box-shadow: 0 4px 24px rgba(200,120,140,0.08);
    }

    .card-title { text-align: center; margin-bottom: 32px; }
    .card-title .icon { font-size: 2.5rem; display: block; margin-bottom: 10px; }
    .card-title h2 { font-size: 1.3rem; color: #c47a8a; font-weight: 700; }
    .card-title p { font-size: 0.85rem; color: #aaa; margin-top: 6px; }

    /* 區塊分隔標題 */
    .section-title {
      font-size: 0.88rem;
      font-weight: 700;
      color: #c47a8a;
      border-bottom: 1.5px solid #f5e0e6;
      padding-bottom: 8px;
      margin: 28px 0 20px;
    }

    .form-group { margin-bottom: 18px; }
    .form-group label { display: block; font-size: 0.88rem; color: #c47a8a; font-weight: 600; margin-bottom: 8px; }
    .form-group input {
      width: 100%;
      padding: 11px 16px;
      border: 1.5px solid #e8d0d8;
      border-radius: 12px;
      font-size: 0.95rem;
      color: #3a3a3a;
      background: #fff;
      outline: none;
      transition: border-color 0.2s;
    }
    .form-group input:focus { border-color: #e8919e; }
    .hint { font-size: 0.78rem; color: #bbb; margin-top: 5px; }

    .error-msg {
      background: #fff0f0;
      border: 1px solid #f5c0c0;
      border-radius: 10px;
      color: #d9534f;
      font-size: 0.85rem;
      padding: 10px 14px;
      margin-bottom: 20px;
      text-align: center;
    }

    .register-btn {
      width: 100%;
      padding: 13px;
      background: #e8919e;
      color: white;
      border: none;
      border-radius: 30px;
      font-size: 1rem;
      cursor: pointer;
      transition: background 0.2s;
      margin-top: 8px;
    }
    .register-btn:hover { background: #d4778a; }

    .login-hint { text-align: center; font-size: 0.85rem; color: #aaa; margin-top: 20px; }
    .login-hint a { color: #e8919e; text-decoration: none; }
    .login-hint a:hover { text-decoration: underline; }

  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="register-wrapper">
  <div class="register-card">

    <div class="card-title">
      <span class="icon">🎂</span>
      <h2>建立會員</h2>
      <p>加入我們，開始你的甜蜜購物旅程</p>
    </div>

    <% if (errorMsg != null) { %>
      <div class="error-msg"><%= errorMsg %></div>
    <% } %>

    <form action="register.jsp" method="post" id="registerForm">
      <input type="hidden" name="action" value="register">

      <div class="section-title">會員資料</div>

      <div class="form-group">
        <label for="name">姓名</label>
        <input type="text" id="name" name="name" placeholder="請輸入姓名" required>
      </div>

      <div class="form-group">
        <label for="email">電子郵件(將作為帳號)</label>
        <input type="email" id="email" name="email" placeholder="請輸入電子郵件" required autocomplete="email">
      </div>

      <div class="form-group">
        <label for="phone">手機號碼</label>
        <input type="tel" id="phone" name="phone" placeholder="0912345678" pattern="09[0-9]{8}" required>
      </div>

      <div class="form-group">
        <label for="password">密碼</label>
        <input type="password" id="password" name="password" placeholder="請設定密碼" required autocomplete="new-password">
        <p class="hint">請設定至少 8 個字元</p>
      </div>

      <div class="form-group">
        <label for="confirmPassword">確認密碼</label>
        <input type="password" id="confirmPassword" placeholder="請再次輸入密碼" required>
        <!-- confirmPassword 不送後端，純前端比對用 -->
      </div>
      
      <div class="form-group" style="margin-top:20px;">
        <label style="display:flex;align-items:flex-start;gap:10px;cursor:pointer;font-weight:400;color:#666;font-size:0.88rem;">
          <input type="checkbox" id="privacyConsent" style="width:auto;margin-top:3px;accent-color:#e8919e;flex-shrink:0;">
          <span>我已閱讀並同意本站的 <a href="privacy.jsp" target="_blank" style="color:#e8919e;">隱私權政策</a>，並同意提供必要個人資料以使用會員服務。</span>
        </label>
      </div>

      <button type="submit" class="register-btn">建立會員</button>
    </form>

    <p class="login-hint">已有會員？<a href="login.jsp">立即登入</a></p>

  </div>
</div>

<script>
  document.getElementById('registerForm').addEventListener('submit', function(e) {
    const pw  = document.getElementById('password').value;
    const cpw = document.getElementById('confirmPassword').value;
    if (pw.length < 8) {
      e.preventDefault();
      alert('密碼長度至少需要 8 個字元');
      return;
    }
    if (pw !== cpw) {
      e.preventDefault();
      alert('兩次輸入的密碼不一致，請重新確認');
      return;
    }
    if (!document.getElementById('privacyConsent').checked) {
      e.preventDefault();
      alert('請先閱讀並同意隱私權政策，才能完成註冊');
    }
  });
</script>

</body>
</html>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  String errorMsg = null;
  if ("POST".equals(request.getMethod())) {
    String email    = request.getParameter("email");
    String password = request.getParameter("password");
    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
      String sql = "SELECT id, name, email, phone FROM Member WHERE email = ? AND password = ?";
      try (PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setString(1, email);
        ps.setString(2, password);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
          HttpSession sess = request.getSession();
          int loginId = rs.getInt("id");
          sess.setAttribute("memberId",    loginId);
          sess.setAttribute("memberName",  rs.getString("name"));
          sess.setAttribute("memberEmail", rs.getString("email"));
          sess.setAttribute("memberPhone", rs.getString("phone"));
          String countSql = "SELECT COUNT(*) FROM cart WHERE member_id = ?";
          try (PreparedStatement cps = conn.prepareStatement(countSql)) {
            cps.setInt(1, loginId);
            ResultSet cr = cps.executeQuery();
            if (cr.next()) sess.setAttribute("cartCount", cr.getInt(1));
          }
          response.sendRedirect("home.jsp");
          return;
        } else {
          errorMsg = "帳號或密碼錯誤，請重新輸入";
        }
      }
    } catch (SQLException e) {
      errorMsg = "系統發生錯誤，請稍後再試";
    }
  }
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>會員登入 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }

    /* 登入卡片置中 */
    .login-wrapper {
      display: flex;
      justify-content: center;
      align-items: center;
      min-height: calc(100vh - 61px);
      padding: 40px 20px;
    }
    .login-card {
      background: #ffffff;
      border-radius: 20px;
      border: 1px solid #f5e0e6;
      padding: 44px 40px;
      width: 100%;
      max-width: 420px;
      box-shadow: 0 4px 24px rgba(200,120,140,0.08);
    }

    /* 卡片標題區 */
    .card-title { text-align: center; margin-bottom: 32px; }
    .card-title .icon { font-size: 2.5rem; display: block; margin-bottom: 10px; }
    .card-title h2 { font-size: 1.3rem; color: #c47a8a; font-weight: 700; }
    .card-title p { font-size: 0.85rem; color: #aaa; margin-top: 6px; }

    /* 輸入欄位 */
    .form-group { margin-bottom: 20px; }
    .form-group label { display: block; font-size: 0.88rem; color: #c47a8a; font-weight: 600; margin-bottom: 8px; }
    .form-group input {
      width: 100%;
      padding: 11px 16px;
      border: 1.5px solid #e8d0d8;
      border-radius: 12px;
      font-size: 0.95rem;
      color: #3a3a3a;
      outline: none;
      transition: border-color 0.2s;
    }
    .form-group input:focus { border-color: #e8919e; }

    /* 錯誤提示：Servlet 驗證失敗時顯示 */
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

    /* 登入按鈕 */
    .login-btn {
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
    .login-btn:hover { background: #d4778a; }

    /* 底部註冊提示 */
    .register-hint { text-align: center; font-size: 0.85rem; color: #aaa; margin-top: 20px; }
    .register-hint a { color: #e8919e; text-decoration: none; }
    .register-hint a:hover { text-decoration: underline; }
    
  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="login-wrapper">
  <div class="login-card">

    <div class="card-title">
      <span class="icon">🎂</span>
      <h2>會員登入</h2>
      <p>登入後即可加入購物車與查看訂單</p>
    </div>

    <!-- 錯誤訊息，Servlet 傳入 error 屬性時才顯示 -->
    <% if (errorMsg != null) { %>
      <div class="error-msg"><%= errorMsg %></div>
    <% } %>

    <form action="login.jsp" method="post">
      <input type="hidden" name="action" value="login">

      <div class="form-group">
        <label for="email">電子郵件</label>
        <input type="email" id="email" name="email" placeholder="請輸入電子郵件" required autocomplete="email">
      </div>

      <div class="form-group">
        <label for="password">密碼</label>
        <input type="password" id="password" name="password" placeholder="請輸入密碼" required autocomplete="current-password">
      </div>

      <button type="submit" class="login-btn">登入</button>
    </form>

    <p class="register-hint">
      還沒有會員？<a href="register.jsp">立即註冊</a>
    </p>

  </div>
</div>

</body>
</html>
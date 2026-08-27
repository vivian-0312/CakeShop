<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
  HttpSession memberSess = request.getSession(false);
  if (memberSess == null || memberSess.getAttribute("memberId") == null) {
    response.sendRedirect("login.jsp");
    return;
  }
  request.setCharacterEncoding("UTF-8");
  String errorMsg = null;
  if ("POST".equals(request.getMethod())) {
    int memberId      = (int) memberSess.getAttribute("memberId");
    String name       = request.getParameter("name");
    String phone      = request.getParameter("phone");
    String oldPwd     = request.getParameter("old_password");
    String newPwd     = request.getParameter("new_password");
    String confirmPwd = request.getParameter("confirm_password");
    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
      String checkSql = "SELECT password FROM member WHERE id = ?";
      String currentPwd = null;
      try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
        ps.setInt(1, memberId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) currentPwd = rs.getString("password");
      }
      if (currentPwd == null || !oldPwd.equals(currentPwd)) {
        errorMsg = "舊密碼不正確，請重新輸入";
      } else {
        String finalPwd = currentPwd;
        if (newPwd != null && !newPwd.isBlank()) {
          if (!newPwd.equals(confirmPwd)) {
            errorMsg = "新密碼兩次輸入不一致";
          } else {
            finalPwd = newPwd;
          }
        }
        if (errorMsg == null) {
          String updateSql = "UPDATE member SET name=?, phone=?, password=? WHERE id=?";
          try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
            ps.setString(1, name);
            ps.setString(2, phone);
            ps.setString(3, finalPwd);
            ps.setInt(4, memberId);
            ps.executeUpdate();
          }
          memberSess.setAttribute("memberName",  name);
          memberSess.setAttribute("memberPhone", phone);
          memberSess.setAttribute("flashMessage", "✅ 會員資料更新成功！");
          memberSess.setAttribute("flashType",    "success");
          response.sendRedirect("home.jsp");
          return;
        }
      }
    } catch (SQLException e) {
      errorMsg = "更新失敗：" + e.getMessage();
    }
  }
  String memberName  = (String) memberSess.getAttribute("memberName");
  String memberEmail = (String) memberSess.getAttribute("memberEmail");
  String memberPhone = (String) memberSess.getAttribute("memberPhone");
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>會員資料 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }
    .container { max-width: 560px; margin: 40px auto; padding: 0 20px 80px; }
    .page-title { font-size: 1.3rem; font-weight: 700; color: #c47a8a; margin-bottom: 28px; }

    .profile-card {
      background: #fff; border: 1px solid #f5e0e6;
      border-radius: 20px; padding: 36px 40px;
    }
    .avatar-area {
      text-align: center; margin-bottom: 28px;
    }
    .avatar-icon { font-size: 4rem; display: block; margin-bottom: 8px; }
    .avatar-name { font-size: 1.1rem; font-weight: 700; color: #c47a8a; }
    .avatar-email { font-size: 0.85rem; color: #aaa; margin-top: 4px; }

    .divider {
      border: none; border-top: 1px solid #f5e0e6;
      margin: 20px 0;
    }
    .section-title {
      font-size: 0.9rem; font-weight: 700; color: #c47a8a;
      margin-bottom: 18px;
    }
    .form-row { margin-bottom: 16px; }
    .form-row label {
      display: block; font-size: 0.85rem; color: #c47a8a;
      font-weight: 600; margin-bottom: 6px;
    }
    .form-row input {
      width: 100%; padding: 10px 14px;
      border: 1.5px solid #e8d0d8; border-radius: 10px;
      font-size: 0.92rem; outline: none; color: #3a3a3a; background: #fff;
    }
    .form-row input:focus { border-color: #e8919e; }
    .form-row input[readonly] {
      background: #f9f0f3; cursor: not-allowed; color: #aaa;
    }
    .form-hint {
      font-size: 0.78rem; color: #bbb; margin-top: 4px;
    }

    .submit-btn {
      width: 100%; padding: 13px; background: #e8919e; color: #fff;
      border: none; border-radius: 30px; font-size: 1rem;
      cursor: pointer; transition: background 0.2s; margin-top: 8px;
    }
    .submit-btn:hover { background: #d4778a; }

    .msg-success {
      background: #f0faf0; border: 1px solid #b8e8b0;
      color: #2e7d32; border-radius: 10px;
      padding: 12px 16px; margin-bottom: 20px;
      font-size: 0.9rem; text-align: center;
    }
    .msg-error {
      background: #fff0f0; border: 1px solid #f5c0c0;
      color: #d9534f; border-radius: 10px;
      padding: 12px 16px; margin-bottom: 20px;
      font-size: 0.9rem; text-align: center;
    }
  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="container">
  <p class="page-title">👤 會員資料</p>

  <div class="profile-card">

    <!-- 頭像區 -->
    <div class="avatar-area">
      <span class="avatar-icon">🎂</span>
      <p class="avatar-name"><%= memberName %></p>
      <p class="avatar-email"><%= memberEmail %></p>
    </div>

    <hr class="divider">

    <!-- 錯誤訊息 -->
    <% if (errorMsg != null) { %>
      <div class="msg-error">⚠️ <%= errorMsg %></div>
    <% } %>

    <form action="member_profile.jsp" method="post">
      <input type="hidden" name="action" value="updateProfile">

      <p class="section-title">基本資料</p>

      <div class="form-row">
        <label>Email（不可修改）</label>
        <input type="email" value="<%= memberEmail %>" readonly>
      </div>
      <div class="form-row">
        <label>姓名</label>
        <input type="text" name="name"
               value="<%= memberName != null ? memberName : "" %>" required>
      </div>
      <div class="form-row">
        <label>聯絡電話</label>
        <input type="tel" name="phone"
               value="<%= memberPhone != null ? memberPhone : "" %>">
      </div>

      <hr class="divider">
      <p class="section-title">修改密碼（不改請留空）</p>

      <div class="form-row">
        <label>舊密碼（必填，用於驗證身份）</label>
        <input type="password" name="old_password" required placeholder="請輸入目前密碼">
      </div>
      <div class="form-row">
        <label>新密碼</label>
        <input type="password" name="new_password" placeholder="不修改請留空">
        <p class="form-hint">留空則保持原密碼不變</p>
      </div>
      <div class="form-row">
        <label>確認新密碼</label>
        <input type="password" name="confirm_password" placeholder="請再輸入一次新密碼">
      </div>

      <button type="submit" class="submit-btn">儲存變更</button>
    </form>
  </div>
</div>

</body>
</html>
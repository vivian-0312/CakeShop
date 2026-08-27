<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>
<%
  request.setCharacterEncoding("UTF-8");
  if ("POST".equals(request.getMethod())) {
    HttpSession commentSess = request.getSession(false);
    if (commentSess == null || commentSess.getAttribute("memberId") == null) {
      request.getSession().setAttribute("flashMessage", "請先登入再留言");
      request.getSession().setAttribute("flashType", "error");
      response.sendRedirect("login.jsp");
      return;
    }
    int memberId = (int) commentSess.getAttribute("memberId");
    String authorName = (String) commentSess.getAttribute("memberName");
    String content = request.getParameter("content");
    if (content == null || content.trim().isEmpty()) {
      commentSess.setAttribute("flashMessage", "留言內容不能為空");
      commentSess.setAttribute("flashType", "error");
      response.sendRedirect("comment.jsp");
      return;
    }
    if (content.length() > 500) content = content.substring(0, 500);
    try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
         PreparedStatement ps = conn.prepareStatement("INSERT INTO Comment (member_id, author_name, content) VALUES (?, ?, ?)")) {
      ps.setInt(1, memberId); ps.setString(2, authorName); ps.setString(3, content.trim());
      ps.executeUpdate();
    } catch (SQLException e) { e.printStackTrace(); }
    commentSess.setAttribute("flashMessage", "留言成功！");
    commentSess.setAttribute("flashType", "success");
    response.sendRedirect("comment.jsp");
    return;
  }
  List<Map<String, Object>> comments = new ArrayList<>();
  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
       PreparedStatement ps = conn.prepareStatement("SELECT id, author_name, content, created_at FROM Comment ORDER BY created_at DESC");
       ResultSet rs = ps.executeQuery()) {
    while (rs.next()) {
      Map<String, Object> c = new HashMap<>();
      c.put("id", rs.getInt("id")); c.put("author_name", rs.getString("author_name"));
      c.put("content", rs.getString("content"));
      c.put("created_at", rs.getTimestamp("created_at").toString().substring(0, 16));
      comments.add(c);
    }
  } catch (SQLException e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <title>留言板 - 手作蛋糕</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }

    .container { max-width: 700px; margin: 40px auto; padding: 0 20px 60px; }
    .page-title { color: #c47a8a; font-size: 1.5rem; margin-bottom: 24px; }

    .comment-form {
      background: white; border-radius: 16px; padding: 24px;
      box-shadow: 0 4px 20px rgba(200,120,140,0.1);
      margin-bottom: 32px;
    }
    .comment-form h2 { color: #c47a8a; font-size: 1.05rem; margin-bottom: 14px; }
    .comment-form textarea {
      width: 100%; padding: 12px 16px;
      border: 1.5px solid #f5d0da; border-radius: 12px;
      font-size: 0.95rem; font-family: inherit;
      resize: vertical; min-height: 100px;
      outline: none; color: #3a3a3a; transition: border-color 0.2s;
    }
    .comment-form textarea:focus { border-color: #e8919e; }
    .form-footer { display: flex; justify-content: space-between; align-items: center; margin-top: 10px; }
    .char-hint { font-size: 0.82rem; color: #bbb; }
    .comment-form button {
      padding: 10px 28px; background: #e8919e; color: white;
      border: none; border-radius: 30px; font-size: 0.95rem; cursor: pointer;
      transition: background 0.2s;
    }
    .comment-form button:hover { background: #d4778a; }

    .login-hint {
      text-align: center; padding: 20px 0;
      color: #a06070; font-size: 0.95rem;
    }
    .login-hint a { color: #e8919e; text-decoration: none; }
    .login-hint a:hover { text-decoration: underline; }

    .comment-item {
      background: white; border-radius: 16px; padding: 20px;
      box-shadow: 0 2px 12px rgba(200,120,140,0.08);
      margin-bottom: 14px; transition: box-shadow 0.2s;
    }
    .comment-item:hover { box-shadow: 0 4px 18px rgba(200,120,140,0.14); }
    .comment-meta { display: flex; justify-content: space-between; margin-bottom: 10px; }
    .comment-author { font-weight: 600; color: #c47a8a; font-size: 0.95rem; }
    .comment-time { font-size: 0.82rem; color: #bbb; }
    .comment-text { color: #4a4a4a; line-height: 1.65; word-break: break-word; font-size: 0.95rem; }

    .no-comment { text-align: center; padding: 50px 0; color: #ccc; font-size: 0.95rem; }
  </style>
</head>
<body>
<%@ include file="header.jsp" %>

<div class="container">
  <h1 class="page-title">💬 留言板</h1>

  <%
    String curMemberName = (String) session.getAttribute("memberName");
  %>

  <div class="comment-form">
    <% if (curMemberName != null) { %>
      <h2>Hi，<%= curMemberName %> ！分享你的想法</h2>
      <form method="post" action="comment.jsp">
        <textarea name="content" placeholder="輸入留言（最多 500 字）..." maxlength="500" required
                  oninput="document.getElementById('charCount').textContent = this.value.length"></textarea>
        <div class="form-footer">
          <span class="char-hint"><span id="charCount">0</span> / 500</span>
          <button type="submit">送出留言</button>
        </div>
      </form>
    <% } else { %>
      <div class="login-hint">請 <a href="login.jsp">登入</a> 後才能留言</div>
    <% } %>
  </div>

  <% if (comments == null || comments.isEmpty()) { %>
    <div class="no-comment">目前還沒有留言，快來留下第一則吧！</div>
  <% } else { %>
    <% for (Map<String, Object> c : comments) { %>
    <div class="comment-item">
      <div class="comment-meta">
        <span class="comment-author"><%= ((String)c.get("author_name")).replace("&","&amp;").replace("<","&lt;").replace(">","&gt;") %></span>
        <span class="comment-time"><%= c.get("created_at") %></span>
      </div>
      <div class="comment-text"><%= ((String) c.get("content")).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\n", "<br>") %></div>
    </div>
    <% } %>
  <% } %>
</div>

</body>
</html>

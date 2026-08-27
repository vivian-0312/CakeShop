<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
  if (session.getAttribute("admin") == null) {
    response.sendRedirect("admin_login.jsp"); return;
  }
  if ("POST".equals(request.getMethod())) {
    String postAction = request.getParameter("action");
    if ("updateOrderStatus".equals(postAction)) {
      int orderId = Integer.parseInt(request.getParameter("orderId"));
      String newStatus = request.getParameter("status");
      try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
           PreparedStatement ps = conn.prepareStatement("UPDATE `order` SET status=? WHERE id=?")) {
        ps.setString(1, newStatus); ps.setInt(2, orderId); ps.executeUpdate();
      } catch (Exception e) { e.printStackTrace(); }
    }
    response.sendRedirect("admin_orders.jsp"); return;
  }
%>
<!DOCTYPE html>
<html lang="zh-TW">
<head>
<meta charset="UTF-8">
<title>訂單管理</title>
<style>
body { margin: 0; font-family: "Microsoft JhengHei"; background: #fff7f8; }
.container { display: flex; min-height: 100vh; }
.sidebar { width: 220px; background: white; padding: 28px 20px; box-shadow: 2px 0 10px rgba(0,0,0,0.05); flex-shrink: 0; }
.sidebar h2 { color: #d98c9b; margin-bottom: 40px; }
.sidebar a { display: block; padding: 14px; margin-bottom: 10px; border-radius: 12px; text-decoration: none; color: #666; }
.sidebar a:hover { background: #f7d7dc; }
.content { flex: 1; padding: 32px 36px; }
.title { font-size: 32px; color: #d98c9b; margin-bottom: 30px; }
.order-table { width: 100%; border-collapse: collapse; background: white; border-radius: 20px; overflow: hidden; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
.order-table th { background: #f7d7dc; padding: 18px; color: #666; text-align: left; }
.order-table td { padding: 18px; border-bottom: 1px solid #f3f3f3; }
.status { padding: 8px 14px; border-radius: 10px; font-size: 14px; display: inline-block; }
.pending { background: #ffe8cc; }
.making  { background: #dbeafe; }
.ready   { background: #dcfce7; }
.done    { background: #f3f4f6; }
select { padding: 8px; border-radius: 10px; border: 1px solid #ddd; }
.update-btn { background: #e8a7b1; color: white; border: none; padding: 8px 16px; border-radius: 10px; cursor: pointer; }
</style>
</head>
<body>
<div class="container">
  <div class="sidebar">
    <h2>管理後台</h2>
    <a href="admin_dashboard.jsp">📊 儀表板</a>
    <a href="admin_products.jsp">📦 商品管理</a>
    <a href="admin_orders.jsp">🧾 訂單管理</a>
    <a href="admin_users.jsp">👥 會員列表</a>
    <a href="admin_logout.jsp">🚪 登出</a>
  </div>
  <div class="content">
    <div class="title">訂單管理</div>
    <table class="order-table">
      <tr>
        <th>訂單編號</th>
        <th>會員ID</th>
        <th>金額</th>
        <th>狀態</th>
        <th>更新狀態</th>
      </tr>
      <%
      try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
           PreparedStatement ps = conn.prepareStatement("SELECT * FROM `order` ORDER BY id DESC");
           ResultSet rs = ps.executeQuery()) {
        while (rs.next()) {
          String status = rs.getString("status");
          String cssClass = "";
          if ("待確認".equals(status))     cssClass = "pending";
          else if ("製作中".equals(status)) cssClass = "making";
          else if ("可取貨".equals(status)) cssClass = "ready";
          else                              cssClass = "done";
      %>
      <tr>
        <td>#<%= rs.getInt("id") %></td>
        <td><%= rs.getInt("member_id") %></td>
        <td>NT$<%= rs.getInt("total_price") %></td>
        <td><span class="status <%= cssClass %>"><%= status %></span></td>
        <td>
          <form method="post" action="admin_orders.jsp">
            <input type="hidden" name="action" value="updateOrderStatus">
            <input type="hidden" name="orderId" value="<%= rs.getInt("id") %>">
            <select name="status">
              <option<%= "待確認".equals(status) ? " selected" : "" %>>待確認</option>
              <option<%= "製作中".equals(status) ? " selected" : "" %>>製作中</option>
              <option<%= "可取貨".equals(status) ? " selected" : "" %>>可取貨</option>
              <option<%= "已完成".equals(status) ? " selected" : "" %>>已完成</option>
            </select>
            <button class="update-btn">更新</button>
          </form>
        </td>
      </tr>
      <%
        }
      } catch (Exception e) { e.printStackTrace(); }
      %>
    </table>
  </div>
</div>
</body>
</html>

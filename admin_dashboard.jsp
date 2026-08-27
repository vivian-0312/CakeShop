<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%
  if (session.getAttribute("admin") == null) {
    response.sendRedirect("admin_login.jsp"); return;
  }
  int productCount = 0, orderCount = 0, memberCount = 0;
  try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD")) {
    try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM product"); ResultSet rs = ps.executeQuery()) { if (rs.next()) productCount = rs.getInt(1); }
    try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM `order`"); ResultSet rs = ps.executeQuery()) { if (rs.next()) orderCount = rs.getInt(1); }
    try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM member"); ResultSet rs = ps.executeQuery()) { if (rs.next()) memberCount = rs.getInt(1); }
  } catch (Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="zh-TW">

<head>
    <meta charset="UTF-8">
    <title>管理後台</title>

    <style>

        body{
            margin:0;
            font-family:"Microsoft JhengHei";
            background:#fff7f8;
        }

        .container{
            display:flex;
            min-height:100vh;
        }

        /* 左側選單 */

        .sidebar{
            width:220px;
            background:white;
            padding:28px 20px;
            box-shadow:2px 0 10px rgba(0,0,0,0.05);
            flex-shrink:0;
        }

        .sidebar h2{

            color:#d98c9b;
            margin-bottom:40px;
        }

        .sidebar a{

            display:block;

            padding:14px;

            margin-bottom:10px;

            border-radius:12px;

            text-decoration:none;

            color:#666;

            transition:0.2s;
        }

        .sidebar a:hover{

            background:#f7d7dc;
        }

        /* 主內容 */

        .content{
            flex:1;
            padding:32px 36px;
        }

        .title{

            font-size:32px;
            color:#d98c9b;

            margin-bottom:30px;
        }

        /* 卡片 */

        .card-group{

            display:flex;
            gap:20px;
        }

        .card{

            flex:1;

            background:white;

            padding:30px;

            border-radius:20px;

            box-shadow:0 4px 15px rgba(0,0,0,0.05);
        }

        .card h3{

            color:#999;
            margin-bottom:15px;
        }

        .card .number{

            font-size:40px;
            color:#e8a7b1;
            font-weight:bold;
        }

    </style>

</head>

<body>

<div class="container">

    <!-- 左側 -->

    <div class="sidebar">

        <h2>管理後台</h2>

        <a href="admin_dashboard.jsp">
            📊 儀表板
        </a>

        <a href="admin_products.jsp">
            📦 商品管理
        </a>

        <a href="admin_orders.jsp">
            🧾 訂單管理
        </a>

		<a href="admin_users.jsp">
		    👥 會員列表
		</a>
		
		<a href="admin_logout.jsp">
		    🚪 登出
		</a>

    </div>

    <!-- 右側 -->

    <div class="content">

        <div class="title">
            歡迎回來，管理員 👋
        </div>

        <div class="card-group">

            <div class="card">

                <h3>商品總數</h3>

                <div class="number">
					<%= productCount %>
                </div>

            </div>

            <div class="card">

                <h3>訂單總數</h3>

                <div class="number">
                    <%= orderCount %>
                </div>

            </div>

            <div class="card">

                <h3>會員總數</h3>

                <div class="number">
                    <%= memberCount %>
                </div>

            </div>

        </div>

    </div>

</div>

</body>
</html>
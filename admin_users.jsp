<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>

<%
  if (session.getAttribute("admin") == null) {
    response.sendRedirect("admin_login.jsp"); return;
  }
%>

<!DOCTYPE html>
<html lang="zh-TW">

<head>
<meta charset="UTF-8">
<title>會員列表</title>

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

/* 左側 */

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
}

.sidebar a:hover{

    background:#f7d7dc;
}

/* 右側 */

.content{
    flex:1;
    padding:32px 36px;
}

.title{

    font-size:32px;
    color:#d98c9b;

    margin-bottom:30px;
}

.user-table{

    width:100%;
    border-collapse:collapse;

    background:white;

    border-radius:20px;

    overflow:hidden;

    box-shadow:0 4px 15px rgba(0,0,0,0.05);
}

.user-table th{

    background:#f7d7dc;
    color:#666;

    padding:18px;

    text-align:left;
}

.user-table td{

    padding:18px;

    border-bottom:1px solid #f3f3f3;
}

.role-admin{

    color:#e08fa1;
    font-weight:bold;
}

.role-user{

    color:#666;
}

</style>

</head>

<body>

<div class="container">

    <!-- 左側 -->

    <div class="sidebar">

        <h2>管理後台</h2>

        <a href="admin_dashboard.jsp">📊 儀表板</a>
        <a href="admin_products.jsp">📦 商品管理</a>
        <a href="admin_orders.jsp">🧾 訂單管理</a>
        <a href="admin_users.jsp">👥 會員列表</a>
        <a href="admin_logout.jsp">🚪 登出</a>

    </div>

    <!-- 右側 -->

    <div class="content">

        <div class="title">
            會員列表
        </div>

        <table class="user-table">

            <tr>
                <th>ID</th>
                <th>姓名</th>
                <th>Email</th>
                <th>身分</th>
            </tr>

            <%

            try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/cake_shop?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8", "root", "YOUR_DB_PASSWORD");
                 PreparedStatement ps = conn.prepareStatement("SELECT * FROM member ORDER BY id");
                 ResultSet rs = ps.executeQuery()) {

                while(rs.next()){

            %>

            <tr>

                <td>
                    <%= rs.getInt("id") %>
                </td>

                <td>
                    <%= rs.getString("name") %>
                </td>

                <td>
                    <%= rs.getString("email") %>
                </td>

                <td>

                    <%

                    String role =
                            rs.getString("role");

                    if(role != null &&
                       role.equals("admin")){

                    %>

                        <span class="role-admin">
                            管理員
                        </span>

                    <%

                    } else {

                    %>

                        <span class="role-user">
                            一般會員
                        </span>

                    <%

                    }

                    %>

                </td>

            </tr>

            <%

                }

            }catch(Exception e){

                e.printStackTrace();

            }

            %>

        </table>

    </div>

</div>

</body>
</html>
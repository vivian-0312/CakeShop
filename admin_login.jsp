<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
  request.setCharacterEncoding("UTF-8");
  String adminError = null;
  if ("POST".equals(request.getMethod())) {
    String email    = request.getParameter("email");
    String password = request.getParameter("password");
    if ("admin@cakeshop.com".equals(email) && "admin1234".equals(password)) {
      request.getSession().setAttribute("admin", true);
      response.sendRedirect("admin_dashboard.jsp");
      return;
    } else {
      adminError = "帳號或密碼錯誤";
    }
  }
%>
<!DOCTYPE html>
<html lang="zh-TW">
<head>
    <meta charset="UTF-8">
    <title>管理員登入</title>

    <style>

        body{
            margin:0;
            font-family:"Microsoft JhengHei";
            background:#fff7f8;

            display:flex;
            justify-content:center;
            align-items:center;

            height:100vh;
        }

        .login-card{

            width:380px;
            background:white;

            padding:40px;

            border-radius:20px;

            box-shadow:0 4px 20px rgba(0,0,0,0.08);

            text-align:center;
        }

        h1{
            color:#d98c9b;
            margin-bottom:30px;
        }

        input{

            width:100%;
            padding:14px;

            margin-bottom:20px;

            border:1px solid #f0c8cf;

            border-radius:12px;

            font-size:16px;

            box-sizing:border-box;
        }

        button{

            width:100%;
            padding:14px;

            border:none;

            border-radius:12px;

            background:#e8a7b1;

            color:white;

            font-size:16px;

            cursor:pointer;

            transition:0.2s;
        }

        button:hover{

            background:#d98c9b;
        }

        .error{

            color:red;
            margin-bottom:15px;
        }

    </style>

</head>

<body>

<div class="login-card">

    <h1>管理員登入</h1>

    <% if (adminError != null) { %>
        <div class="error"><%= adminError %></div>
    <% } %>

    <form method="post" action="admin_login.jsp">

        <input type="text"
               name="email"
               placeholder="管理員帳號">

        <input type="password"
               name="password"
               placeholder="密碼">

        <button type="submit">
            登入
        </button>

    </form>

</div>

</body>
</html>
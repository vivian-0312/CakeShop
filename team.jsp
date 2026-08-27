<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="zh-TW">
<head>
  <meta charset="UTF-8">
  <title>組員介紹 - 手作蛋糕電子商店</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { font-family: 'Microsoft JhengHei', 'Segoe UI', sans-serif; background: #fff8fa; color: #3a3a3a; }

    /* Hero */
    .team-hero {
      background: linear-gradient(135deg, #fff0f4 0%, #ffe4ec 60%, #ffd6e5 100%);
      text-align: center;
      padding: 52px 24px 44px;
    }
    .team-hero h1 { font-size: 2rem; color: #c47a8a; margin-bottom: 10px; }
    .team-hero p { font-size: 0.97rem; color: #a06070; }

    /* Grid */
    .team-grid {
      display: grid;
      grid-template-columns: repeat(4, 1fr);
      gap: 24px;
      max-width: 1060px;
      margin: 48px auto 64px;
      padding: 0 24px;
    }
    @media (max-width: 860px) {
      .team-grid { grid-template-columns: repeat(2, 1fr); }
    }
    @media (max-width: 480px) {
      .team-grid { grid-template-columns: 1fr; }
    }

    /* Card */
    .member-card {
      background: #fff;
      border-radius: 24px;
      border: 1.5px solid #f5e0e6;
      padding: 32px 20px 28px;
      text-align: center;
      box-shadow: 0 4px 20px rgba(200,120,140,0.08);
      transition: transform 0.2s, box-shadow 0.2s;
    }
    .member-card:hover {
      transform: translateY(-6px);
      box-shadow: 0 12px 32px rgba(200,120,140,0.15);
    }

    /* Avatar */
    .avatar {
      width: 110px;
      height: 110px;
      border-radius: 50%;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 3.2rem;
      margin: 0 auto 18px;
      border: 3px solid #fff;
      box-shadow: 0 4px 16px rgba(200,120,140,0.18);
      position: relative;
    }
    .avatar-1 { background: linear-gradient(135deg, #ffd6e7, #ffb3cb); }
    .avatar-2 { background: linear-gradient(135deg, #d6eaff, #b3d4ff); }
    .avatar-3 { background: linear-gradient(135deg, #d6ffd9, #b3f0b8); }
    .avatar-4 { background: linear-gradient(135deg, #fff3cc, #ffe599); }

    .member-name {
      font-size: 1.2rem;
      font-weight: 700;
      color: #3a3a3a;
      margin-bottom: 4px;
    }
    .member-id {
      font-size: 0.8rem;
      color: #bbb;
      margin-bottom: 12px;
      letter-spacing: 0.04em;
    }

    .pct-badge {
      display: inline-block;
      background: #fff0f4;
      color: #e8919e;
      border: 1.5px solid #f5c0cc;
      border-radius: 20px;
      font-size: 0.82rem;
      font-weight: 700;
      padding: 4px 14px;
      margin-bottom: 18px;
    }

    .role-title {
      font-size: 0.88rem;
      font-weight: 700;
      color: #c47a8a;
      border-bottom: 1.5px dashed #f5e0e6;
      padding-bottom: 10px;
      margin-bottom: 12px;
    }

    .work-tags {
      display: flex;
      flex-wrap: wrap;
      gap: 7px;
      justify-content: center;
      margin-top: 4px;
    }
    .work-tag {
      background: #fff0f4;
      color: #c47a8a;
      border: 1px solid #f5c8d4;
      border-radius: 20px;
      font-size: 0.78rem;
      padding: 5px 12px;
      font-weight: 500;
      white-space: nowrap;
    }

    .impression-block {
      margin-top: 16px;
      background: #fff8fa;
      border-radius: 12px;
      border: 1px dashed #f5d0da;
      padding: 12px 14px;
      font-size: 0.82rem;
      color: #aaa;
      text-align: left;
      line-height: 1.6;
      font-style: italic;
      max-height: 160px;
      overflow-y: auto;
    }

    /* Back button */
    .back-wrap {
      text-align: center;
      padding-bottom: 48px;
    }
    .back-btn {
      display: inline-block;
      padding: 10px 30px;
      background: #e8919e;
      color: #fff;
      border-radius: 20px;
      text-decoration: none;
      font-size: 0.92rem;
      transition: background 0.2s;
    }
    .back-btn:hover { background: #d4778a; }
  </style>
</head>
<body>

<jsp:include page="header.jsp" />

<div class="team-hero">
  <h1>✨ 認識我們的團隊</h1>
  <p>四人協力打造這座甜蜜的蛋糕電子商店，感謝每位成員的付出 🎂</p>
</div>

<div class="team-grid">

  <%-- 施君澤 --%>
  <div class="member-card">
    <div class="avatar avatar-1">🧑‍💻</div>
    <div class="member-name">施君澤</div>
    <div class="member-id">學號：11244149</div>
    <div class="pct-badge">貢獻比例 25%</div>
    <div class="role-title">管理後台與商品管理開發</div>
    <div class="work-tags">
      <span class="work-tag">管理員登入頁面</span>
      <span class="work-tag">後台儀表板</span>
      <span class="work-tag">商品管理</span>
      <span class="work-tag">商品新增／修改／刪除</span>
      <span class="work-tag">精選商品設定</span>
      <span class="work-tag">後台會員列表</span>
      <span class="work-tag">訂單狀態管理</span>
    </div>
    <div class="impression-block">這次期末專案是我大學以來第一次真正把前端介面和後端資料庫完整地串連起來，我主要負責前端 JSP 的管理員登入介面。一開始對 Tomcat、JSP 語法和頁面設定都不太熟悉，所以過程中遇到不少問題，也花了很多時間除錯。不過透過這次實作，我更了解 JSP 的開發運作流程，也學到登入功能是如何運作的。雖然我負責的部分不是最多，但能完成自己負責的內容，並和組員一起把整個專案完成，讓我覺得很有成就感，也累積了實際開發的經驗。</div>
  </div>

  <%-- 牛致傑 --%>
  <div class="member-card">
    <div class="avatar avatar-2">👨‍💼</div>
    <div class="member-name">牛致傑</div>
    <div class="member-id">學號：11244148</div>
    <div class="pct-badge">貢獻比例 25%</div>
    <div class="role-title">管理後台與商品管理開發</div>
    <div class="work-tags">
      <span class="work-tag">管理員登入頁面</span>
      <span class="work-tag">後台儀表板</span>
      <span class="work-tag">商品管理</span>
      <span class="work-tag">商品新增／修改／刪除</span>
      <span class="work-tag">精選商品設定</span>
      <span class="work-tag">後台會員列表</span>
      <span class="work-tag">訂單狀態管理</span>
    </div>
    <div class="impression-block">這次製作期末專案，是我第一次真正接觸完整的網站開發流程。一開始以為只要把畫面做好就可以，但實際製作後才發現，前端、後端和資料庫之間的串接都很重要，而且彼此互相影響。製作過程中遇到不少問題，例如專案匯入失敗、Tomcat 啟動問題以及資料庫連線錯誤等，常常花很多時間在除錯。雖然過程有點挫折，但透過不斷查資料和反覆測試，我慢慢理解網站的運作方式，也學到課堂之外的實作經驗。整體來說，這次專案讓我收穫很多，也提升了解決問題的能力。</div>
  </div>

  <%-- 楊紫筠 --%>
  <div class="member-card">
    <div class="avatar avatar-3">👩‍🎨</div>
    <div class="member-name">楊紫筠</div>
    <div class="member-id">學號：11244210</div>
    <div class="pct-badge">貢獻比例 25%</div>
    <div class="role-title">全端開發 × 專案統整</div>
    <div class="work-tags">
      <span class="work-tag">資料庫規劃與建設</span>
      <span class="work-tag">首頁設計</span>
      <span class="work-tag">精選輪播</span>
      <span class="work-tag">商品列表與搜尋</span>
      <span class="work-tag">商品詳情頁</span>
      <span class="work-tag">基礎功能實作</span>
      <span class="work-tag">加分功能開發</span>
      <span class="work-tag">整體統整</span>
      <span class="work-tag">文書報告</span>
    </div>
    <div class="impression-block">這次期末專案，我花了最多時間在資料庫的規劃和頁面整合上，因為每個功能之間都有關聯，一個地方出問題就會影響其他頁面。過程中遇到的挑戰比想像中多，像是 Servlet 路由設定、資料庫連線、庫存扣除邏輯，以及後來老師要求改成純 JSP 的大幅度重構，每一關都花了不少時間查資料和除錯。這次也讓我深刻體會到 AI 工具的強大，學會善用 AI 我認為是對自己未來很值得的投資。雖然過程辛苦，但看到整個網站完整跑起來的瞬間真的覺得很值得，也很感謝組員們的努力與配合，大家各自負責的部分都認真完成，才能讓整個專案順利收尾。</div>
  </div>

  <%-- 王辰允 --%>
  <div class="member-card">
    <div class="avatar avatar-4">🧑‍🎓</div>
    <div class="member-name">王辰允</div>
    <div class="member-id">學號：11343319</div>
    <div class="pct-badge">貢獻比例 25%</div>
    <div class="role-title">購物車與登入註冊開發</div>
    <div class="work-tags">
      <span class="work-tag">購物車前後端設計</span>
      <span class="work-tag">會員登入／註冊</span>
      <span class="work-tag">結帳流程</span>
      <span class="work-tag">付款方式選擇頁</span>
      <span class="work-tag">訂單明細頁</span>
      <span class="work-tag">訂單完成頁面</span>
      <span class="work-tag">庫存扣除整合</span>
    </div>
    <div class="impression-block">這次分組報告對我來說是一個很特別的體驗，也是第一次和組員共同完成一個網站，順利將課堂中所學到的知識實際應用。雖然過程中有遇到一些問題，像是一開始不知道該如何下手，但經過和組員討論與互相幫忙後，最後還是順利完成作品，也讓我覺得很有成就感。</div>
  </div>

</div>


</body>
</html>

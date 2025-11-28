<%-- 
    Documento   : index.jsp
    Data : 13/11/2025 09:40
    Author     : Breno
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.UsuarioDAO,model.DAO.TatuadorDAO,model.Usuario,model.Tatuador,config.ConectaDB,java.sql.Connection" %>
<%
    String error = null;
    if (request.getParameter("logout") != null) {
        try{ session.invalidate(); }catch(Exception ignore){}
    }
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");
        String id = request.getParameter("id");
        String password = request.getParameter("password");
        boolean ok = true;
        if (id == null || id.trim().isEmpty()) { ok = false; error = "Informe e-mail ou usuário"; }
        if (password == null || password.length() < 8) { ok = false; error = "Senha deve ter 8 caracteres"; }
        if (ok && error == null) {
            try {
                UsuarioDAO udao = new UsuarioDAO();
                TatuadorDAO tdao = new TatuadorDAO();
                Usuario u = udao.autenticarEmailSenha(id.trim(), password);
                if (u != null) {
                    session.setAttribute("role", "usuario");
                    session.setAttribute("usuarioId", u.getId());
                    application.log("LOGIN: usuario " + u.getId() + " autenticado");
                    response.sendRedirect("feed/index.jsp");
                    return;
                }
                Tatuador t = tdao.autenticarEmailSenha(id.trim(), password);
                if (t != null) {
                    session.setAttribute("role", "tatuador");
                    session.setAttribute("tatuadorId", t.getId());
                    application.log("LOGIN: tatuador " + t.getId() + " autenticado");
                    response.sendRedirect("feed/index.jsp");
                    return;
                }
                error = "Credenciais inválidas";
            } catch (Exception ex) {
                application.log("LOGIN: erro ao autenticar: " + ex);
                error = "Erro ao autenticar";
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>ConnectTattoo - Login</title>
    <link rel="stylesheet" href="assets/css/main.css">
  </head>
  <body>
    <header class="site-cabecalho">
      <style>
        .cabecalho-bar{display:flex;justify-content:space-between;align-items:center}
        .brand-wrap{display:flex;align-items:center;gap:8px}
        .brand-wrap .brand-text{font-size:.9rem;color:var(--accent)}
        .nav-actions{display:flex;gap:8px}
        .nav-actions .botao:not(.botao-danger){padding:6px 10px;border-radius:8px;border:1px solid #ccc;background:#fff;color:#000}
        .nav-actions .botao:hover{background:#f2f2f2}
        .nav-actions .botao:active{transform:scale(.98)}
        @media (max-width:768px){.brand-text{display:none}.nav-actions .botao:not(.botao-danger){padding:6px 8px}}
      </style>
      <div class="container cabecalho-bar">
        <div class="brand-wrap">
          <img src="assets/images/Logo.png" alt="Logo" class="nav-logo" loading="lazy" decoding="async" style="width:36px;height:36px">
          <span class="brand-text">ConnectTattoo</span>
        </div>
        <div class="nav-actions"></div>
      </div>
    </header>
    <main class="main" role="main">
      <section class="card card-contrast" aria-labelledby="login-title">
        <h2 id="login-title" class="card-title">Login</h2>
        <form method="post" class="form">
          <div class="field">
            <label for="id">E-mail ou usuário</label>
            <input id="id" name="id" type="text" class="input" required autocomplete="username" inputmode="email" placeholder="E-mail ou usuário">
          </div>
          <div class="field">
            <label for="password">Senha</label>
            <input id="password" name="password" type="password" class="input" required minlength="8" autocomplete="current-password" placeholder="Sua Senha">
          </div>
          <% if (error != null) { %>
          <div class="error"><%= error %></div>
          <% } %>
          <div class="actions">
            <button type="submit" class="botao botao-primary">Login</button>
            <a href="cadastrotatuador/index.html" class="botao botao-outline">Registrar Tatuador</a>
            <a href="cadastrousuario/index.html" class="botao botao-outline">Registrar Usuário</a>
          </div>
        </form>
      </section>
    </main>
  </body>
</html>

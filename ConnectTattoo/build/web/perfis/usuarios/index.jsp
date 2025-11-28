<%-- 
    Documento   : perfis/usuarios/index.jsp
    Data : 12/11/2025 11:05
    Author     : Victor
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.UsuarioDAO" %>
<%@ page import="model.Usuario" %>
<%@ page import="java.util.List,java.util.Base64" %>
<%
  request.setCharacterEncoding("UTF-8");
  String idStr = request.getParameter("id");
  Usuario usuario = null;
  boolean canEdit = false;
  try{
    int id = Integer.parseInt(idStr);
    UsuarioDAO udao = new UsuarioDAO();
    usuario = udao.obterPorId(id);
    Object role = session.getAttribute("role");
    Integer uid = (Integer) session.getAttribute("usuarioId");
    canEdit = "usuario".equals(role) && uid != null && usuario != null && uid.intValue() == usuario.getId();
  }catch(Exception ignore){}

  
%>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Perfil do Usuário - ConnectTattoo</title>
    <link rel="stylesheet" href="../../assets/css/main.css">
    <style>
      .layout{display:grid;grid-template-columns:35% 50% 15%;gap:16px;align-items:start;padding:16px}
      .perfil-card{display:flex;flex-direction:column;align-items:center;gap:16px;padding:24px;background:#1F1F1F;color:#FFFFFF;border:1px solid #333;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.35);transition:background 180ms ease, box-shadow 180ms ease, transform 120ms ease}
      .perfil-card:hover{box-shadow:0 12px 36px rgba(0,0,0,.5);transform:translateY(-1px)}
      .perfil-photo{width:150px;height:150px;border-radius:50%;object-fit:cover;background:#eaeaea}
      .perfil-name{font-size:1.5rem;font-weight:600;text-align:center}
      .info{display:grid;gap:12px;padding:16px;background:#1F1F1F;color:#FFFFFF;border:1px solid #333;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.35);word-break:break-word;overflow-wrap:anywhere;transition:background 180ms ease, box-shadow 180ms ease, transform 120ms ease}
      .info:hover{box-shadow:0 12px 36px rgba(0,0,0,.5);transform:translateY(-1px)}
      .field-row{display:flex;align-items:center;gap:8px}
      .icon{width:18px;height:18px;display:inline-block}
      .sep{border-top:1px solid #ccc;margin:8px 0}
      @media (max-width:1024px){.layout{grid-template-columns:1fr}}
    </style>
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
          <a href="../../feed/index.jsp" class="brand-link" aria-label="Ir para o feed">
            <img src="../../assets/images/Logo.png" alt="Logo" class="nav-logo" loading="lazy" decoding="async" style="width:36px;height:36px">
          </a>
          <a href="../../feed/index.jsp" class="brand-text">ConnectTattoo</a>
        </div>
        <div class="nav-actions">
          <a href="../../index.jsp?logout=1" class="botao botao-danger" aria-label="Sair">Sair</a>
        </div>
      </div>
    </header>
    <main class="main" role="main">
      <div class="layout" aria-label="Layout 25-50-25">
        <aside>
          <div class="perfil-card">
            <%
              String photoSrc = "../../assets/images/profile-placeholder.jpeg";
              try{ if(usuario != null && usuario.getFoto_perfil() != null){ photoSrc = "data:image/jpeg;base64," + new String(Base64.getEncoder().encode(usuario.getFoto_perfil())); } }catch(Exception _ex){}
            %>
            <img src="<%= photoSrc %>" alt="Foto do Usuário" class="perfil-photo" loading="lazy" decoding="async">
            <div class="perfil-name"><%= usuario != null ? usuario.getNome() : "Usuário" %></div>
            <% if (canEdit) { %>
            <a href="./painel.jsp" class="botao botao-primary">Editar Perfil</a>
            <% } %>
            
          </div>
        </aside>
        <section class="info" aria-labelledby="info-title">
          <h3 id="info-title" class="card-subtitle">Informações Pessoais</h3>
          <div class="field-row" aria-label="Contato">
            <span class="icon" aria-hidden="true">✉️</span>
            <span><%= usuario != null ? usuario.getEmail() : "" %></span>
          </div>
          <div class="field-row" aria-label="Telefone e Sexo">
            <span class="icon" aria-hidden="true">📞</span>
            <span><%= usuario != null ? usuario.getTelefone() : "" %></span>
            <span style="margin-left:8px"><%= usuario != null && usuario.getSexo() != null && !usuario.getSexo().trim().isEmpty() ? usuario.getSexo() : "Sexo não informado" %></span>
          </div>
          <div class="sep"></div>
          <% if (!canEdit) { %>
          <div class="help">Visualização somente leitura</div>
          <% } %>
        </section>
      </div>
    </main>
  </body>
  
</html>

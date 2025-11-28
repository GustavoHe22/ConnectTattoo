<%-- 
    Documento   : post/index.jsp
    Data : 19/11/2025 12:45
    Author     : Breno
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.PostagemDAO,model.DAO.TatuadorDAO,model.Postagem,model.Tatuador,java.util.Base64" %>
<%
    request.setCharacterEncoding("UTF-8");
    String idStr = request.getParameter("id");
    Postagem post = null;
    Tatuador autor = null;
    String imgSrc = "";
    String avatarSrc = "../assets/images/profile-placeholder.jpeg";
    String authorName = "Autor";
    String dateStr = "";
    try{
        if(idStr != null){
            int id = Integer.parseInt(idStr);
            PostagemDAO pdao = new PostagemDAO();
            post = pdao.obterPorId(id);
            if(post != null){
                try{ TatuadorDAO tdao = new TatuadorDAO(); java.util.List tlst = tdao.consulta_geral(); if(tlst!=null){ for(Object o: tlst){ Tatuador t=(Tatuador)o; if(t.getId()==post.getId_tatuador()){ autor=t; break; } } } }catch(Exception _e){}
                authorName = autor != null ? String.valueOf(autor.getNome()) : "Autor";
                try{ if(autor!=null && autor.getFoto_perfil()!=null){ avatarSrc = "data:image/jpeg;base64," + new String(Base64.getEncoder().encode(autor.getFoto_perfil())); } }catch(Exception _ex){}
                String mime = "image/jpeg";
                if(post.getImagem()!=null){ imgSrc = "data:"+mime+";base64," + new String(Base64.getEncoder().encode(post.getImagem())); }
                try{ java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm"); dateStr = sdf.format(post.getData()); }catch(Exception ignore){}
            }
        }
    }catch(Exception ex){ post = null; }
%>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Postagem - ConnectTattoo</title>
    <link rel="stylesheet" href="../assets/css/main.css">
    <style>
      .container{max-width:1200px;margin:0 auto;padding:16px;width:95vw}
      .cabecalho{display:flex;align-items:center;gap:12px;padding:16px;background:#1F1F1F;color:#FFFFFF;border:1px solid #333;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.35)}
      .avatar{width:48px;height:48px;border-radius:50%;object-fit:cover;background:#eaeaea}
      .author{font-weight:600}
      .date{color:#555;font-size:.9rem}
      .media{margin-top:12px;background:#fff;border-radius:12px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,.06)}
      .media img{width:100%;height:auto;display:block}
      .text{padding:12px;background:#fff;color:#000;border-radius:12px;margin-top:12px}
      .comments{margin-top:16px;padding:16px;background:#1F1F1F;color:#FFFFFF;border:1px solid #333;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.35)}
      .comment{display:flex;gap:8px;margin-top:8px}
      .comment .avatar{width:32px;height:32px}
      .comment-body{background:#fff;color:#000;border-radius:8px;padding:8px 10px;flex:1;box-shadow:0 1px 4px rgba(0,0,0,.08)}
      .comment-meta span:first-child{color:#111;font-weight:600}
      .comment-meta span:last-child{color:#666;font-size:.85rem}
      .comment-body > div{color:#000;line-height:1.5}
      .comment-meta{display:flex;justify-content:space-between;color:#555;font-size:.85rem;margin-bottom:4px}
      .new-comment{display:flex;gap:8px;margin-top:12px}
      .fade{opacity:0;transition:opacity .2s}
      .fade.show{opacity:1}
      @media (max-width:768px){ .container{width:100vw;padding:12px} }
    </style>
  </head>
  <body class="fade">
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
        <a href="../feed/index.jsp" class="brand-wrap brand-link" aria-label="Ir para o feed">
          <img src="../assets/images/Logo.png" class="nav-logo" alt="Logotipo" loading="lazy" decoding="async" style="width:36px;height:36px">
          <span class="brand-text">ConnectTattoo</span>
        </a>
        <div class="nav-actions"></div>
      </div>
    </header>
    <main class="main" role="main">
      <div class="container">
        <section id="post" aria-label="Detalhes da Postagem">
          <% if (post == null) { %>
            Post não encontrado
          <% } else { %>
            <div class="cabecalho">
              <img class="avatar" src="<%= avatarSrc %>" alt="Avatar" loading="lazy" decoding="async">
              <div>
                <div class="author"><%= authorName %></div>
                <div class="date"><%= dateStr %></div>
              </div>
            </div>
            <div class="media"><img src="<%= imgSrc %>" alt="Imagem da postagem" loading="lazy" decoding="async"></div>
            <div class="text"><%= post.getDescricao() != null ? post.getDescricao() : "" %></div>
            <div class="comments">
              <h3 class="card-subtitle">Comentários</h3>
              <div>
                <%
                  try{
                    model.DAO.InteracaoDAO idao = new model.DAO.InteracaoDAO();
                    java.util.List inters = idao.listarPorPostagem(post.getId(), 0, 30);
                    model.DAO.UsuarioDAO udao = new model.DAO.UsuarioDAO();
                    java.util.List users = udao.consulta_geral();
                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm");
                    if(inters != null){
                      for(Object io : inters){
                        model.Interacao it = (model.Interacao)io;
                        String nm = "Usuário";
                        String av = "../assets/images/profile-placeholder.jpeg";
                        if(users != null){
                          for(Object uo: users){
                            model.Usuario uu = (model.Usuario)uo;
                            if(uu.getId() == it.getId_usuario()){
                              nm = String.valueOf(uu.getNome());
                              if(uu.getFoto_perfil() != null){ av = "data:image/jpeg;base64," + new String(java.util.Base64.getEncoder().encode(uu.getFoto_perfil())); }
                              break;
                            }
                          }
                        }
                        out.write("<div class=\"comment\">");
                        out.write("<img class=\"avatar\" src=\"" + av + "\" alt=\"Avatar\" loading=\"lazy\" decoding=\"async\" />");
                        out.write("<div class=\"comment-body\">");
                        out.write("<div class=\"comment-meta\"><span>" + nm + "</span><span>" + (it.getData()!=null? sdf.format(it.getData()) : "") + "</span></div>");
                        out.write("<div>" + (it.getComentario()!=null? it.getComentario() : "") + "</div>");
                        out.write("</div></div>");
                      }
                    }
                  }catch(Exception __ex){}
                %>
                <%
                  if ("usuario".equals(session.getAttribute("role"))) {
                %>
                <form method="post" action="../interacao/create.jsp">
                  <input type="hidden" name="id_postagem" value="<%= post.getId() %>">
                  <div class="new-comment">
                    <input type="text" name="comentario" maxlength="150" class="input" placeholder="Adicionar comentário">
                    <button type="submit" class="botao botao-primary">Enviar</button>
                  </div>
                </form>
                <%
                  }
                %>
              </div>
            </div>
          <% } %>
        </section>
      </div>
    </main>
    <script>
      (function(){ document.body.classList.add('show'); })();
    </script>
  </body>
</html>

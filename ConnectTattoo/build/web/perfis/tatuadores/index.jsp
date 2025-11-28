<%-- 
    Documento   : perfis/tatuadores/index.jsp
    Data : 17/11/2025 10:55
    Author     : Gustavo
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.TatuadorDAO,model.DAO.EnderecoDAO,model.DAO.PortfolioDAO,model.DAO.FeedbackDAO,model.DAO.UsuarioDAO" %>
<%@ page import="model.Tatuador,model.Endereco,model.Portfolio,model.Estilo,model.Feedback,model.Usuario" %>
<%@ page import="java.util.List,java.util.Base64,java.util.Date,java.text.SimpleDateFormat" %>
<%
    request.setCharacterEncoding("UTF-8");
    String idStr = request.getParameter("id");
    Tatuador tatuador = null;
    Endereco endereco = null;
    List<Portfolio> items = java.util.Collections.emptyList();
    List<Feedback> feedbacks = null;
    Double feedbackMedia = null;
    if (idStr != null) {
        try {
            int id = Integer.parseInt(idStr);
            TatuadorDAO tdao = new TatuadorDAO();
            List lst = tdao.consulta_geral();
            if (lst != null) {
                for (Object o : lst) { Tatuador tt = (Tatuador) o; if (tt.getId() == id) { tatuador = tt; break; } }
            }
            if (tatuador != null) {
                EnderecoDAO edao = new EnderecoDAO();
                List elst = edao.consulta_geral();
                if (elst != null) {
                    for (Object o : elst) { Endereco e = (Endereco) o; if (e.getId() == tatuador.getId_endereco()) { endereco = e; break; } }
                }
                PortfolioDAO pdao = new PortfolioDAO();
                items = pdao.getPortfoliosByArtist(tatuador.getId());
                try { FeedbackDAO fdao = new FeedbackDAO(); feedbacks = fdao.consulta_por_tatuador(tatuador.getId()); feedbackMedia = fdao.media_por_tatuador(tatuador.getId()); } catch (Exception ignore) {}
            }
            String section = request.getParameter("section");
            if ("portfolio".equalsIgnoreCase(section)) {
                response.setStatus(301);
                response.setHeader("Location", "https://portfolio.connecttattoo.com/artist/" + id);
                return;
            }
        } catch (Exception ex) { tatuador = null; }
    }
    String action = request.getParameter("action");
    if ("POST".equalsIgnoreCase(request.getMethod()) && "addFeedback".equals(action) && tatuador != null) {
        request.setCharacterEncoding("UTF-8");
        String comentario = request.getParameter("comentario");
        String notaStr = request.getParameter("nota");
        Integer nota = null;
        try { int n = Integer.parseInt(notaStr); if (n>=0 && n<=5) nota = n; } catch (Exception ignore) {}
        Long last = (Long) session.getAttribute("lastFeedbackTs");
        long now = System.currentTimeMillis();
        boolean allow = last == null || (now - last) > 8000;
        if (nota != null && allow) {
            try {
                Feedback fb = new Feedback();
                fb.setId_tatuador(tatuador.getId());
                try{
                  String roleCur = (String) session.getAttribute("role");
                  if ("usuario".equals(roleCur)) {
                    Integer uid = (Integer) session.getAttribute("usuarioId");
                    if(uid != null){ UsuarioDAO udao = new UsuarioDAO(); List ulst = udao.consulta_geral(); if(ulst!=null){ for(Object o: ulst){ Usuario uu=(Usuario)o; if(uu.getId()==uid){ fb.setNome_usuario(uu.getNome()); break; } } } }
                  } else if ("tatuador".equals(roleCur)) {
                    Integer tid = (Integer) session.getAttribute("tatuadorId");
                    if(tid != null){ TatuadorDAO tdao2 = new TatuadorDAO(); List tlst = tdao2.consulta_geral(); if(tlst!=null){ for(Object o: tlst){ Tatuador tt=(Tatuador)o; if(tt.getId()==tid){ fb.setNome_usuario(tt.getNome()); break; } } } }
                  }
                }catch(Exception ignore){}
                fb.setMensagem(comentario != null && !comentario.trim().isEmpty() ? comentario.trim() : null);
                fb.setNota(nota);
                fb.setDataCriacao(new Date());
                FeedbackDAO fdao = new FeedbackDAO();
                fdao.cadastrar(fb);
                session.setAttribute("lastFeedbackTs", now);
                feedbacks = fdao.consulta_por_tatuador(tatuador.getId());
                feedbackMedia = fdao.media_por_tatuador(tatuador.getId());
            } catch (Exception ignore) {}
        }
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Perfil do Tatuador - ConnectTattoo</title>
    <link rel="stylesheet" href="../../assets/css/main.css">
    <style>
      .layout{display:grid;grid-template-columns:25% 50% 25%;gap:16px;align-items:start;padding:16px}
      .perfil-sticky{position:sticky;top:16px}
      .perfil-cabecalho{display:flex;flex-direction:column;align-items:center;gap:12px;padding:16px;background:#1F1F1F;color:#FFFFFF;border-radius:12px;box-shadow:0 1px 4px rgba(0,0,0,.06)}
      .perfil-photo{width:150px;height:150px;border-radius:50%;object-fit:cover;background:#eaeaea}
      .perfil-name{font-size:1.5rem;font-weight:600}
      .info{display:grid;gap:12px;padding:16px;background:#1F1F1F !important;border-radius:12px;color:#FFFFFF !important}
      .bio,.address{min-height:40px;padding:8px;border-radius:8px;background:#1F1F1F !important;color:#FFFFFF !important}
      .address{border:1px dashed #444}
      .feed{background:#1F1F1F;color:#FFFFFF;border:1px solid #333;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.35);padding:16px;position:relative;overflow:hidden;transition:background 180ms ease, box-shadow 180ms ease, transform 120ms ease}
      .feed:hover{box-shadow:0 12px 36px rgba(0,0,0,.5);transform:translateY(-1px)}
      .portifolio-grid{display:grid;grid-template-columns:repeat(2, 300px);grid-auto-rows:250px;gap:12px;width:calc(2 * 300px + 12px + 15px);max-width:100%;min-height:250px;box-sizing:border-box;margin:0 auto;background:transparent;border:none;outline:none;box-shadow:none;border-radius:0;visibility:hidden}
      .portifolio-grid .portifolio-item, .portifolio-grid .portifolio-img{visibility:visible}
      .portifolio-item{background:#f6f6f6;border:1px solid #ccd;border-radius:10px;overflow:hidden;width:300px;height:250px}
      .portifolio-img{width:100%;height:100%;object-fit:cover;display:block}
      @media (max-width: 640px){
        .portifolio-grid{grid-template-columns:repeat(1, 300px);width:calc(300px + 15px)}
        .portifolio-item{width:300px;height:250px}
      }
      .zoom-overlay{position:fixed;inset:0;background:rgba(0,0,0,.85);display:none;align-items:center;justify-content:center;z-index:9999;opacity:0;transition:opacity 300ms ease}
      .zoom-overlay.show{display:flex;opacity:1}
      .zoom-content{position:relative;max-width:90vw;max-height:90vh}
      .zoom-img{max-width:90vw;max-height:90vh;transform:translate(0,0) scale(1);transition:transform 300ms ease;transform-origin:center center;image-rendering:auto;cursor:grab}
      .style-section{margin-top:8px;width:100%}
      .style-header{display:flex;align-items:center;gap:8px;font-weight:600}
      .style-chips{display:flex;flex-wrap:wrap;gap:6px;margin-top:6px}
      .chip{background:#fff;color:#111;border:1px solid #ccc;border-radius:16px;padding:4px 10px;font-size:.85rem}
      .star-mini{filter:grayscale(100%) contrast(.6);opacity:.4}
      .star-mini.on{filter:none;opacity:1}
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
          <a href="../../feed/index.jsp" class="brand-link" aria-label="Ir para o feed"><img src="../../assets/images/Logo.png" alt="Logo" class="nav-logo" loading="lazy" decoding="async" style="width:36px;height:36px"></a>
          <a href="../../feed/index.jsp" class="brand-text">ConnectTattoo</a>
        </div>
        <div class="nav-actions">
          <%
            String roleNav = (String) session.getAttribute("role");
            Integer tidNav = (Integer) session.getAttribute("tatuadorId");
            String profileHref = null;
            byte[] avatar = null;
            if ("tatuador".equals(roleNav) && tidNav != null) {
                profileHref = "./index.jsp?id=" + tidNav;
                try{ model.DAO.TatuadorDAO _dao = new model.DAO.TatuadorDAO(); java.util.List lst = _dao.consulta_geral(); if(lst!=null){ for(Object o: lst){ model.Tatuador tt=(model.Tatuador)o; if(tt.getId()==tidNav){ avatar = tt.getFoto_perfil(); break; } } } }catch(Exception _ex){}
            }
            String avatarSrc = avatar!=null? ("data:image/jpeg;base64,"+new String(java.util.Base64.getEncoder().encode(avatar))) : "../../assets/images/profile-placeholder.jpeg";
          %>
          <% if (profileHref != null) { %><a href="<%= profileHref %>" class="botao botao-danger botao-icon"><img src="<%= avatarSrc %>" alt="Avatar" style="width:20px;height:20px;border-radius:50%"> <span>Perfil</span></a><% } %>
          <a href="../../index.jsp?logout=1" class="botao botao-danger" aria-label="Sair">Sair</a>
        </div>
      </div>
    </header>
    <main class="main" role="main">
      <div class="layout" aria-label="Layout 25-50-25">
        <aside>
          <div class="perfil-sticky">
            <div class="perfil-cabecalho">
              <%
                String profilePhotoSrc = "../../assets/images/profile-placeholder.jpeg";
                try{ if(tatuador != null && tatuador.getFoto_perfil() != null){ profilePhotoSrc = "data:image/jpeg;base64," + new String(Base64.getEncoder().encode(tatuador.getFoto_perfil())); } }catch(Exception _ex){}
              %>
              <img src="<%= profilePhotoSrc %>" alt="Foto do Tatuador" class="perfil-photo">
              <div class="perfil-name"><%= tatuador != null ? tatuador.getNome() : "Tatuador" %></div>
              <%
                int mediaRound = 0;
                try{
                  if (feedbackMedia != null) {
                    mediaRound = (int) Math.round(feedbackMedia.doubleValue());
                    if (mediaRound < 0) mediaRound = 0;
                    if (mediaRound > 5) mediaRound = 5;
                  }
                }catch(Exception ignore){}
              %>
              <div class="rating-view" style="display:flex;justify-content:center;gap:6px;align-items:center" aria-hidden="true">
                <% for (int i = 1; i <= 5; i++) { boolean on = i <= mediaRound; %>
                  <img class="star-mini <%= on ? "on" : "" %>" src="../../assets/images/estrela.png" alt="" style="width:18px;height:18px">
                <% } %>
              </div>
              <div id="rating-section" class="rating-input" style="display:flex;flex-direction:column;align-items:center;gap:8px;margin:6px 0">
                <form id="ratingForm" method="post" style="display:flex;flex-direction:column;align-items:center;gap:8px">
                  <input type="hidden" name="action" value="addFeedback">
                  <input type="hidden" name="nota" id="ratingValue">
                  <div id="ratingStars" role="radiogroup" aria-label="Avaliação" style="display:flex;gap:8px">
                    <img class="star" role="radio" tabindex="0" aria-checked="false" data-v="1" src="../../assets/images/estrela.png" alt="1 estrela" style="width:24px;height:24px;opacity:.3">
                    <img class="star" role="radio" tabindex="0" aria-checked="false" data-v="2" src="../../assets/images/estrela.png" alt="2 estrelas" style="width:24px;height:24px;opacity:.3">
                    <img class="star" role="radio" tabindex="0" aria-checked="false" data-v="3" src="../../assets/images/estrela.png" alt="3 estrelas" style="width:24px;height:24px;opacity:.3">
                    <img class="star" role="radio" tabindex="0" aria-checked="false" data-v="4" src="../../assets/images/estrela.png" alt="4 estrelas" style="width:24px;height:24px;opacity:.3">
                    <img class="star" role="radio" tabindex="0" aria-checked="false" data-v="5" src="../../assets/images/estrela.png" alt="5 estrelas" style="width:24px;height:24px;opacity:.3">
                  </div>
                  <button type="submit" class="botao botao-primary" id="confirmRating" disabled>Confirmar</button>
                </form>
              </div>
              <% if ("tatuador".equals(session.getAttribute("role")) && session.getAttribute("tatuadorId") != null && tatuador != null && tatuador.getId() == (Integer)session.getAttribute("tatuadorId")) { %>
              <a href="./painel.jsp?id=<%= tatuador.getId() %>" class="botao botao-primary">Editar Perfil</a>
              <% } %>
              <div class="style-section">
                <div class="style-header"><span>Estilos Especializados</span></div>
                <div class="style-chips">
                  <%
                    java.util.Set<Integer> estiloIds = new java.util.HashSet<>();
                    try{
                      PortfolioDAO _pdao = new PortfolioDAO();
                      if(items != null){ for(Portfolio _p : items){ for(Integer _eid : _pdao.listarEstiloIdsPorPortfolio(_p.getId())) estiloIds.add(_eid); } }
                      List<Estilo> todos = _pdao.listarEstilos();
                      java.util.List<Estilo> selecionados = new java.util.ArrayList<>();
                      for(Estilo es : todos){ if(estiloIds.contains(es.getId())) selecionados.add(es); }
                      selecionados.sort(new java.util.Comparator<Estilo>(){ public int compare(Estilo a, Estilo b){ return String.valueOf(a.getEstilo_tatuagem()).compareToIgnoreCase(String.valueOf(b.getEstilo_tatuagem())); } });
                      for(Estilo es : selecionados){ %>
                        <span class="chip"><%= es.getEstilo_tatuagem() %></span>
                      <% }
                    }catch(Exception __ex){}
                  %>
                </div>
              </div>
            </div>
            <div class="info" style="background:#1F1F1F;color:#FFFFFF">
              <div class="bio" style="background:#1F1F1F;color:#FFFFFF"><%= tatuador != null ? (tatuador.getSexo()!=null? tatuador.getSexo() : "") : "" %></div>
              <div class="address" style="background:#1F1F1F;color:#FFFFFF;border:1px solid #333"><%= endereco != null ? (endereco.getCidade()+"/"+endereco.getUF()) : "" %></div>
            </div>
          </div>
        </aside>
        <section class="feed" aria-labelledby="portfolio-title">
          <h3 id="portfolio-title" class="card-subtitle">Portfólio</h3>
          <div class="actions" style="margin-bottom:8px">
            <%
              boolean canEdit = false;
              try{
                Object roleSec = session.getAttribute("role");
                Integer tidSec = (Integer) session.getAttribute("tatuadorId");
                canEdit = "tatuador".equals(roleSec) && tidSec != null && tatuador != null && tidSec.intValue() == tatuador.getId();
              }catch(Exception _ex){}
            %>
            <% if (canEdit) { %>
              <a href="./editar-portfolio.jsp?id=<%= tatuador.getId() %>" class="botao botao-primary">Editar Portfólio</a>
            <% } %>
          </div>
          <div class="portifolio-grid">
            <% if (items != null) { for (Portfolio p : items) { %>
              <div class="portifolio-item">
                <img class="portifolio-img" src="data:image/jpeg;base64,<%= Base64.getEncoder().encodeToString(p.getImagem()) %>" alt="Imagem <%= p.getId() %>">
              </div>
            <% } } %>
          </div>
          <div id="zoomOverlay" class="zoom-overlay" role="dialog" aria-modal="true" tabindex="-1">
            <div class="zoom-content">
              <img id="zoomImg" class="zoom-img" src="" alt="Imagem ampliada">
            </div>
          </div>
          <script>
            (function(){
              (function(){
                const form = document.getElementById('ratingForm');
                if(form){
                  const stars = form.querySelectorAll('#ratingStars .star');
                  const rating = document.getElementById('ratingValue');
                  const confirm = document.getElementById('confirmRating');
                  let hover = 0;
                  rating.value = 0;
                  function paint(n){ stars.forEach(s=>{ s.style.opacity = (parseInt(s.dataset.v,10) <= n) ? '1' : '.3'; s.setAttribute('aria-checked', (parseInt(s.dataset.v,10) <= n)); }); }
                  function setSelected(n){ rating.value = n; paint(n); confirm.disabled = !(n>=1 && n<=5); }
                  stars.forEach(s=>{
                    s.addEventListener('mouseenter', ()=>{ hover = parseInt(s.dataset.v,10); paint(hover); });
                    s.addEventListener('mouseleave', ()=>{ paint(parseInt(rating.value||'0',10)); });
                    s.addEventListener('click', ()=>{ const v = parseInt(s.dataset.v,10); setSelected(v); });
                    s.addEventListener('keydown', (e)=>{ const cur = parseInt(rating.value||'0',10); if(e.key==='ArrowRight'){ setSelected(Math.min(5, (cur||0)+1)); } else if(e.key==='ArrowLeft'){ setSelected(Math.max(1, (cur||1)-1)); } else if(e.key==='Enter'){ if(!confirm.disabled) form.submit(); } });
                  });
                }
              })();
              const grid=document.querySelector('.portifolio-grid');
              const overlay=document.getElementById('zoomOverlay');
              const img=document.getElementById('zoomImg');
              let scale=1, tx=0, ty=0, baseW=0, baseH=0;
              const minScale=1, maxScale=4;
              let anchorX=0, anchorY=0, hasAnchor=false;
              img.style.transition='transform 300ms cubic-bezier(0.22, 1, 0.36, 1)';
              function clamp(){
                if(scale<=1){ tx=0; ty=0; return; }
                const maxTx = (baseW*(scale-1))/(2*scale);
                const maxTy = (baseH*(scale-1))/(2*scale);
                if(tx >  maxTx) tx =  maxTx; if(tx < -maxTx) tx = -maxTx;
                if(ty >  maxTy) ty =  maxTy; if(ty < -maxTy) ty = -maxTy;
              }
              function apply(){ clamp(); img.style.transform='translate('+tx+'px,'+ty+'px) scale('+scale+')'; }
              function open(src, alt){ img.src=src; img.alt=alt||'Imagem'; scale=minScale; tx=0; ty=0; hasAnchor=false; overlay.classList.add('show'); overlay.style.display='flex'; document.body.style.overflow='hidden'; setTimeout(function(){ const r=img.getBoundingClientRect(); baseW=r.width; baseH=r.height; apply(); overlay.focus(); },0); }
              function close(){ overlay.classList.remove('show'); document.body.style.overflow=''; setTimeout(function(){ overlay.style.display='none'; img.src=''; },300); }
              function setAnchorFromEvent(e){ const r=img.getBoundingClientRect(); const cx=r.left + r.width/2; const cy=r.top + r.height/2; anchorX = e.clientX - cx; anchorY = e.clientY - cy; hasAnchor=true; }
              function zoomTo(next){ next = Math.max(minScale, Math.min(maxScale, next)); const delta = next - scale; if(!hasAnchor){ anchorX=0; anchorY=0; }
                tx -= anchorX * delta; ty -= anchorY * delta; scale = next; apply(); }
              grid.addEventListener('click', function(e){ const t=e.target.closest('.portifolio-img'); if(!t) return; open(t.src, t.alt); });
              overlay.addEventListener('click', function(e){ if(e.target===overlay) close(); });
              document.addEventListener('keydown', function(e){ if(e.key==='Escape') close(); });
              img.addEventListener('click', function(e){ setAnchorFromEvent(e); zoomTo(scale===minScale ? 2 : minScale); });
              overlay.addEventListener('wheel', function(e){ e.preventDefault(); const d = e.deltaY>0 ? -0.2 : 0.2; zoomTo(scale + d); }, {passive:false});
            })();
          </script>
        </section>
        <aside class="feed">
          <h3 class="card-subtitle">Contato</h3>
          <%
            String telRaw = (tatuador != null ? tatuador.getTelefone() : null);
            String telDigits = (telRaw != null ? telRaw.replaceAll("[^0-9]", "") : null);
            boolean waValid = (telDigits != null && telDigits.matches("\\d{11}"));
            String waLink = waValid ? ("https://wa.me/55" + telDigits) : null;
            String waDisplay = "";
            if (waValid) {
              String ddd = telDigits.substring(0,2);
              String num = telDigits.substring(2);
              waDisplay = "(" + ddd + ") " + num.substring(0,5) + "-" + num.substring(5);
            }
          %>
          <% if (waValid) { %>
          <a href="<%= waLink %>" target="_blank" rel="noopener" class="botao botao-outline" style="display:flex;align-items:center;gap:8px;justify-content:flex-start">
            <img src="../../assets/images/whatsapp.png" alt="WhatsApp" style="width:20px;height:20px" loading="lazy" decoding="async">
            <span><%= waDisplay %></span>
          </a>
          <% } else { %>
          <div class="help">Número de WhatsApp inválido</div>
          <% } %>
        </aside>
      </div>
    </main>
  </body>
</html>

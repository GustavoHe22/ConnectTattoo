<%-- 
    Documento   : perfis/tatuadores/editar-portfolio.jsp
    Data : 16/11/2025 14:10
    Author     : Breno
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.PortfolioDAO,model.DAO.TatuadorDAO,model.Portfolio,model.Tatuador,model.Estilo,java.util.List,java.util.Base64" %>
<%
    request.setCharacterEncoding("UTF-8");
    Object role = session.getAttribute("role");
    Integer ownerId = (Integer) session.getAttribute("tatuadorId");
    String idStr = request.getParameter("id");
    int tatId = 0;
    try { tatId = Integer.parseInt(idStr); } catch (Exception ex) { }
    if (!"tatuador".equals(role) || ownerId == null || ownerId.intValue() != tatId) {
        response.sendRedirect("./index.jsp?id=" + idStr);
        return;
    }
    String action = request.getParameter("action");
    String msg = null;
    PortfolioDAO dao = new PortfolioDAO();
    List<Portfolio> items = java.util.Collections.emptyList();
    try { items = dao.getPortfoliosByArtist(tatId); } catch (Exception ex) { items = java.util.Collections.emptyList(); }
    List<Estilo> estilos = java.util.Collections.emptyList();
    try { estilos = dao.listarEstilos(); } catch (Exception ex) { estilos = java.util.Collections.emptyList(); }

    if ("POST".equalsIgnoreCase(request.getMethod()) && "add".equals(action)) {
        try {
            java.util.Enumeration<?> names = request.getParameterNames();
            int countAdded = 0;
            int total = items != null ? items.size() : 0;
            String[] estilosAdd = request.getParameterValues("estilos");
            java.util.List<Integer> estilosSelecionadosAdd = new java.util.ArrayList<>();
            if(estilosAdd != null){ for(String s : estilosAdd){ try{ estilosSelecionadosAdd.add(Integer.parseInt(s)); }catch(Exception _e){} } }
            while (names.hasMoreElements()) {
                String n = (String) names.nextElement();
                if (n != null && n.startsWith("img")) {
                    String b64 = request.getParameter(n);
                    String mime = request.getParameter(n+"_type");
                    String sizeStr = request.getParameter(n+"_size");
                    int size = 0; try{ size = Integer.parseInt(sizeStr); }catch(Exception _){ }
                    boolean okType = "image/jpeg".equals(mime) || "image/png".equals(mime);
                    boolean okSize = size <= 5*1024*1024;
                    if (b64 != null && !b64.isEmpty() && okType && okSize && (total + countAdded) < 12) {
                        byte[] data = java.util.Base64.getDecoder().decode(b64);
                        int newId = dao.inserirERetornarId(ownerId, "", data);
                        if (newId > 0) {
                            if(!estilosSelecionadosAdd.isEmpty()){
                                try{ dao.substituirEstilosDoPortfolio(newId, estilosSelecionadosAdd); }catch(Exception __e){}
                            }
                            countAdded++;
                        }
                    }
                }
            }
            msg = countAdded > 0 ? ("Adicionadas "+countAdded+" foto(s)") : "Nenhuma foto adicionada";
            items = dao.getPortfoliosByArtist(tatId);
        } catch (Exception ex) { msg = "Erro ao adicionar"; }
    }

    if ("POST".equalsIgnoreCase(request.getMethod()) && "delete".equals(action)) {
        try {
            int pid = Integer.parseInt(request.getParameter("pid"));
            boolean ok = dao.excluir(pid, ownerId);
            msg = ok ? "Excluída" : "Falha ao excluir";
            items = dao.getPortfoliosByArtist(tatId);
        } catch (Exception ex) { msg = "Erro ao excluir"; }
    }

    if ("POST".equalsIgnoreCase(request.getMethod()) && "reorder".equals(action)) {
        try {
            String order = request.getParameter("order");
            if (order != null && !order.trim().isEmpty()) {
                String[] parts = order.split(",");
                java.util.List<Integer> ids = new java.util.ArrayList<>();
                for (String s : parts) { try{ ids.add(Integer.parseInt(s.trim())); }catch(Exception _){ } }
                if (items != null && ids.size() == items.size() && ids.size() > 0 && ids.size() <= 12) {
                    boolean ok = true;
                    java.util.List<Portfolio> srcs = new java.util.ArrayList<>();
                    for (Integer id : ids) {
                        Portfolio p = dao.getPortfolioById(id);
                        if (p == null || p.getImagem() == null) { ok = false; break; }
                        srcs.add(p);
                    }
                    if (ok) {
                        for (int i = 0; i < items.size(); i++) {
                            Portfolio dst = items.get(i);
                            Portfolio src = srcs.get(i);
                            Portfolio updated = new Portfolio();
                            updated.setId(dst.getId());
                            updated.setId_tatuador(dst.getId_tatuador());
                            updated.setNome_tatuador(dst.getNome_tatuador());
                            updated.setImagem(src.getImagem());
                            boolean u = dao.updatePortfolio(updated);
                            boolean es = dao.copiarEstilos(src.getId(), dst.getId());
                            if (!u || !es) { ok = false; break; }
                        }
                    }
                    if (ok) {
                        items = dao.getPortfoliosByArtist(tatId);
                        msg = "Ordem atualizada";
                    } else {
                        msg = "Falha ao reordenar";
                    }
                } else {
                    msg = "Lista inválida";
                }
            }
        } catch (Exception ex) { msg = "Erro ao reordenar"; }
    }

    if ("POST".equalsIgnoreCase(request.getMethod()) && "set-styles-global".equals(action)) {
        try {
            String[] sel = request.getParameterValues("estilos");
            java.util.List<Integer> eids = new java.util.ArrayList<>();
            if(sel != null){ for(String s : sel){ try{ eids.add(Integer.parseInt(s)); }catch(Exception _e){} } }
            boolean okAll = true;
            for(Portfolio pIt : items){ boolean ok = dao.substituirEstilosDoPortfolio(pIt.getId(), eids); if(!ok) { okAll = false; break; } }
            msg = okAll ? "Estilos do portfólio atualizados" : "Falha ao atualizar estilos";
            items = dao.getPortfoliosByArtist(tatId);
        } catch (Exception ex) { msg = "Erro ao atualizar estilos"; }
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Editar Portfólio</title>
    <link rel="stylesheet" href="../../assets/css/main.css">
    <style>
      .container{max-width:1100px;margin:0 auto;padding:16px}
      .grid{display:grid;grid-template-columns:1fr 1fr;gap:16px}
      .card{background:#C4C4C4;border-radius:12px;box-shadow:0 1px 4px rgba(0,0,0,.06);padding:16px}
      .gallery{display:grid;grid-template-columns:repeat(auto-fill,minmax(160px,1fr));gap:10px}
      .thumb{position:relative;background:#fff;border-radius:8px;overflow:hidden}
      .thumb img{width:100%;height:140px;object-fit:cover;display:block}
      .thumb .actions{position:absolute;top:8px;right:8px;display:flex;gap:6px}
      .draggable{cursor:grab}
      .drag-over{outline:2px dashed #888}
      @media (max-width:768px){.grid{grid-template-columns:1fr}}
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
          <a href="./index.jsp?id=<%= tatId %>" class="botao botao-danger">Ver Perfil</a>
        </div>
      </div>
    </header>
    <main class="main" role="main">
      <div class="container">
        <div class="grid">
          <section class="card">
            <h3 class="card-subtitle">Adicionar Fotos</h3>
            <input id="files" type="file" multiple accept="image/jpeg,image/png" class="input">
            <div class="actions" style="margin-top:8px"><button id="addBtn" class="botao botao-primary" type="button" aria-label="Adicionar">Adicionar</button></div>
            <div class="actions" style="margin-top:12px">
              <form id="stylesForm" method="post" action="editar-portfolio.jsp?id=<%= tatId %>">
                <input type="hidden" name="action" value="set-styles-global">
                <div style="display:flex;flex-wrap:wrap;gap:8px">
                  <% 
                    java.util.Set<Integer> selectedGlobal = new java.util.HashSet<>();
                    try{
                      if(items!=null){ for(Portfolio pSel: items){ for(Integer eid : dao.listarEstiloIdsPorPortfolio(pSel.getId())) selectedGlobal.add(eid); } }
                    }catch(Exception _ex){}
                  %>
                  <% for(Estilo es : estilos){ boolean chk = selectedGlobal.contains(es.getId()); %>
                    <label style="display:inline-flex;align-items:center;gap:6px"><input type="checkbox" name="estilos" value="<%= es.getId() %>" <%= chk?"checked":"" %> ><span><%= es.getEstilo_tatuagem() %></span></label>
                  <% } %>
                </div>
                <div style="margin-top:8px;display:flex;gap:8px">
                  <button class="botao botao-primary" type="submit" aria-label="Salvar estilos">Salvar Estilos do Portfólio</button>
                  <a class="botao botao-outline" href="./index.jsp?id=<%= tatId %>" aria-label="Cancelar">Cancelar</a>
                </div>
              </form>
            </div>
            <% if (msg != null) { %><div class="help"><%= msg %></div><% } %>
          </section>
          <section class="card">
            <h3 class="card-subtitle">Meu Portfólio</h3>
            <div id="gallery" class="gallery" aria-live="polite">
              <% if (items != null) { for (Portfolio p : items) { %>
                <div class="thumb draggable" draggable="true" data-id="<%= p.getId() %>">
                  <img src="data:image/jpeg;base64,<%= Base64.getEncoder().encodeToString(p.getImagem()) %>" alt="Imagem <%= p.getId() %>">
                  <div class="actions">
                    <form method="post" action="editar-portfolio.jsp?id=<%= tatId %>" onsubmit="return confirm('Excluir esta foto?')">
                      <input type="hidden" name="action" value="delete">
                      <input type="hidden" name="pid" value="<%= p.getId() %>">
                      <button class="botao botao-outline" type="submit" aria-label="Excluir">Excluir</button>
                    </form>
                  </div>
                  
                </div>
              <% } } %>
            </div>
            <div class="actions" style="margin-top:8px">
              <form id="reorderForm" method="post" action="editar-portfolio.jsp?id=<%= tatId %>">
                <input type="hidden" name="action" value="reorder">
                <input type="hidden" id="orderInput" name="order" value="">
                <button id="saveOrder" class="botao botao-primary" type="submit" aria-label="Salvar ordem">Salvar Ordem</button>
              </form>
            </div>
          </section>
        </div>
      </div>
    </main>
    <script>
      (function(){
        const files = document.getElementById('files');
        const addBtn = document.getElementById('addBtn');
        const gallery = document.getElementById('gallery');
        const stylesForm = document.getElementById('stylesForm');
        const reorderForm = document.getElementById('reorderForm');
        const orderInput = document.getElementById('orderInput');
        function toBase64(file){
          return new Promise(function(resolve, reject){ const r = new FileReader(); r.onload = function(){ try{ const s = String(r.result); const i = s.indexOf(','); resolve(i>=0 ? s.slice(i+1) : s); }catch(e){ reject(e); } }; r.onerror = reject; r.readAsDataURL(file); });
        }
        function accept(file){ const okType = ['image/jpeg','image/png'].includes(file.type); const okSize = file.size <= 5*1024*1024; return okType && okSize; }
        addBtn.addEventListener('click', async function(){
          const list = Array.from(files.files||[]);
          if(list.length===0){ alert('Selecione imagens'); return; }
          const current = gallery.querySelectorAll('.thumb').length;
          if(current + list.length > 12){ alert('Máximo de 12 fotos'); return; }
          const form = document.createElement('form'); form.method='post'; form.action='editar-portfolio.jsp?id=<%= tatId %>';
          const act = document.createElement('input'); act.type='hidden'; act.name='action'; act.value='add'; form.appendChild(act);
          for(let i=0;i<list.length;i++){
            const f=list[i]; if(!accept(f)){ alert('Arquivo inválido: '+(f.name||'')); return; }
            const b64 = await toBase64(f);
            const inp = document.createElement('input'); inp.type='hidden'; inp.name='img'+(i+1); inp.value=b64; form.appendChild(inp);
            const mt = document.createElement('input'); mt.type='hidden'; mt.name='img'+(i+1)+'_type'; mt.value=f.type; form.appendChild(mt);
            const sz = document.createElement('input'); sz.type='hidden'; sz.name='img'+(i+1)+'_size'; sz.value=f.size; form.appendChild(sz);
          }
          Array.from(stylesForm.querySelectorAll('input[name="estilos"]:checked')).forEach(cb=>{
            const e = document.createElement('input'); e.type='hidden'; e.name='estilos'; e.value=cb.value; form.appendChild(e);
          });
          document.body.appendChild(form); form.submit();
        });
        let dragSrc = null;
        gallery.addEventListener('dragstart', function(e){ const t=e.target.closest('.draggable'); if(!t) return; dragSrc=t; t.classList.add('dragging'); e.dataTransfer.effectAllowed='move'; });
        gallery.addEventListener('dragend', function(e){ const t=e.target.closest('.draggable'); if(!t) return; t.classList.remove('dragging'); });
        gallery.addEventListener('dragover', function(e){ e.preventDefault(); const t=e.target.closest('.draggable'); if(!t||t===dragSrc) return; t.classList.add('drag-over'); });
        gallery.addEventListener('dragleave', function(e){ const t=e.target.closest('.draggable'); if(!t) return; t.classList.remove('drag-over'); });
        gallery.addEventListener('drop', function(e){ e.preventDefault(); const t=e.target.closest('.draggable'); if(!t||t===dragSrc) return; t.classList.remove('drag-over'); gallery.insertBefore(dragSrc, t); });
        reorderForm.addEventListener('submit', function(e){ const ids=Array.from(gallery.querySelectorAll('.draggable')).map(el=>el.getAttribute('data-id')); orderInput.value = ids.join(','); });
      })();
    </script>
  </body>
 </html>

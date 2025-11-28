<%-- 
    Documento   : feed/index.jsp
    Data : 11/11/2025 10:12
    Author     : Gustavo
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.PostagemDAO,model.DAO.TatuadorDAO,model.DAO.InteracaoDAO,model.DAO.UsuarioDAO,model.DAO.PortfolioDAO,model.Postagem,model.Tatuador,model.Interacao,model.Usuario,model.Portfolio,model.Estilo,java.util.Base64,java.util.List" %>
<!DOCTYPE html>
<html lang="pt-BR">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Feed - ConnectTattoo</title>
        <link rel="stylesheet" href="../assets/css/main.css">
        <style>
            .site-cabecalho{position:fixed;top:0;left:0;right:0;z-index:1002;background:#1A1A1A}
            .barra-superior{position:fixed;left:0;right:0;background:#1A1A1A;z-index:1001;box-shadow:0 1px 6px rgba(0,0,0,.15);padding:8px 12px;display:flex;align-items:center;gap:12px;height:56px}
            .pesquisa{flex:1;display:flex;gap:8px;position:relative}
            .pesquisa input{width:100%;padding:8px 12px 8px 36px;border:1px solid #ddd;border-radius:8px;background:#fff;color:#000;transition:border-color 150ms ease, box-shadow 150ms ease;background-image:url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='18' height='18' viewBox='0 0 24 24' fill='%23000'><path d='M21 19l-4.35-4.35A7.5 7.5 0 1015 16.5L19.35 20.85 21 19zM4.5 10.5a6 6 0 1112 0 6 6 0 01-12 0z'/></svg>");background-repeat:no-repeat;background-position:10px center;background-size:18px 18px}
            .pesquisa input::placeholder{color:#555}
            .pesquisa input:focus{border-color:var(--accent);box-shadow:0 0 0 3px rgba(192,0,0,0.25);outline:none}
            .pesquisa select{min-width:160px;padding:8px 12px;border:1px solid #ddd;border-radius:8px;background:#fff;color:#000}
            .sugestoes{position:absolute;top:42px;left:0;right:0;background:#fff;border:1px solid #ddd;border-radius:8px;box-shadow:0 4px 12px rgba(0,0,0,.12);max-height:300px;overflow:auto;display:none}
            .sugestoes.open{display:block}
            .suggestion-item{display:flex;gap:8px;align-items:center;padding:8px 10px;border-bottom:1px solid #f0f0f0;cursor:pointer}
            .suggestion-item:last-child{border-bottom:none}
            .suggestion-item:hover{background:#f7faff}
            .suggestion-item .avatar{width:28px;height:28px;border-radius:50%;object-fit:cover;background:#eaeaea}
            .sugestoes{color:#111}
            .suggestion-item{color:#111}
            .suggestion-item .name{font-weight:600;color:#111}
            .chips{display:flex;gap:6px;flex-wrap:wrap}
            .chip{display:inline-block;padding:3px 8px;border-radius:12px;background:#eef2ff;color:#1f3a8a;font-size:.75rem}
            .layout{display:grid;grid-template-columns:1fr minmax(280px,800px) 1fr;gap:16px;padding:16px}
            .feed{background:#1F1F1F;color:#FFFFFF;border:1px solid #333;border-radius:12px;box-shadow:0 10px 30px rgba(0,0,0,.35);padding:16px;transition:background 180ms ease, box-shadow 180ms ease, transform 120ms ease}
            .feed:hover{box-shadow:0 12px 36px rgba(0,0,0,.5);transform:translateY(-1px)}
            .postagem{background:#fff;border-radius:10px;margin-bottom:12px;overflow:hidden;box-shadow:0 1px 4px rgba(0,0,0,.06)}
            .postagem-header{display:flex;align-items:center;gap:10px;padding:12px}
            .avatar{width:36px;height:36px;border-radius:50%;object-fit:cover;background:#eaeaea}
            .author{font-weight:600;color:#111}
            .author-link, .comment-author-link{color:#111;text-decoration:none}
            .comment-author-link{font-weight:600}
            .author-link:visited, .comment-author-link:visited{color:#111}
            .author-link:hover, .author-link:focus, .comment-author-link:hover, .comment-author-link:focus{text-decoration:underline}
            .avatar-link{display:inline-flex}
            .avatar-link:focus{outline:2px solid #c00000;outline-offset:2px;border-radius:50%}
            .postagem-img{width:100%;height:auto;display:block}
            .postagem-body{padding:12px;background:#fff;color:#000;max-height:none;opacity:1;overflow:visible}
            .postagem-actions{display:none}
            .comments{padding:12px;border-top:1px solid #eee}
            .comment{display:flex;gap:8px;margin-top:8px}
            .comment .avatar{width:24px;height:24px}
            .comment-body{background:#fff;color:#000;padding:8px 10px;border-radius:8px;flex:1;box-shadow:0 1px 4px rgba(0,0,0,.08)}
            .comment-meta{display:flex;justify-content:space-between;align-items:center;margin-bottom:4px}
            .comment-meta span:first-child{color:#111;font-weight:600}
            .comment-meta span:last-child{color:#666;font-size:.85rem}
            .comment-body > div{color:#000;line-height:1.45}
            .nova-postagem{position:fixed;bottom:24px;right:24px;z-index:1002}
            .loading{display:none;text-align:center;padding:12px}
            .loading.show{display:block}
            @media (max-width:768px){.layout{grid-template-columns:1fr;}.settings{top:60px}}
        </style>
    </head>
    <body>
        <header class="site-cabecalho">
            <style>
                .cabecalho-bar{display:flex;justify-content:space-between;align-items:center}
                .marca-container{display:flex;align-items:center;gap:8px}
                .marca-container .brand-text{font-size:.9rem;color:var(--accent)}
                .acao-nav{display:flex;gap:8px}
                .acao-nav .botao:not(.botao-danger){padding:6px 10px;border-radius:8px;border:1px solid #ccc;background:#fff;color:#000}
                .acao-nav .botao:hover{background:#f2f2f2}
                .acao-nav .botao:active{transform:scale(.98)}
                @media (max-width:768px){.brand-text{display:none}.acao-nav .botao:not(.botao-danger){padding:6px 8px}}
            </style>
            <div class="container cabecalho-bar">
                <div class="marca-container">
                    <a href="../feed/index.jsp" class="brand-link" aria-label="Ir para o feed"><img src="../assets/images/Logo.png" class="nav-logo" alt="Logotipo" loading="lazy" decoding="async" style="width:36px;height:36px"></a>
                    <a href="../feed/index.jsp" class="brand-text">ConnectTattoo</a>
                </div>
                <div class="acao-nav">
                    <%
                        String roleNav = (String) session.getAttribute("role");
                        Integer tidNav = (Integer) session.getAttribute("tatuadorId");
                        Integer uidNav = (Integer) session.getAttribute("usuarioId");
                        String profileHref = null;
                        byte[] avatar = null;
                        if ("tatuador".equals(roleNav) && tidNav != null) {
                            profileHref = "../perfis/tatuadores/index.jsp?id=" + tidNav;
                            try{ model.DAO.TatuadorDAO _dao = new model.DAO.TatuadorDAO(); java.util.List lst = _dao.consulta_geral(); if(lst!=null){ for(Object o: lst){ model.Tatuador tt=(model.Tatuador)o; if(tt.getId()==tidNav){ avatar = tt.getFoto_perfil(); break; } } } }catch(Exception _ex){}
                        } else if ("usuario".equals(roleNav) && uidNav != null) {
                            profileHref = "../perfis/usuarios/index.jsp?id=" + uidNav;
                            try{ model.DAO.UsuarioDAO _dao2 = new model.DAO.UsuarioDAO(); java.util.List lst2 = _dao2.consulta_geral(); if(lst2!=null){ for(Object o: lst2){ model.Usuario uu=(model.Usuario)o; if(uu.getId()==uidNav){ avatar = uu.getFoto_perfil(); break; } } } }catch(Exception _ex){}
                        }
                        String avatarSrc = avatar!=null? ("data:image/jpeg;base64,"+new String(java.util.Base64.getEncoder().encode(avatar))) : "../assets/images/profile-placeholder.jpeg";
                    %>
        <% if (profileHref != null) { %><a href="<%= profileHref %>" class="botao botao-danger botao-icon"><img src="<%= avatarSrc %>" alt="Avatar" style="width:20px;height:20px;border-radius:50%"> <span>Perfil</span></a><% } %>
                    <a href="../index.jsp?logout=1" class="botao botao-danger" aria-label="Sair">Sair</a>
                </div>
            </div>
        </header>
        <script>(function(){})()</script>
        <div class="barra-superior">
            <div class="pesquisa" role="search">
              <input id="tatSearch" type="text" placeholder="Buscar tatuador" aria-label="Buscar tatuador" aria-expanded="false" autocomplete="off">
              <select id="styleFilter" aria-label="Filtrar por estilo">
                <option value="">Todos os estilos</option>
              </select>
              <div id="suggestions" class="sugestoes" role="listbox" aria-label="Sugestões de tatuadores"></div>
              <input id="search" type="text" style="display:none" aria-hidden="true">
              <button id="searchBtn" class="botao botao-outline" style="display:none" aria-hidden="true">Buscar</button>
            </div>
        </div>
        <main class="main" role="main">
            <div class="layout" aria-label="Layout centralizado">
                <div></div>
                <section class="feed" aria-labelledby="feed-title">
                    <h3 id="feed-title" class="card-subtitle">Feed de Postagens</h3>
                    <div id="posts"></div>
                    <div id="loading" class="loading">Carregando...</div>
                    <div id="sentinel" style="height:24px"></div>
                </section>
                <div></div>
            </div>
        </main>
        <div class="nova-postagem" id="novopost" style="display:none"><button class="botao botao-primary botao-icon" style="padding:12px 16px"><span style="font-size:18px">✚</span><span>Nova Postagem</span></button></div>
        <div class="modal" id="imgModal" aria-hidden="true" role="dialog">
            <button class="fechar-modal" id="modalClose" aria-label="Fechar">Fechar</button>
            <div class="conteudo-modal"><img class="imagem-modal" id="modalImg" alt="Visualização"></div>
        </div>
        <div id="ctx" style="display:none" data-cancreate="<%= "tatuador".equals(session.getAttribute("role")) ? "1" : "0" %>"></div>
        <%
            StringBuilder jsonTatuadores = new StringBuilder();
            StringBuilder jsonEstilos = new StringBuilder();
            jsonTatuadores.append("[");
            java.util.Set<String> estilosUsados = new java.util.LinkedHashSet<>();
            try{
                TatuadorDAO daoTatuador = new TatuadorDAO();
                List tatuadores = daoTatuador.consulta_geral();
                PortfolioDAO daoPortfolio = new PortfolioDAO();
                java.util.List<Estilo> listaEstilos = daoPortfolio.listarEstilos();
                java.util.Map<Integer,String> mapaEstilos = new java.util.HashMap<>();
                for(Estilo estilo : listaEstilos){ mapaEstilos.put(estilo.getId(), String.valueOf(estilo.getEstilo_tatuagem())); }
                boolean primeiroTatuador = true;
                if(tatuadores != null){
                    for(Object objeto : tatuadores){
                        Tatuador tatuador = (Tatuador) objeto;
                        String avatarUrl = "../assets/images/profile-placeholder.jpeg";
                        try{ if(tatuador.getFoto_perfil()!=null){ avatarUrl = "data:image/jpeg;base64," + new String(java.util.Base64.getEncoder().encode(tatuador.getFoto_perfil())); } }catch(Exception exAvatar){}
                        java.util.Set<String> estilosDoTatuador = new java.util.LinkedHashSet<>();
                        try{
                            java.util.List<Portfolio> portfolios = daoPortfolio.getPortfoliosByArtist(tatuador.getId());
                            if(portfolios != null){
                                for(Portfolio portfolio : portfolios){
                                    java.util.List<Integer> idsEstilos = daoPortfolio.listarEstiloIdsPorPortfolio(portfolio.getId());
                                    for(Integer idEstilo : idsEstilos){ String nomeEstilo = mapaEstilos.get(idEstilo); if(nomeEstilo != null){ estilosDoTatuador.add(nomeEstilo); estilosUsados.add(nomeEstilo); } }
                                }
                            }
                        }catch(Exception exEstilos){}
                        if(!primeiroTatuador) jsonTatuadores.append(","); primeiroTatuador=false;
                        jsonTatuadores.append("{")
                               .append("\"id\":").append(tatuador.getId())
                               .append(",\"name\":\"").append(String.valueOf(tatuador.getNome()).replace("\\","\\\\").replace("\"","\\\"").replace("'","\\'"))
                               .append("\",")
                               .append("\"avatar\":\"").append(avatarUrl).append("\",")
                               .append("\"styles\":[");
                        boolean primeiroEstilo = true; for(String nomeEstilo : estilosDoTatuador){ if(!primeiroEstilo) jsonTatuadores.append(","); primeiroEstilo=false; jsonTatuadores.append("\"").append(nomeEstilo.replace("\"","\\\"")).append("\""); }
                        jsonTatuadores.append("]}");
                    }
                }
            }catch(Exception exGeral){ }
            jsonTatuadores.append("]");
            jsonEstilos.append("["); boolean primeiroEstiloLista = true; for(String nomeEstilo : estilosUsados){ if(!primeiroEstiloLista) jsonEstilos.append(","); primeiroEstiloLista=false; jsonEstilos.append("\"").append(nomeEstilo.replace("\"","\\\"")).append("\""); } jsonEstilos.append("]");
        %>
        <%
            out.write("<script>window.__tatSearchData = ");
            out.write(jsonTatuadores.toString());
            out.write("; window.__styleOptions = ");
            out.write(jsonEstilos.toString());
            out.write(";</script>");
        %>
        <%
            StringBuilder __json = new StringBuilder();
            __json.append("[");
            try{
                List<Postagem> _lst = null;
                try{ _lst = new PostagemDAO().listarTodos(0, 24); }catch(Exception __e){ _lst = java.util.Collections.emptyList(); }
                boolean first = true;
                for(Postagem _p : _lst){
                    String _author = "Tatuador";
                    String _avatarSrc = "../assets/images/profile-placeholder.jpeg";
                    try{ TatuadorDAO _tdao = new TatuadorDAO(); java.util.List _tlst = _tdao.consulta_geral(); if(_tlst!=null){ for(Object _o : _tlst){ Tatuador _tt = (Tatuador)_o; if(_tt.getId()==_p.getId_tatuador()){ _author = String.valueOf(_tt.getNome()); if(_tt.getFoto_perfil()!=null){ _avatarSrc = "data:image/jpeg;base64," + new String(Base64.getEncoder().encode(_tt.getFoto_perfil())); } break; } } } }catch(Exception _x){}
                    String _imgSrc = ""; String _mime = "image/jpeg"; 
                    try{ Postagem _full = new PostagemDAO().obterPorId(_p.getId()); if(_full!=null){ if(_full.getImagem()!=null){ _imgSrc = "data:"+_mime+";base64," + new String(Base64.getEncoder().encode(_full.getImagem())); } } }catch(Exception _y){}
                    StringBuilder _comments = new StringBuilder(); _comments.append("["); boolean _fc = true;
                    try{ List<Interacao> _ics = new InteracaoDAO().listarPorPostagem(_p.getId(), 0, 20); if(_ics!=null){ for(Interacao _i : _ics){
                        String _uName = "Usuário"; String _uAvatar = "../assets/images/profile-placeholder.jpeg";
                        try{ UsuarioDAO _udao = new UsuarioDAO(); java.util.List _ulst = _udao.consulta_geral(); if(_ulst!=null){ for(Object _uo : _ulst){ Usuario _uu = (Usuario)_uo; if(_uu.getId()==_i.getId_usuario()){ _uName = String.valueOf(_uu.getNome()); if(_uu.getFoto_perfil()!=null){ _uAvatar = "data:image/jpeg;base64," + new String(Base64.getEncoder().encode(_uu.getFoto_perfil())); } break; } } } }catch(Exception _e){}
                        String _ct = _i.getComentario()!=null ? _i.getComentario().replace("\\","\\\\").replace("\"","\\\"").replace("'","\\'") : "";
                        if(!_fc) _comments.append(","); _fc=false;
                    _comments.append("{\"author\":\"").append(_uName.replace("\\","\\\\").replace("\"","\\\"").replace("'","\\'")).append("\"")
                                 .append(",\"avatar\":\"").append(_uAvatar).append("\"")
                                 .append(",\"text\":\"").append(_ct).append("\"")
                                 .append(",\"uid\":").append(_i.getId_usuario())
                                 .append(",\"ts\":").append(_i.getData()!=null? _i.getData().getTime(): System.currentTimeMillis()).append("}");
                    } } }catch(Exception _z){}
                    _comments.append("]");
                    String _desc = _p.getDescricao()!=null ? _p.getDescricao().replace("\\","\\\\").replace("\"","\\\"").replace("'","\\'") : "";
                    if(!first) __json.append(","); first = false;
                    __json.append("{\"id\":").append(_p.getId())
                          .append(",\"tid\":").append(_p.getId_tatuador())
                          .append(",\"author\":\"").append(_author.replace("\\","\\\\").replace("\"","\\\"").replace("'","\\'"))
                          .append("\"")
                          .append(",\"avatar\":\"").append(_avatarSrc).append("\"")
                          .append(",\"img\":\"").append(_imgSrc).append("\"")
                          .append(",\"text\":\"").append(_desc).append("\"")
                          .append(",\"comments\":").append(_comments.toString()).append("}");
                }
            }catch(Exception ignore){}
            __json.append("]");
        %>
        <%
            out.write("<script>window.__serverPosts = ");
            out.write(__json.toString());
            out.write(";</script>");
        %>
        <script>
            (function(){
                const tatInput = document.getElementById('tatSearch');
                const styleSel = document.getElementById('styleFilter');
                const sugg = document.getElementById('suggestions');
                const styles = Array.isArray(window.__styleOptions)? window.__styleOptions : [];
                const artists = Array.isArray(window.__tatSearchData)? window.__tatSearchData : [];
                styles.forEach(function(s){ const opt=document.createElement('option'); opt.value=s; opt.textContent=s; styleSel.appendChild(opt); });
                function filterArtists(){
                  const q = (tatInput.value||'').trim().toLowerCase();
                  const st = (styleSel.value||'').trim().toLowerCase();
                  const res = artists.filter(function(t){
                    const nameOk = q? (String(t.name||'').toLowerCase().includes(q) || String(t.name||'').toLowerCase()===q) : true;
                    const styleOk = st? (Array.isArray(t.styles) && t.styles.some(function(x){ return String(x||'').toLowerCase()===st; })) : true;
                    return nameOk && styleOk;
                  });
                  renderSuggestions(res);
                }
                function renderSuggestions(items){
                  sugg.innerHTML='';
                  if(items.length===0){ const empty=document.createElement('div'); empty.className='suggestion-item'; empty.setAttribute('role','option'); empty.textContent='Sem resultados'; sugg.appendChild(empty); } else {
                    items.slice(0,12).forEach(function(t){ const it=document.createElement('div'); it.className='suggestion-item'; it.setAttribute('role','option'); const av=document.createElement('img'); av.className='avatar'; av.src=t.avatar||'../assets/images/profile-placeholder.jpeg'; av.alt='Avatar'; av.loading='lazy'; av.decoding='async'; const info=document.createElement('div'); info.style.flex='1'; const nm=document.createElement('div'); nm.className='name'; nm.textContent=t.name||'Tatuador'; const chips=document.createElement('div'); chips.className='chips'; (Array.isArray(t.styles)? t.styles: []).slice(0,6).forEach(function(s){ const c=document.createElement('span'); c.className='chip'; c.textContent=s; chips.appendChild(c); }); info.appendChild(nm); info.appendChild(chips); it.appendChild(av); it.appendChild(info); it.addEventListener('click', function(){ window.location.href = '../perfis/tatuadores/index.jsp?id=' + encodeURIComponent(String(t.id)); }); sugg.appendChild(it); });
                  }
                  const open = true; sugg.classList.toggle('open', open); tatInput.setAttribute('aria-expanded', String(open));
                }
                tatInput.addEventListener('input', filterArtists);
                styleSel.addEventListener('change', filterArtists);
                tatInput.addEventListener('focus', function(){ filterArtists(); });
                document.addEventListener('click', function(e){ if(!sugg.contains(e.target) && e.target!==tatInput && e.target!==styleSel){ sugg.classList.remove('open'); tatInput.setAttribute('aria-expanded','false'); } });
                const postsEl = document.getElementById('posts');
                const loadingEl = document.getElementById('loading');
                const sentinel = document.getElementById('sentinel');
                const newPost = document.getElementById('novopost');
                const search = document.getElementById('search');
                const searchBtn = document.getElementById('searchBtn');
                const headerEl = document.querySelector('.site-cabecalho');
                const topbarEl = document.querySelector('.barra-superior');
                const modal = document.getElementById('imgModal');
                const modalImg = document.getElementById('modalImg');
                const modalClose = document.getElementById('modalClose');
                const canCreate = (document.getElementById('ctx')?.getAttribute('data-cancreate') === '1');
                if(canCreate){ newPost.style.display = 'block'; }
                function openImg(src){ modalImg.src = src; modal.classList.add('open'); modal.setAttribute('aria-hidden','false'); }
                function close(){ modal.classList.remove('open'); modal.setAttribute('aria-hidden','true'); modalImg.src=''; }
                modalClose.addEventListener('click', close);
                modal.addEventListener('click', e=>{ if(e.target===modal) close(); });
                document.addEventListener('keydown', e=>{ if(e.key==='Escape') close(); });
                function layoutOffsets(){ const hh = headerEl? headerEl.offsetHeight:0; const th = topbarEl? topbarEl.offsetHeight:0; if(topbarEl){ topbarEl.style.top = hh + 'px'; } document.body.style.paddingTop = (hh+th) + 'px'; }
                window.addEventListener('resize', layoutOffsets); layoutOffsets();
                let page = 0; const pageSize = 4;
                const data = window.__serverPosts || [];
                function navigate(url){ document.body.style.transition='opacity .2s'; document.body.style.opacity='0'; setTimeout(()=>{ location.href=url; }, 150); }
                function prefetch(url){ try{ if(!document.querySelector('link[rel="prefetch"][href="'+url+'"]')){ const l=document.createElement('link'); l.rel='prefetch'; l.href=url; document.head.appendChild(l); } }catch(_){} }
                function saveFeedState(){ try{ const st={count: document.getElementById('posts').querySelectorAll('.postagem').length, scroll: window.scrollY}; sessionStorage.setItem('feedState', JSON.stringify(st)); }catch(_){} }
                function createPostCard(p){ const card=document.createElement('article'); card.className='postagem'; const header=document.createElement('div'); header.className='postagem-header'; const av=document.createElement('img'); av.className='avatar'; av.src=p.avatar; av.alt='Avatar'; av.loading='lazy'; av.decoding='async'; const name=document.createElement('div'); name.className='author'; name.textContent=p.author; header.appendChild(av); header.appendChild(name); const img=document.createElement('img'); img.className='postagem-img'; img.src=p.img; img.alt=p.text; img.loading='lazy'; img.decoding='async'; img.addEventListener('click',()=>navigate('../post/index.jsp?id='+encodeURIComponent(p.id))); const body=document.createElement('div'); body.className='postagem-body'; body.textContent=p.text; const comments=document.createElement('div'); comments.className='comments'; const list=document.createElement('div'); comments.appendChild(list); const cs = Array.isArray(p.comments)? p.comments: []; cs.forEach(c=>{ const item=document.createElement('div'); item.className='comment'; const cav=document.createElement('img'); cav.className='avatar'; cav.src=c.avatar||'../assets/images/profile-placeholder.jpeg'; cav.alt='Avatar'; cav.loading='lazy'; cav.decoding='async'; const body=document.createElement('div'); body.className='comment-body'; const meta=document.createElement('div'); meta.className='comment-meta'; const nm=document.createElement('span'); nm.textContent=c.author||'Usuário'; const dt=document.createElement('span'); try{ const d=new Date(c.ts||Date.now()); const pad=n=>String(n).padStart(2,'0'); dt.textContent=pad(d.getDate())+'/'+pad(d.getMonth()+1)+'/'+d.getFullYear()+' '+pad(d.getHours())+':'+pad(d.getMinutes()); }catch(_){ dt.textContent=''; } meta.appendChild(nm); meta.appendChild(dt); const tx=document.createElement('div'); tx.textContent=c.text||''; body.appendChild(meta); body.appendChild(tx); item.appendChild(cav); item.appendChild(body); list.appendChild(item); }); card.appendChild(header); card.appendChild(img); card.appendChild(body); card.appendChild(comments); return card; }
                function createPostCardLinked(p){ const card=document.createElement('article'); card.className='postagem'; if(typeof p.tid==='number'){ card.dataset.tid=String(p.tid); } const header=document.createElement('div'); header.className='postagem-header'; const avLink=document.createElement('a'); avLink.className='avatar-link'; avLink.href='../perfis/tatuadores/index.jsp?id='+encodeURIComponent(p.tid); avLink.setAttribute('aria-label','Ver perfil de '+(p.author||'Tatuador')); avLink.addEventListener('mouseenter',()=>prefetch(avLink.href)); avLink.addEventListener('click',saveFeedState); const av=document.createElement('img'); av.className='avatar'; av.src=p.avatar; av.alt='Avatar'; av.loading='lazy'; av.decoding='async'; avLink.appendChild(av); const nameLink=document.createElement('a'); nameLink.className='author author-link'; nameLink.textContent=p.author; nameLink.href=avLink.href; nameLink.setAttribute('aria-label','Ver perfil de '+(p.author||'Tatuador')); nameLink.addEventListener('mouseenter',()=>prefetch(nameLink.href)); nameLink.addEventListener('click',saveFeedState); header.appendChild(avLink); header.appendChild(nameLink); const img=document.createElement('img'); img.className='postagem-img'; img.src=p.img; img.alt=p.text; img.loading='lazy'; img.decoding='async'; img.addEventListener('click',()=>navigate('../post/index.jsp?id='+encodeURIComponent(p.id))); const body=document.createElement('div'); body.className='postagem-body'; body.textContent=p.text; const comments=document.createElement('div'); comments.className='comments'; const list=document.createElement('div'); comments.appendChild(list); const cs = Array.isArray(p.comments)? p.comments: []; cs.forEach(c=>{ const item=document.createElement('div'); item.className='comment'; if(typeof c.uid==='number'){ item.dataset.uid=String(c.uid); } const cav=document.createElement('img'); cav.className='avatar'; cav.src=c.avatar||'../assets/images/profile-placeholder.jpeg'; cav.alt='Avatar'; cav.loading='lazy'; cav.decoding='async'; let cavWrap=null; if(typeof c.uid==='number'){ cavWrap=document.createElement('a'); cavWrap.className='avatar-link'; cavWrap.href='../perfis/usuarios/index.jsp?id='+encodeURIComponent(c.uid); cavWrap.setAttribute('aria-label','Ver perfil de '+(c.author||'Usuário')); cavWrap.addEventListener('mouseenter',()=>prefetch(cavWrap.href)); cavWrap.addEventListener('click',saveFeedState); cavWrap.appendChild(cav); } const cbody=document.createElement('div'); cbody.className='comment-body'; const meta=document.createElement('div'); meta.className='comment-meta'; let nmEl=null; if(typeof c.uid==='number'){ const nmLink=document.createElement('a'); nmLink.className='comment-author-link'; nmLink.href='../perfis/usuarios/index.jsp?id='+encodeURIComponent(c.uid); nmLink.textContent=c.author||'Usuário'; nmLink.setAttribute('aria-label','Ver perfil de '+(c.author||'Usuário')); nmLink.addEventListener('mouseenter',()=>prefetch(nmLink.href)); nmLink.addEventListener('click',saveFeedState); nmEl=nmLink; } else { const nm=document.createElement('span'); nm.textContent=c.author||'Usuário'; nmEl=nm; } const dt=document.createElement('span'); try{ const d=new Date(c.ts||Date.now()); const pad=n=>String(n).padStart(2,'0'); dt.textContent=pad(d.getDate())+'/'+pad(d.getMonth()+1)+'/'+d.getFullYear()+' '+pad(d.getHours())+':'+pad(d.getMinutes()); }catch(_){ dt.textContent=''; } meta.appendChild(nmEl); meta.appendChild(dt); const tx=document.createElement('div'); tx.textContent=c.text||''; cbody.appendChild(meta); cbody.appendChild(tx); if(cavWrap){ item.appendChild(cavWrap); } else { item.appendChild(cav); } item.appendChild(cbody); list.appendChild(item); }); card.appendChild(header); card.appendChild(img); card.appendChild(body); card.appendChild(comments); return card; }
                function loadMore(){ loadingEl.classList.add('show'); setTimeout(()=>{ for(let i=0;i<pageSize;i++){ const p=data[i%data.length]; postsEl.appendChild(createPostCardLinked(p)); } page++; loadingEl.classList.remove('show'); }, 400); }
                try{ const stRaw=sessionStorage.getItem('feedState'); if(stRaw){ const st=JSON.parse(stRaw); if(st && typeof st.count==='number'){ const target=st.count; const loops=Math.ceil(target/pageSize); for(let k=0;k<loops;k++){ for(let i=0;i<pageSize;i++){ const idx=(k*pageSize+i); if(idx>=target) break; const p=data[idx%data.length]; postsEl.appendChild(createPostCardLinked(p)); } page++; } setTimeout(()=>{ window.scrollTo(0, st.scroll||0); }, 0); } } }catch(_){ }
                const io=new IntersectionObserver(entries=>{ entries.forEach(e=>{ if(e.isIntersecting){ loadMore(); } }); },{root:null,threshold:.25}); io.observe(sentinel);
                if(searchBtn){ searchBtn.addEventListener('click',()=>{ const q=search.value.trim().toLowerCase(); Array.from(postsEl.querySelectorAll('.postagem')).forEach(card=>{ const t=card.querySelector('.author').textContent.toLowerCase(); const b=card.querySelector('.postagem-body').textContent.toLowerCase(); card.style.display=(t.includes(q)||b.includes(q))? 'block':'none'; }); }); }
                newPost.addEventListener('click',()=>{ window.location.href = '../post/novo/index.html'; });
                
            })();
        </script>
    </body>
</html>

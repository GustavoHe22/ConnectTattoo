<%-- 
    Documento   : perfis/usuarios/painel.jsp
    Data : 18/11/2025 13:25
    Author     : Victor
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.UsuarioDAO,model.Usuario,java.util.Base64" %>
<%
    request.setCharacterEncoding("UTF-8");
    Object role = session.getAttribute("role");
    Integer ownerId = (Integer) session.getAttribute("usuarioId");
    if (!"usuario".equals(role) || ownerId == null) {
        response.sendRedirect("../../index.jsp");
        return;
    }
    String action = request.getParameter("action");
    String msg = null;
    Usuario usuarioAtual = null;
    try{ UsuarioDAO udao = new UsuarioDAO(); java.util.List lst = udao.consulta_geral(); if(lst!=null){ for(Object o: lst){ Usuario u=(Usuario)o; if(u.getId()==ownerId){ usuarioAtual=u; break; } } } }catch(Exception _ex){}
    if ("POST".equalsIgnoreCase(request.getMethod()) && "upload-foto-perfil".equals(action)) {
        try {
            String b64 = request.getParameter("foto");
            if (b64 != null && !b64.isEmpty()) {
                byte[] data = java.util.Base64.getDecoder().decode(b64);
                UsuarioDAO dao = new UsuarioDAO();
                boolean ok = dao.atualizarFotoPerfil(ownerId, data);
                msg = ok ? "Foto de perfil atualizada" : "Falha ao atualizar foto";
            } else {
                msg = "Imagem inválida";
            }
        } catch (Exception ex) { msg = "Erro ao atualizar foto"; }
    } else if ("POST".equalsIgnoreCase(request.getMethod()) && "update-telefone".equals(action)) {
        try {
            String telefone = request.getParameter("telefone");
            String digits = telefone != null ? telefone.replaceAll("[^0-9]", "") : "";
            if (digits.length() < 10 || digits.length() > 11) {
                msg = "Telefone inválido";
            } else {
                if (usuarioAtual == null) {
                    msg = "Usuário não encontrado";
                } else {
                    usuarioAtual.setTelefone(telefone);
                    UsuarioDAO dao = new UsuarioDAO();
                    boolean ok = dao.alterarSemSenha(usuarioAtual);
                    msg = ok ? "Telefone atualizado" : "Falha ao atualizar telefone";
                }
            }
        } catch (Exception ex) { msg = "Erro ao atualizar telefone"; }
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Meu Perfil - Usuário</title>
    <link rel="stylesheet" href="../../assets/css/main.css">
    <style>
      .container{max-width:900px;margin:0 auto;padding:16px}
      .card{background:#C4C4C4;border-radius:12px;box-shadow:0 1px 4px rgba(0,0,0,.06);padding:16px}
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
        <a href="../../feed/index.jsp" class="brand-wrap brand-link" aria-label="Ir para o feed">
          <img src="../../assets/images/Logo.png" alt="Logo" class="nav-logo" loading="lazy" decoding="async" style="width:36px;height:36px">
          <span class="brand-text">ConnectTattoo</span>
        </a>
        <div class="nav-actions">
          <a href="../../index.jsp?logout=1" class="botao botao-danger" aria-label="Sair">Sair</a>
        </div>
      </div>
    </header>
    <main class="main" role="main">
      <div class="container">
        <section class="card">
          <h3 class="card-subtitle">Foto de Perfil</h3>
          <input id="pf" type="file" accept="image/jpeg,image/png,image/gif" class="input">
          <div class="actions" style="margin-top:8px"><button id="pfSend" class="botao botao-primary" type="button">Enviar</button></div>
          <% if (msg != null) { %><div class="help"><%= msg %></div><% } %>
        </section>
        <section class="card" style="margin-top:12px">
          <h3 class="card-subtitle">Telefone</h3>
          <form method="post" style="display:flex;gap:8px;align-items:center">
            <input type="hidden" name="action" value="update-telefone">
            <input name="telefone" class="input" placeholder="(DD) XXXXX-XXXX" value="<%= usuarioAtual!=null? usuarioAtual.getTelefone(): "" %>" aria-label="Telefone">
            <button type="submit" class="botao botao-primary">Salvar</button>
          </form>
        </section>
      </div>
    </main>
    <script>
      (function(){
        const pf = document.getElementById('pf');
        const send = document.getElementById('pfSend');
        function validate(file){ const okType = ['image/jpeg','image/png','image/gif'].includes(file.type); const okSize = file.size <= 2*1024*1024; return okType && okSize; }
        function toResizedBase64(file){ return new Promise((resolve,reject)=>{ const img=new Image(); img.onload=function(){ const canvas=document.createElement('canvas'); const s=200; canvas.width=s; canvas.height=s; const ctx=canvas.getContext('2d'); const ratio=Math.max(s/img.width, s/img.height); const w=Math.floor(img.width*ratio); const h=Math.floor(img.height*ratio); const x=Math.floor((s-w)/2); const y=Math.floor((s-h)/2); ctx.fillStyle='#fff'; ctx.fillRect(0,0,s,s); ctx.drawImage(img, x, y, w, h); canvas.toBlob(function(blob){ const r=new FileReader(); r.onload=function(){ const s=String(r.result); const i=s.indexOf(','); resolve(i>=0?s.slice(i+1):s); }; r.onerror=reject; r.readAsDataURL(blob); }, 'image/jpeg', 0.9); }; img.onerror=reject; img.src=URL.createObjectURL(file); }); }
        send.addEventListener('click', async function(){ const f=(pf.files||[])[0]; if(!f){ alert('Selecione uma imagem'); return; } if(!validate(f)){ alert('Tipo inválido ou arquivo maior que 2MB'); return; } try{ const b64=await toResizedBase64(f); const form=document.createElement('form'); form.method='post'; form.action='painel.jsp'; const act=document.createElement('input'); act.type='hidden'; act.name='action'; act.value='upload-foto-perfil'; form.appendChild(act); const v=document.createElement('input'); v.type='hidden'; v.name='foto'; v.value=b64; form.appendChild(v); document.body.appendChild(form); form.submit(); }catch(_){ alert('Erro ao processar imagem'); } });
      })();
      (function(){
        const tel = document.querySelector('input[name="telefone"]');
        if(tel){ tel.addEventListener('input', function(){ const d = this.value.replace(/\D/g,''); if(d.length>=10){ const ddd=d.slice(0,2); const rest=d.slice(2); const f = rest.length>9? `${rest.slice(0,5)}-${rest.slice(5,9)}` : `${rest.slice(0,4)}-${rest.slice(4,8)}`; this.value = `(${ddd}) ${f}`; } }); }
      })();
    </script>
  </body>
 </html>

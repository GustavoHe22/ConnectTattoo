<%-- 
    Documento   : perfis/tatuadores/painel.jsp
    Data : 15/11/2025 08:30
    Author     : Victor
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.TatuadorDAO,model.Tatuador,java.util.List,java.util.Base64" %>
<%@ page import="model.DAO.EnderecoDAO,model.Endereco,java.text.SimpleDateFormat" %>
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
    String msgDados = null;
    

    model.Tatuador tatuadorAtual = null;
    model.Endereco enderecoAtual = null;
    try{
      TatuadorDAO tdao2 = new TatuadorDAO();
      List lst = tdao2.consulta_geral();
      if(lst!=null){
        for(Object o: lst){ model.Tatuador tt=(model.Tatuador)o; if(tt.getId()==tatId){ tatuadorAtual=tt; break; } }
      }
      if(tatuadorAtual!=null){
        EnderecoDAO edao = new EnderecoDAO();
        List elst = edao.consulta_geral();
        if(elst!=null){ for(Object eo: elst){ Endereco e=(Endereco)eo; if(e.getId()==tatuadorAtual.getId_endereco()){ enderecoAtual=e; break; } }
        }
      }
    }catch(Exception _e){ }
    
    if ("POST".equalsIgnoreCase(request.getMethod()) && "upload-foto-perfil".equals(action)) {
        try {
            String b64 = request.getParameter("foto");
            if (b64 != null && !b64.isEmpty()) {
                byte[] data = java.util.Base64.getDecoder().decode(b64);
                model.DAO.TatuadorDAO tdao = new model.DAO.TatuadorDAO();
                boolean ok = tdao.atualizarFotoPerfil(ownerId, data);
                msg = ok ? "Foto de perfil atualizada" : "Falha ao atualizar foto";
            } else {
                msg = "Imagem inválida";
            }
        } catch (Exception ex) { msg = "Erro ao atualizar foto"; }
    }
    

    if ("POST".equalsIgnoreCase(request.getMethod()) && "update-dados".equals(action)) {
        try {
            String telefone = request.getParameter("telefone");
            String senhaNova = request.getParameter("senha");
            String rua = request.getParameter("rua");
            String numero = request.getParameter("numero");
            String bairro = request.getParameter("bairro");
            String cidade = request.getParameter("cidade");
            String cep = request.getParameter("cep");
            String complemento = request.getParameter("complemento");
            String uf = request.getParameter("uf");
            String domicilioStr = request.getParameter("domicilio");

            boolean valido = telefone != null && telefone.replaceAll("[^0-9]"," ").trim().length() >= 9
                           && uf != null && uf.matches("^[A-Za-z]{2}$");
            if(!valido){ msgDados = "Dados inválidos"; }
            else {
                TatuadorDAO tdao = new TatuadorDAO();
                EnderecoDAO edao = new EnderecoDAO();
                model.Tatuador base = tatuadorAtual;
                if(base == null){ msgDados = "Não foi possível carregar dados"; }
                else {
                    Endereco e = enderecoAtual != null ? enderecoAtual : new Endereco();
                    if(enderecoAtual == null && base.getId_endereco() > 0){ e.setId(base.getId_endereco()); }
                    e.setRua(rua != null ? rua : (enderecoAtual!=null? enderecoAtual.getRua():""));
                    e.setNumero(numero != null ? numero : (enderecoAtual!=null? enderecoAtual.getNumero():""));
                    e.setBairro(bairro != null ? bairro : (enderecoAtual!=null? enderecoAtual.getBairro():""));
                    e.setCidade(cidade != null ? cidade : (enderecoAtual!=null? enderecoAtual.getCidade():""));
                    e.setCep(cep != null ? cep : (enderecoAtual!=null? enderecoAtual.getCep():""));
                    e.setComplemento(complemento != null ? complemento : (enderecoAtual!=null? enderecoAtual.getComplemento():""));
                    e.setUF(uf != null ? uf.toUpperCase() : (enderecoAtual!=null? enderecoAtual.getUF():""));
                    e.setDomicilio("on".equalsIgnoreCase(domicilioStr));

                    boolean okEnd;
                    if(e.getId() > 0){ okEnd = edao.alterar(e); }
                    else { int novoId = edao.cadastrarERetornarId(e); okEnd = novoId > 0; if(okEnd) base.setId_endereco(novoId); }

                    base.setTelefone(telefone);
                    boolean okTat;
                    if(senhaNova != null && senhaNova.trim().length() >= 6){ base.setSenha(senhaNova); okTat = tdao.alterar(base); }
                    else { okTat = tdao.alterarSemSenha(base); }

                    if(okTat){
                        tatuadorAtual = base;
                        enderecoAtual = e;
                        session.setAttribute("tatuadorTelefone", base.getTelefone());
                        msgDados = "Dados atualizados";
                    } else {
                        msgDados = "Falha ao atualizar";
                    }
                }
            }
        } catch (Exception ex) { msgDados = "Erro ao atualizar dados"; }
    }
%>
<!DOCTYPE html>
<html lang="pt-BR">
  <head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Painel do Tatuador - ConnectTattoo</title>
    <link rel="stylesheet" href="../../assets/css/main.css">
    <style>
      .container{max-width:1100px;margin:0 auto;padding:16px}
      .grid{display:grid;grid-template-columns:1fr 1fr;gap:16px}
      .card{background:#C4C4C4;border-radius:12px;box-shadow:0 1px 4px rgba(0,0,0,.06);padding:16px}
      .gallery{display:grid;grid-template-columns:repeat(auto-fill,minmax(180px,1fr));gap:10px}
      .thumb{position:relative;background:#fff;border-radius:8px;overflow:hidden}
      .thumb img{width:100%;height:160px;object-fit:cover;display:block}
      .thumb .actions{position:absolute;top:8px;right:8px;display:flex;gap:6px}
      @media (max-width:768px){.grid{grid-template-columns:1fr}}
      .form-grid{display:grid;grid-template-columns:1fr 1fr;gap:16px}
      .field{display:flex;flex-direction:column;gap:6px}
      .field input,.field select{padding:8px;border:1px solid #ccc;border-radius:8px}
      .immutable input{background:#eef;border-color:#99c}
      @media (max-width:768px){.form-grid{grid-template-columns:1fr}}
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
          <a href="./index.jsp?id=<%= tatId %>" class="botao botao-danger">Perfil</a>
          <a href="../../index.jsp?logout=1" class="botao botao-danger" aria-label="Sair">Sair</a>
        </div>
      </div>
    </header>
    <main class="main" role="main">
      <div class="container">
        <div class="grid">
          <section class="card">
            <h3 class="card-subtitle">Foto de Perfil</h3>
            <input id="pf" type="file" accept="image/jpeg,image/png,image/gif" class="input">
            <div class="actions" style="margin-top:8px"><button id="pfSend" class="botao botao-primary" type="button">Enviar</button></div>
            <% if (msg != null) { %><div class="help"><%= msg %></div><% } %>
            <script>
              (function(){
                const pf = document.getElementById('pf');
                const send = document.getElementById('pfSend');
                function validate(file){ const okType = ['image/jpeg','image/png','image/gif'].includes(file.type); const okSize = file.size <= 2*1024*1024; return okType && okSize; }
                function toResizedBase64(file){ return new Promise((resolve,reject)=>{ const img=new Image(); img.onload=function(){ const canvas=document.createElement('canvas'); const s=200; canvas.width=s; canvas.height=s; const ctx=canvas.getContext('2d'); const ratio=Math.max(s/img.width, s/img.height); const w=Math.floor(img.width*ratio); const h=Math.floor(img.height*ratio); const x=Math.floor((s-w)/2); const y=Math.floor((s-h)/2); ctx.fillStyle='#fff'; ctx.fillRect(0,0,s,s); ctx.drawImage(img, x, y, w, h); canvas.toBlob(function(blob){ const r=new FileReader(); r.onload=function(){ const s=String(r.result); const i=s.indexOf(','); resolve(i>=0?s.slice(i+1):s); }; r.onerror=reject; r.readAsDataURL(blob); }, 'image/jpeg', 0.9); }; img.onerror=reject; img.src=URL.createObjectURL(file); }); }
                send.addEventListener('click', async function(){ const f=(pf.files||[])[0]; if(!f){ alert('Selecione uma imagem'); return; } if(!validate(f)){ alert('Tipo inválido ou arquivo maior que 2MB'); return; } try{ const b64=await toResizedBase64(f); const form=document.createElement('form'); form.method='post'; form.action='painel.jsp?id=<%= tatId %>'; const act=document.createElement('input'); act.type='hidden'; act.name='action'; act.value='upload-foto-perfil'; form.appendChild(act); const v=document.createElement('input'); v.type='hidden'; v.name='foto'; v.value=b64; form.appendChild(v); document.body.appendChild(form); form.submit(); }catch(_){ alert('Erro ao processar imagem'); } });
              })();
            </script>
          </section>
          
        </div>

        <div class="grid" style="margin-top:16px">
          <section class="card">
            <h3 class="card-subtitle">Dados do Tatuador</h3>
            <form class="form-grid">
              <div class="field immutable"><label>Nome</label><input type="text" value="<%= tatuadorAtual!=null?tatuadorAtual.getNome():"" %>" disabled></div>
              <div class="field immutable"><label>CPF</label><input type="text" value="<%= tatuadorAtual!=null?tatuadorAtual.getCPF():"" %>" disabled></div>
              <div class="field immutable"><label>Sexo</label><input type="text" value="<%= tatuadorAtual!=null?tatuadorAtual.getSexo():"" %>" disabled></div>
              <div class="field immutable"><label>Data de Nascimento</label><input type="text" value="<%= tatuadorAtual!=null? new SimpleDateFormat("dd/MM/yyyy").format(tatuadorAtual.getNasc()):"" %>" disabled></div>
              <div class="field"><label>Email</label><input type="text" value="<%= tatuadorAtual!=null?tatuadorAtual.getEmail():"" %>" disabled></div>
              <div class="field"><label>Telefone</label><input type="text" value="<%= tatuadorAtual!=null?tatuadorAtual.getTelefone():"" %>" disabled></div>
              <div class="field"><label>Endereço</label><input type="text" value="<%= enderecoAtual!=null? (enderecoAtual.getRua()+", "+(enderecoAtual.getNumero()!=null?enderecoAtual.getNumero():"" )+" - "+enderecoAtual.getBairro()+" - "+enderecoAtual.getCidade()+"/"+enderecoAtual.getUF()+" - CEP "+enderecoAtual.getCep()):"" %>" disabled></div>
            </form>
          </section>
          <section class="card">
            <h3 class="card-subtitle">Editar Dados</h3>
            <form id="editForm" method="post">
              <input type="hidden" name="action" value="update-dados">
              <div class="form-grid">
                <div class="field"><label>Telefone</label><input id="f_tel" name="telefone" type="text" value="<%= tatuadorAtual!=null?tatuadorAtual.getTelefone():"" %>"></div>
                <div class="field"><label>Nova Senha (min 6)</label><input id="f_pwd" name="senha" type="password" placeholder="Opcional"></div>
                <div class="field"><label>Rua</label><input id="f_rua" name="rua" type="text" value="<%= enderecoAtual!=null?enderecoAtual.getRua():"" %>"></div>
                <div class="field"><label>Número</label><input id="f_num" name="numero" type="text" value="<%= enderecoAtual!=null?enderecoAtual.getNumero():"" %>"></div>
                <div class="field"><label>Bairro</label><input id="f_bairro" name="bairro" type="text" value="<%= enderecoAtual!=null?enderecoAtual.getBairro():"" %>"></div>
                <div class="field"><label>Cidade</label><input id="f_cidade" name="cidade" type="text" value="<%= enderecoAtual!=null?enderecoAtual.getCidade():"" %>"></div>
                <div class="field"><label>CEP</label><input id="f_cep" name="cep" type="text" value="<%= enderecoAtual!=null?enderecoAtual.getCep():"" %>"></div>
                <div class="field"><label>Complemento</label><input id="f_comp" name="complemento" type="text" value="<%= enderecoAtual!=null?enderecoAtual.getComplemento():"" %>"></div>
                <div class="field"><label>UF</label><input id="f_uf" name="uf" type="text" maxlength="2" value="<%= enderecoAtual!=null?enderecoAtual.getUF():"" %>"></div>
                <div class="field"><label>Domicílio</label><input id="f_dom" name="domicilio" type="checkbox" <%= (enderecoAtual!=null && enderecoAtual.isDomicilio())?"checked":"" %> ></div>
              </div>
              <div class="actions" style="margin-top:8px"><button class="botao botao-primary" type="submit">Salvar Alterações</button></div>
            </form>
            <% if (msgDados != null) { %><div class="help"><%= msgDados %></div><% } %>
            <script>
              (function(){
                const form = document.getElementById('editForm');
                form.addEventListener('submit', function(ev){
                  const tel = document.getElementById('f_tel').value.replace(/[^0-9]/g,'');
                  const pwd = document.getElementById('f_pwd').value;
                  const uf = document.getElementById('f_uf').value.trim();
                  const okTel = tel.length >= 9;
                  const okPwd = (pwd.length === 0) || (pwd.length >= 6);
                  const okUf = /^[A-Za-z]{2}$/.test(uf);
                  if(!(okTel && okPwd && okUf)){
                    ev.preventDefault(); alert('Corrija os dados: telefone, senha (min 6) e UF');
                  }
                });
              })();
            </script>
          </section>
        </div>
      </div>
    </main>
  </body>
</html>

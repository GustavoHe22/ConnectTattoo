<%-- 
    Documento   : cadastrousuario/usuario.jsp
    Data : 20/11/2025 17:00
    Author     : Gustavo
--%>

<%@page import="java.text.SimpleDateFormat"%>
<%@page import="model.Usuario"%>
<%@page import="model.DAO.UsuarioDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Controle de Usuários</title>
        
        <link href="../assets/css/main.css" rel="stylesheet" type="text/css"/>
        <link href="https://fonts.googleapis.com/css2?family=Roboto&display=swap" rel="stylesheet"> 
    </head>
    <body>
        <header class="site-cabecalho">
            <style>
                .cabecalho-bar{display:flex;justify-content:space-between;align-items:center}
                .brand-wrap{display:flex;align-items:center;gap:8px}
                .brand-wrap .brand-text{font-size:.9rem;color:var(--accent)}
                .nav-actions{display:flex;gap:8px}
                .nav-actions .botao{padding:6px 10px;border-radius:8px;border:1px solid #ccc;background:#fff}
                .nav-actions .botao:hover{background:#f2f2f2}
                .nav-actions .botao:active{transform:scale(.98)}
                @media (max-width:768px){.brand-text{display:none}.nav-actions .botao{padding:6px 8px}}
            </style>
            <div class="container cabecalho-bar">
                <div class="brand-wrap">
                    <img src="../assets/images/Logo.png" alt="Logo" class="nav-logo" loading="lazy" decoding="async" style="width:36px;height:36px">
                    <span class="brand-text">ConnectTattoo</span>
                </div>
                <div class="nav-actions"></div>
            </div>
        </header>
        <div class="container">
            <h2>Usuários</h2>
            <%
                request.setCharacterEncoding("UTF-8");
                if (request.getMethod().equalsIgnoreCase("POST")) {
                    try {
                        Usuario u = new Usuario();
                        u.setNome(request.getParameter("nome"));
                        u.setEmail(request.getParameter("email"));
                        u.setSexo(request.getParameter("sexo"));
                        String telRaw = request.getParameter("telefone");
                        String cpfRaw = request.getParameter("CPF");
                        String telDigits = telRaw != null ? telRaw.replaceAll("[^0-9]", "") : "";
                        String cpfDigits = cpfRaw != null ? cpfRaw.replaceAll("[^0-9]", "") : "";
                        if (telDigits.length() < 10 || telDigits.length() > 15) {
                            out.println("<br><br> Telefone inválido: informe 10 a 15 dígitos.");
                            return;
                        }
                        if (cpfDigits.length() != 11) {
                            out.println("<br><br> CPF inválido: informe 11 dígitos.");
                            return;
                        }
                        u.setTelefone(telDigits);
                        u.setCPF(cpfDigits);
                        u.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(request.getParameter("nascimento")));
                        u.setSenha(request.getParameter("senha"));

                        out.println("<br> <b>Nome do Usuário:</b> " + u.getNome());
                        out.println("<br> <b>Email:</b> " + u.getEmail());
                        out.println("<br> <b>Telefone:</b> " + u.getTelefone());
                        out.println("<br> <b>Sexo:</b> " + u.getSexo());
                        out.println("<br> <b>CPF:</b> " + u.getCPF());
                        out.println("<br> <b>Nascimento:</b> " + new SimpleDateFormat("dd/MMMM/yyyy").format(u.getNasc()));

                        UsuarioDAO dao = new UsuarioDAO();
                        if (dao.cadastrar(u) == true){
                            response.sendRedirect("../index.jsp");
                            return;
                        } else {
                            out.println("<br><br> Usuário Não cadastrado!!!");
                        }
                    } catch (Exception ex) {
                        System.out.println("usuario.jsp: erro ao cadastrar - " + ex.getMessage());
                        ex.printStackTrace();
                        out.println("<br><br> Erro ao processar cadastro: " + ex.getMessage());
                    }
                }
            %>
        </div>
    </body>
</html>

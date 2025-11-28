<%-- 
    Documento   : cadastrotatuador/tatuador.jsp
    Data : 14/11/2025 16:15
    Author     : Gustavo
--%>

<%@page import="java.text.SimpleDateFormat"%>
<%@page import="model.Tatuador"%>
<%@page import="model.Endereco"%>
<%@page import="model.DAO.TatuadorDAO"%>
<%@page import="model.DAO.EnderecoDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Controle de Tatuadores</title>
        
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
                .nav-actions .botao:not(.botao-danger){padding:6px 10px;border-radius:8px;border:1px solid #ccc;background:#fff;color:#000}
                .nav-actions .botao:hover{background:#f2f2f2}
                .nav-actions .botao:active{transform:scale(.98)}
                @media (max-width:768px){.brand-text{display:none}.nav-actions .botao:not(.botao-danger){padding:6px 8px}}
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
            <h2>Tatuadores</h2>
            <%
                if (request.getMethod().equalsIgnoreCase("POST")) {
                    try {
                        int enderecoId = 0;
                        String rua = request.getParameter("rua");
                        String numero = request.getParameter("numero");
                        String complemento = request.getParameter("complemento");
                        String bairro = request.getParameter("bairro");
                        String cidade = request.getParameter("cidade");
                        String UF = request.getParameter("UF");
                        String cep = request.getParameter("cep");

                        boolean hasEndereco = rua != null && !rua.trim().isEmpty()
                                && numero != null && !numero.trim().isEmpty()
                                && bairro != null && !bairro.trim().isEmpty()
                                && cidade != null && !cidade.trim().isEmpty()
                                && UF != null && UF.trim().length() == 2
                                && cep != null && !cep.trim().isEmpty();

                        if (hasEndereco) {
                            Endereco e = new Endereco();
                            e.setRua(rua);
                            e.setNumero(numero);
                            e.setComplemento(complemento != null ? complemento : "");
                            e.setBairro(bairro);
                            e.setCidade(cidade);
                            e.setUF(UF);
                            e.setCep(cep.replace("-", ""));
                            e.setDomicilio(false);
                            EnderecoDAO enderecoDAO = new EnderecoDAO();
                            enderecoId = enderecoDAO.cadastrarERetornarId(e);
                        }
                        if (enderecoId <= 0) {
                            try { enderecoId = Integer.parseInt(request.getParameter("endereco_fk")); } catch (Exception ignore) {}
                        }
                        if (enderecoId <= 0) {
                            Endereco e = new Endereco();
                            e.setRua("Não informado");
                            e.setBairro("Não informado");
                            e.setCidade("Não informado");
                            e.setNumero("S/N");
                            e.setCep("00000000");
                            e.setComplemento("Não informado");
                            e.setUF("SP");
                            e.setDomicilio(false);
                            EnderecoDAO enderecoDAO = new EnderecoDAO();
                            enderecoId = enderecoDAO.cadastrarERetornarId(e);
                        }
                        if (enderecoId > 0) {
                            Tatuador t = new Tatuador();
                            t.setNome(request.getParameter("nome"));
                            t.setEmail(request.getParameter("email"));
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
                            t.setTelefone(telDigits);
                            t.setSexo(request.getParameter("sexo"));
                            t.setCPF(cpfDigits);
                            t.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(request.getParameter("nascimento")));
                            t.setSenha(request.getParameter("senha"));
                            t.setId_endereco(enderecoId);
                            out.println("<br> <b>Nome do Tatuador:</b> " + t.getNome());
                            out.println("<br> <b>Email:</b> " + t.getEmail());
                            out.println("<br> <b>Telefone:</b> " + t.getTelefone());
                            out.println("<br> <b>Sexo:</b> " + t.getSexo());
                            out.println("<br> <b>CPF:</b> " + t.getCPF());
                            out.println("<br> <b>Nascimento:</b> " + new SimpleDateFormat("dd/MMMM/yyyy").format(t.getNasc()));
                            out.println("<br> <b>ID Endereço:</b> " + t.getId_endereco());
                            TatuadorDAO tatuadorDAO = new TatuadorDAO();
                            if (tatuadorDAO.cadastrar(t) == true){
                                response.sendRedirect("../index.jsp");
                                return;
                            } else {
                                out.println("<br><br> Tatuador Não cadastrado!!!");
                            }
                        } else {
                            out.println("<br><br> Erro ao obter endereço! Cadastro não realizado.");
                        }
                    } catch (Exception ex) {
                        System.out.println("tatuador.jsp: erro ao cadastrar - " + ex.getMessage());
                        ex.printStackTrace();
                        out.println("<br><br> Erro ao processar cadastro: " + ex.getMessage());
                    }
                }
            %>
        </div>
    </body>
</html>

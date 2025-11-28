<%-- 
    Documento   : cadastroendereco/endereco.jsp
    Data : 24/11/2025 10:05
    Author     : Victor
--%>

<%@page import="model.Endereco"%>
<%@page import="model.DAO.EnderecoDAO"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Controle de Endereços</title>
        
        <link href="../assets/css/main.css" rel="stylesheet" type="text/css"/>
        <link href="https://fonts.googleapis.com/css2?family=Roboto&display=swap" rel="stylesheet"> 
    </head>
    <body>
        <div class="container">
            <h2>Endereços</h2>
            <%
                if (request.getMethod().equalsIgnoreCase("POST")) {
                    try {
                        Endereco e = new Endereco();
                        e.setRua(request.getParameter("rua"));
                        e.setBairro(request.getParameter("bairro"));
                        e.setCidade(request.getParameter("cidade"));
                        e.setNumero(request.getParameter("numero"));
                        e.setCep(request.getParameter("cep"));
                        e.setComplemento(request.getParameter("complemento"));
                        e.setUF(request.getParameter("UF"));
                        e.setDomicilio(Boolean.parseBoolean(request.getParameter("domicilio")));

                        EnderecoDAO dao = new EnderecoDAO();
                        int enderecoId = dao.cadastrarERetornarId(e);
                        if (enderecoId > 0){
                            String target = request.getContextPath() + "/cadastrotatuador/index.html?endereco_fk=" + enderecoId;
                            response.sendRedirect(target);
                        } else {
                            out.println("<br><br> Endereço Não cadastrado!!!");
                        }
                    } catch (Exception ex) {
                        System.out.println("endereco.jsp: erro ao cadastrar - " + ex.getMessage());
                        out.println("<br><br> Erro ao processar cadastro: " + ex.getMessage());
                    }
                }
            %>
        </div>
    </body>
</html>

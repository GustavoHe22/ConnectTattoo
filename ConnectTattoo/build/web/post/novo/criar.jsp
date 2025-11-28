<%-- 
    Documento   : post/novo/criar.jsp
    Data : 23/11/2025 11:35
    Author     : Gustavo
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.PostagemDAO,model.Postagem,java.io.ByteArrayInputStream,java.util.Base64" %>
<%
    request.setCharacterEncoding("UTF-8");
    Object role = session.getAttribute("role");
    Integer ownerId = (Integer) session.getAttribute("tatuadorId");
    if (!"tatuador".equals(role) || ownerId == null) {
        response.sendRedirect("../index.jsp");
        return;
    }
    String descricao = request.getParameter("descricao");
    String b64 = request.getParameter("img_b64");
    String mime = request.getParameter("img_type");
    String sizeStr = request.getParameter("img_size");
    int size = 0; try{ size = Integer.parseInt(sizeStr); }catch(Exception _e){}
    try{
        if (b64 != null && !b64.isEmpty() && size > 0) {
            byte[] data = Base64.getDecoder().decode(b64);
            Postagem p = new Postagem();
            p.setId_tatuador(ownerId);
            p.setDescricao(descricao);
            PostagemDAO dao = new PostagemDAO();
            dao.criar(p, new ByteArrayInputStream(data), data.length);
        }
    }catch(Exception ex){ }
    response.sendRedirect(request.getContextPath() + "/feed/index.jsp");
%>


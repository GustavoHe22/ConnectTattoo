<%-- 
    Documento   : post/criar.jsp
    Data : 22/11/2025 15:40
    Author     : Breno
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.PostagemDAO,model.Postagem,java.io.InputStream" %>
<%
    request.setCharacterEncoding("UTF-8");
    Object role = session.getAttribute("role");
    Integer ownerId = (Integer) session.getAttribute("tatuadorId");
    if (!"tatuador".equals(role) || ownerId == null) {
        response.sendRedirect("../index.jsp");
        return;
    }
    String descricao = request.getParameter("descricao");
    javax.servlet.http.Part imgPart = null;
    try { imgPart = request.getPart("imagem"); } catch (Exception ignore) {}
    String mime = null; int size = 0; InputStream in = null;
    try { if (imgPart != null) { mime = imgPart.getContentType(); size = (int) imgPart.getSize(); in = imgPart.getInputStream(); } } catch (Exception ignore) {}
    try{
        if (in != null && size > 0) {
            Postagem p = new Postagem();
            p.setId_tatuador(ownerId);
            p.setDescricao(descricao);
            PostagemDAO dao = new PostagemDAO();
            dao.criar(p, in, size);
        }
    }catch(Exception ex){ }
    response.sendRedirect(request.getContextPath() + "/feed/index.jsp");
%>


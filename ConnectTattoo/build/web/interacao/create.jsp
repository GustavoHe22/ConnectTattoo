<%-- 
    Documento   : interacao/create.jsp
    Data : 21/11/2025 09:20
    Author     : Victor
--%>
 <%@ page contentType="text/html; charset=UTF-8" language="java" %>
<%@ page import="model.DAO.InteracaoDAO,model.DAO.PostagemDAO,model.Interacao,model.Postagem" %>
<%
    request.setCharacterEncoding("UTF-8");
    Object role = session.getAttribute("role");
    Integer usuarioId = (Integer) session.getAttribute("usuarioId");
    if (!"usuario".equals(role) || usuarioId == null) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    String pid = request.getParameter("id_postagem");
    String comentario = request.getParameter("comentario");
    int postId = 0;
    try { postId = Integer.parseInt(pid); } catch (Exception ex) { postId = 0; }
    if (postId <= 0 || comentario == null || comentario.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/feed/index.jsp");
        return;
    }
    comentario = comentario.trim();
    if (comentario.length() > 150) comentario = comentario.substring(0, 150);
    int id_tatuador = 0;
    try {
        PostagemDAO pdao = new PostagemDAO();
        Postagem p = pdao.obterPorId(postId);
        if (p != null) id_tatuador = p.getId_tatuador();
    } catch (Exception ignore) {}
    try {
        if (id_tatuador > 0) {
            Interacao i = new Interacao();
            i.setId_tatuador(id_tatuador);
            i.setId_usuario(usuarioId);
            i.setId_postagem(postId);
            i.setComentario(comentario);
            InteracaoDAO idao = new InteracaoDAO();
            idao.criar(i);
        }
    } catch (Exception ignore) {}
    response.sendRedirect(request.getContextPath() + "/post/index.jsp?id=" + postId);
%>

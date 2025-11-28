/*
 Documento   : model/DAO/InteracaoDAO.java
 Data : 14/11/2025 08:10
 Author     : Gustavo
*/
 package model.DAO;

import config.ConectaDB;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import model.Interacao;

public class InteracaoDAO {
    public int criar(Interacao i) throws ClassNotFoundException{
        String sql = "INSERT INTO interacao (id_tatuador, id_usuario, id_postagem, data, comentario) VALUES (?, ?, ?, CURRENT_TIMESTAMP, ?)";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS) : null){
            if(ps == null) return -1;
            ps.setInt(1, i.getId_tatuador());
            ps.setInt(2, i.getId_usuario());
            ps.setInt(3, i.getId_postagem());
            ps.setString(4, i.getComentario());
            ps.executeUpdate();
            try(ResultSet rs = ps.getGeneratedKeys()){
                if(rs.next()) return rs.getInt(1);
            }
            return -1;
        }catch(SQLException ex){
            System.out.println("InteracaoDAO: erro SQL - " + ex.getMessage());
            return -1;
        }
    }

    public List<Interacao> listarPorPostagem(int id_postagem, int offset, int limit) throws ClassNotFoundException{
        String sql = "SELECT id, id_tatuador, id_usuario, id_postagem, data, comentario FROM interacao WHERE id_postagem = ? ORDER BY data DESC LIMIT ? OFFSET ?";
        List<Interacao> lst = new ArrayList<>();
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            ps.setInt(1, id_postagem);
            ps.setInt(2, limit);
            ps.setInt(3, offset);
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Interacao i = new Interacao();
                    i.setId(rs.getInt("id"));
                    i.setId_tatuador(rs.getInt("id_tatuador"));
                    i.setId_usuario(rs.getInt("id_usuario"));
                    i.setId_postagem(rs.getInt("id_postagem"));
                    i.setData(rs.getTimestamp("data"));
                    i.setComentario(rs.getString("comentario"));
                    lst.add(i);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("InteracaoDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }
}

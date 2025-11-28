/*
 Documento   : model/DAO/FeedbackDAO.java
 Data : 18/11/2025 13:15
 Author     : Victor
*/
 package model.DAO;

import config.ConectaDB;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import model.Feedback;

public class FeedbackDAO {
    public boolean cadastrar(Feedback f) throws ClassNotFoundException {
        String sql = "INSERT INTO feedback (id_tatuador, data_feedback, nome_usuario, comentario, nota) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return false;
            ps.setInt(1, f.getId_tatuador());
            java.sql.Timestamp ts = new java.sql.Timestamp((f.getDataCriacao()!=null? f.getDataCriacao(): new Date()).getTime());
            ps.setTimestamp(2, ts);
            ps.setString(3, f.getNome_usuario());
            ps.setString(4, f.getMensagem());
            ps.setObject(5, f.getNota());
            ps.executeUpdate();
            return true;
        } catch (SQLException ex) {
            System.out.println("FeedbackDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public List<Feedback> consulta_geral() throws ClassNotFoundException {
        String sql = "SELECT id, id_tatuador, data_feedback, nome_usuario, comentario, nota FROM feedback ORDER BY data_feedback DESC";
        List<Feedback> lst = new ArrayList<>();
        try (Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return lst;
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Feedback f = new Feedback();
                    f.setId(rs.getInt("id"));
                    f.setId_tatuador(rs.getInt("id_tatuador"));
                    java.sql.Timestamp ts = rs.getTimestamp("data_feedback");
                    f.setDataCriacao(ts != null ? new Date(ts.getTime()) : null);
                    f.setNome_usuario(rs.getString("nome_usuario"));
                    f.setMensagem(rs.getString("comentario"));
                    f.setNota((Integer) rs.getObject("nota"));
                    lst.add(f);
                }
            }
            return lst;
        } catch (SQLException ex) {
            System.out.println("FeedbackDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public List<Feedback> consulta_por_tatuador(int p_id_tatuador) throws ClassNotFoundException {
        String sql = "SELECT id, id_tatuador, data_feedback, nome_usuario, comentario, nota FROM feedback WHERE id_tatuador = ? ORDER BY data_feedback DESC";
        List<Feedback> lst = new ArrayList<>();
        try (Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return lst;
            ps.setInt(1, p_id_tatuador);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Feedback f = new Feedback();
                    f.setId(rs.getInt("id"));
                    f.setId_tatuador(rs.getInt("id_tatuador"));
                    java.sql.Timestamp ts = rs.getTimestamp("data_feedback");
                    f.setDataCriacao(ts != null ? new Date(ts.getTime()) : null);
                    f.setNome_usuario(rs.getString("nome_usuario"));
                    f.setMensagem(rs.getString("comentario"));
                    f.setNota((Integer) rs.getObject("nota"));
                    lst.add(f);
                }
            }
            return lst.size() == 0 ? null : lst;
        } catch (SQLException ex) {
            System.out.println("FeedbackDAO: erro SQL - " + ex.getMessage());
            return null;
        }
    }

    public Double media_por_tatuador(int p_id_tatuador) throws ClassNotFoundException {
        String sql = "SELECT AVG(nota) AS media FROM feedback WHERE id_tatuador = ?";
        try (Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return null;
            ps.setInt(1, p_id_tatuador);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Double m = (Double) rs.getObject("media");
                    return m;
                }
            }
            return null;
        } catch (SQLException ex) {
            System.out.println("FeedbackDAO: erro SQL - " + ex.getMessage());
            return null;
        }
    }
}

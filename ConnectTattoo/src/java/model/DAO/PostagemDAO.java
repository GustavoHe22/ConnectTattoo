/*
 Documento   : model/DAO/PostagemDAO.java
 Data : 16/11/2025 11:30
 Author     : Breno
*/
 package model.DAO;

import config.ConectaDB;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Postagem;

public class PostagemDAO {
    public int criar(Postagem p, InputStream imageStream, int length) throws ClassNotFoundException{
        String sql = "INSERT INTO postagem (id_tatuador, descricao, imagem, data) VALUES (?, ?, ?, CURRENT_TIMESTAMP)";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS) : null){
            if(ps == null) return -1;
            ps.setInt(1, p.getId_tatuador());
            ps.setString(2, p.getDescricao());
            if(imageStream != null && length > 0){ ps.setBinaryStream(3, imageStream, length); } else { ps.setNull(3, java.sql.Types.BLOB); }
            ps.executeUpdate();
            try(ResultSet rs = ps.getGeneratedKeys()){
                if(rs.next()) return rs.getInt(1);
            }
            return -1;
        }catch(SQLException ex){
            System.out.println("PostagemDAO: erro SQL - " + ex.getMessage());
            return -1;
        }
    }

    public Postagem obterPorId(int id) throws ClassNotFoundException{
        String sql = "SELECT id, id_tatuador, descricao, imagem, data FROM postagem WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return null;
            ps.setInt(1, id);
            try(ResultSet rs = ps.executeQuery()){
                if(rs.next()){
                    Postagem p = new Postagem();
                    p.setId(rs.getInt("id"));
                    p.setId_tatuador(rs.getInt("id_tatuador"));
                    p.setDescricao(rs.getString("descricao"));
                    p.setImagem(rs.getBytes("imagem"));
                    p.setData(rs.getTimestamp("data"));
                    return p;
                }
            }
            return null;
        }catch(SQLException ex){
            System.out.println("PostagemDAO: erro SQL - " + ex.getMessage());
            return null;
        }
    }

    public List<Postagem> listarTodos(int offset, int limit) throws ClassNotFoundException{
        String sql = "SELECT id, id_tatuador, descricao, data FROM postagem ORDER BY data DESC LIMIT ? OFFSET ?";
        List<Postagem> lst = new ArrayList<>();
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            ps.setInt(1, limit);
            ps.setInt(2, offset);
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Postagem p = new Postagem();
                    p.setId(rs.getInt("id"));
                    p.setId_tatuador(rs.getInt("id_tatuador"));
                    p.setDescricao(rs.getString("descricao"));
                    p.setImagem(null);
                    p.setData(rs.getTimestamp("data"));
                    lst.add(p);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("PostagemDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public List<Postagem> listarPorTatuador(int id_tatuador, int offset, int limit) throws ClassNotFoundException{
        String sql = "SELECT id, id_tatuador, descricao, data FROM postagem WHERE id_tatuador = ? ORDER BY data DESC LIMIT ? OFFSET ?";
        List<Postagem> lst = new ArrayList<>();
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            ps.setInt(1, id_tatuador);
            ps.setInt(2, limit);
            ps.setInt(3, offset);
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Postagem p = new Postagem();
                    p.setId(rs.getInt("id"));
                    p.setId_tatuador(rs.getInt("id_tatuador"));
                    p.setDescricao(rs.getString("descricao"));
                    p.setImagem(null);
                    p.setData(rs.getTimestamp("data"));
                    lst.add(p);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("PostagemDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public boolean atualizarDescricao(int id, int ownerId, String descricao) throws ClassNotFoundException{
        String sql = "UPDATE postagem SET descricao = ? WHERE id = ? AND id_tatuador = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            ps.setString(1, descricao);
            ps.setInt(2, id);
            ps.setInt(3, ownerId);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("PostagemDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean atualizarImagem(int id, int ownerId, InputStream imageStream, int length) throws ClassNotFoundException{
        String sql = "UPDATE postagem SET imagem = ? WHERE id = ? AND id_tatuador = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            if(imageStream != null && length > 0){ ps.setBinaryStream(1, imageStream, length); } else { ps.setNull(1, java.sql.Types.BLOB); }
            ps.setInt(2, id);
            ps.setInt(3, ownerId);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("PostagemDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean excluirSoft(int id, int ownerId) throws ClassNotFoundException{
        String sql = "DELETE FROM postagem WHERE id = ? AND id_tatuador = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            ps.setInt(1, id);
            ps.setInt(2, ownerId);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("PostagemDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean excluirHard(int id, int ownerId) throws ClassNotFoundException{
        String sql = "DELETE FROM postagem WHERE id = ? AND id_tatuador = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            ps.setInt(1, id);
            ps.setInt(2, ownerId);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("PostagemDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }
}

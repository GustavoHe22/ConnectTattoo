/*
 Documento   : model/DAO/TatuadorDAO.java
 Data : 11/11/2025 14:05
 Author     : Gustavo
*/
 package model.DAO;

import config.ConectaDB;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.text.ParseException;
import model.Tatuador;
import java.util.List;
import java.util.ArrayList;

public class TatuadorDAO {
    public boolean cadastrar(Tatuador t) throws ClassNotFoundException {
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return false;
            String sql = "INSERT INTO tatuador (nome, email, telefone, sexo, CPF, nasc, senha, endereco_fk) VALUES (?, ?, ?, ?, ?, ?, MD5(?), ?)";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, t.getNome());
                ps.setString(2, t.getEmail());
                ps.setString(3, t.getTelefone());
                ps.setString(4, t.getSexo());
                ps.setString(5, t.getCPF());
                ps.setString(6, new SimpleDateFormat("yyyy-MM-dd").format(t.getNasc()));
                ps.setString(7, t.getSenha());
                ps.setInt(8, t.getId_endereco());
                ps.executeUpdate();
                return true;
            }
        } catch (SQLException ex) {
            System.out.println("Erro - SQL: " + ex.getMessage());
            return false;
        }
    }

    public List<Tatuador> consulta_geral() throws ClassNotFoundException, ParseException{
        List<Tatuador> lst = new ArrayList<>();
        String sql = "SELECT id, nome, email, telefone, sexo, CPF, nasc, senha, endereco_fk, foto_perfil FROM tatuador ORDER BY id ASC";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Tatuador t = new Tatuador();
                    t.setId(rs.getInt("id"));
                    t.setNome(rs.getString("nome"));
                    t.setEmail(rs.getString("email"));
                    t.setTelefone(rs.getString("telefone"));
                    t.setSexo(rs.getString("sexo"));
                    t.setCPF(rs.getString("CPF"));
                    t.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(rs.getString("nasc")));
                    t.setSenha(rs.getString("senha"));
                    t.setId_endereco(rs.getInt("endereco_fk"));
                    try{ t.setFoto_perfil(rs.getBytes("foto_perfil")); }catch(Exception ignore){}
                    lst.add(t);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("TatuadorDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public boolean excluir(int p_id) throws ClassNotFoundException{
        String sql = "DELETE FROM tatuador WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            ps.setInt(1, p_id);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("TatuadorDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean alterar(Tatuador t) throws ClassNotFoundException{
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return false;
            String sql = "UPDATE tatuador SET nome=?, telefone=?, sexo=?, CPF=?, nasc=?, senha=MD5(?), endereco_fk=? WHERE id = ?";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, t.getNome());
                ps.setString(2, t.getTelefone());
                ps.setString(3, t.getSexo());
                ps.setString(4, t.getCPF());
                ps.setString(5, new SimpleDateFormat("yyyy-MM-dd").format(t.getNasc()));
                ps.setString(6, t.getSenha());
                ps.setInt(7, t.getId_endereco());
                ps.setInt(8, t.getId());
                ps.executeUpdate();
                return true;
            }
        }catch(SQLException ex){
            System.out.println("TatuadorDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean alterarSemSenha(Tatuador t) throws ClassNotFoundException{
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return false;
            String sql = "UPDATE tatuador SET nome=?, telefone=?, sexo=?, CPF=?, nasc=?, endereco_fk=? WHERE id = ?";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, t.getNome());
                ps.setString(2, t.getTelefone());
                ps.setString(3, t.getSexo());
                ps.setString(4, t.getCPF());
                ps.setString(5, new SimpleDateFormat("yyyy-MM-dd").format(t.getNasc()));
                ps.setInt(6, t.getId_endereco());
                ps.setInt(7, t.getId());
                ps.executeUpdate();
                return true;
            }
        }catch(SQLException ex){
            System.out.println("TatuadorDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public List<Tatuador> consulta_nome(String p_nome) throws ClassNotFoundException, ParseException{
        List<Tatuador> lst = new ArrayList<>();
        String sql = "SELECT id, nome, email, telefone, sexo, CPF, nasc, senha, endereco_fk, foto_perfil FROM tatuador WHERE nome LIKE ? ORDER BY nome ASC";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            ps.setString(1, "%" + p_nome + "%");
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Tatuador t = new Tatuador();
                    t.setId(rs.getInt("id"));
                    t.setNome(rs.getString("nome"));
                    t.setEmail(rs.getString("email"));
                    t.setTelefone(rs.getString("telefone"));
                    t.setSexo(rs.getString("sexo"));
                    t.setCPF(rs.getString("CPF"));
                    t.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(rs.getString("nasc")));
                    t.setSenha(rs.getString("senha"));
                    t.setId_endereco(rs.getInt("endereco_fk"));
                    try{ t.setFoto_perfil(rs.getBytes("foto_perfil")); }catch(Exception ignore){}
                    lst.add(t);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("TatuadorDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public Tatuador obterPorId(int id) throws ClassNotFoundException, ParseException{
        String sql = "SELECT id, nome, email, telefone, sexo, CPF, nasc, senha, endereco_fk, foto_perfil FROM tatuador WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return null;
            ps.setInt(1, id);
            try(ResultSet rs = ps.executeQuery()){
                if(rs.next()){
                    Tatuador t = new Tatuador();
                    t.setId(rs.getInt("id"));
                    t.setNome(rs.getString("nome"));
                    t.setEmail(rs.getString("email"));
                    t.setTelefone(rs.getString("telefone"));
                    t.setSexo(rs.getString("sexo"));
                    t.setCPF(rs.getString("CPF"));
                    t.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(rs.getString("nasc")));
                    t.setSenha(rs.getString("senha"));
                    t.setId_endereco(rs.getInt("endereco_fk"));
                    try{ t.setFoto_perfil(rs.getBytes("foto_perfil")); }catch(Exception ignore){}
                    return t;
                }
            }
            return null;
        }catch(SQLException ex){
            System.out.println("TatuadorDAO: erro SQL - " + ex.getMessage());
            return null;
        }
    }

    public Tatuador autenticarEmailSenha(String id, String senha) throws ClassNotFoundException, ParseException{
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return null;
            String sql = "SELECT * FROM tatuador WHERE (email = ? OR nome = ?) AND senha = MD5(?) LIMIT 1";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, id);
                ps.setString(2, id);
                ps.setString(3, senha);
                try(ResultSet rs = ps.executeQuery()){
                    if(rs.next()){
                        Tatuador t = new Tatuador();
                        t.setId(rs.getInt("id"));
                        t.setNome(rs.getString("nome"));
                        t.setEmail(rs.getString("email"));
                        t.setTelefone(rs.getString("telefone"));
                        t.setSexo(rs.getString("sexo"));
                        t.setCPF(rs.getString("CPF"));
                        t.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(rs.getString("nasc")));
                        t.setSenha(rs.getString("senha"));
                        t.setId_endereco(rs.getInt("endereco_fk"));
                        try{ t.setFoto_perfil(rs.getBytes("foto_perfil")); }catch(Exception ignore){}
                        return t;
                    }
                }
            }
            return null;
        }catch(SQLException ex){
            System.out.println("TatuadorDAO: erro SQL - " + ex.getMessage());
            return null;
        }
    }

    public boolean atualizarFotoPerfil(int id, byte[] foto) throws ClassNotFoundException{
        String sql = "UPDATE tatuador SET foto_perfil = ? WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            if(foto != null){ ps.setBytes(1, foto); } else { ps.setNull(1, java.sql.Types.BLOB); }
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("TatuadorDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }
}

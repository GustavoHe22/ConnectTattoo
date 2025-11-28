/*
 Documento   : model/DAO/UsuarioDAO.java
 Data : 12/11/2025 10:45
 Author     : Victor
*/
 package model.DAO;

import config.ConectaDB;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.text.ParseException;
import model.Usuario;
import java.util.List;
import java.util.ArrayList;

public class UsuarioDAO {
    public boolean cadastrar(Usuario u) throws ClassNotFoundException{
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return false;
            String sql = "INSERT INTO usuario (nome, email, sexo, telefone, CPF, nasc, senha) VALUES (?, ?, ?, ?, ?, ?, MD5(?))";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, u.getNome());
                ps.setString(2, u.getEmail());
                ps.setString(3, u.getSexo());
                ps.setString(4, u.getTelefone());
                ps.setString(5, u.getCPF());
                ps.setString(6, new SimpleDateFormat("yyyy-MM-dd").format(u.getNasc()));
                ps.setString(7, u.getSenha());
                ps.executeUpdate();
                return true;
            }
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }
    public List<Usuario> consulta_geral() throws ClassNotFoundException, ParseException{
        List<Usuario> lst = new ArrayList<>();
        String sql = "SELECT id, nome, email, sexo, telefone, CPF, nasc, senha, foto_perfil FROM usuario ORDER BY id ASC";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Usuario u = new Usuario();
                    u.setId(rs.getInt("id"));
                    u.setNome(rs.getString("nome"));
                    u.setEmail(rs.getString("email"));
                    u.setSexo(rs.getString("sexo"));
                    u.setTelefone(rs.getString("telefone"));
                    u.setCPF(rs.getString("CPF"));
                    u.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(rs.getString("nasc")));
                    u.setSenha(rs.getString("senha"));
                    try{ u.setFoto_perfil(rs.getBytes("foto_perfil")); }catch(Exception ignore){}
                    lst.add(u);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public boolean excluir(int p_id) throws ClassNotFoundException{
        String sql = "DELETE FROM usuario WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            ps.setInt(1, p_id);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean alterar(Usuario u) throws ClassNotFoundException{
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return false;
            String sql = "UPDATE usuario SET nome=?, sexo=?, telefone=?, CPF=?, nasc=?, senha=MD5(?) WHERE id = ?";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, u.getNome());
                ps.setString(2, u.getSexo());
                ps.setString(3, u.getTelefone());
                ps.setString(4, u.getCPF());
                ps.setString(5, new SimpleDateFormat("yyyy-MM-dd").format(u.getNasc()));
                ps.setString(6, u.getSenha());
                ps.setInt(7, u.getId());
                ps.executeUpdate();
                return true;
            }
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean alterarSemSenha(Usuario u) throws ClassNotFoundException{
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return false;
            String sql = "UPDATE usuario SET nome=?, sexo=?, telefone=?, CPF=?, nasc=? WHERE id = ?";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, u.getNome());
                ps.setString(2, u.getSexo());
                ps.setString(3, u.getTelefone());
                ps.setString(4, u.getCPF());
                ps.setString(5, new SimpleDateFormat("yyyy-MM-dd").format(u.getNasc()));
                ps.setInt(6, u.getId());
                ps.executeUpdate();
                return true;
            }
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public List<Usuario> consulta_nome(String p_nome) throws ClassNotFoundException, ParseException{
        List<Usuario> lst = new ArrayList<>();
        String sql = "SELECT id, nome, email, sexo, telefone, CPF, nasc, senha, foto_perfil FROM usuario WHERE nome LIKE ? ORDER BY nome ASC";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            ps.setString(1, "%" + p_nome + "%");
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Usuario u = new Usuario();
                    u.setId(rs.getInt("id"));
                    u.setNome(rs.getString("nome"));
                    u.setEmail(rs.getString("email"));
                    u.setSexo(rs.getString("sexo"));
                    u.setTelefone(rs.getString("telefone"));
                    u.setCPF(rs.getString("CPF"));
                    u.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(rs.getString("nasc")));
                    u.setSenha(rs.getString("senha"));
                    try{ u.setFoto_perfil(rs.getBytes("foto_perfil")); }catch(Exception ignore){}
                    lst.add(u);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public Usuario obterPorId(int id) throws ClassNotFoundException, ParseException{
        String sql = "SELECT id, nome, email, sexo, telefone, CPF, nasc, senha, foto_perfil FROM usuario WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return null;
            ps.setInt(1, id);
            try(ResultSet rs = ps.executeQuery()){
                if(rs.next()){
                    Usuario u = new Usuario();
                    u.setId(rs.getInt("id"));
                    u.setNome(rs.getString("nome"));
                    u.setEmail(rs.getString("email"));
                    u.setSexo(rs.getString("sexo"));
                    u.setTelefone(rs.getString("telefone"));
                    u.setCPF(rs.getString("CPF"));
                    u.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(rs.getString("nasc")));
                    u.setSenha(rs.getString("senha"));
                    try{ u.setFoto_perfil(rs.getBytes("foto_perfil")); }catch(Exception ignore){}
                    return u;
                }
            }
            return null;
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return null;
        }
    }

    public Usuario autenticarEmailSenha(String id, String senha) throws ClassNotFoundException, ParseException{
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return null;
            String sql = "SELECT * FROM usuario WHERE (email = ? OR nome = ?) AND senha = MD5(?) LIMIT 1";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, id);
                ps.setString(2, id);
                ps.setString(3, senha);
                try(ResultSet rs = ps.executeQuery()){
                    if(rs.next()){
                        Usuario u = new Usuario();
                        u.setId(rs.getInt("id"));
                        u.setNome(rs.getString("nome"));
                        u.setEmail(rs.getString("email"));
                        u.setSexo(rs.getString("sexo"));
                        u.setTelefone(rs.getString("telefone"));
                        u.setCPF(rs.getString("CPF"));
                        u.setNasc(new SimpleDateFormat("yyyy-MM-dd").parse(rs.getString("nasc")));
                        u.setSenha(rs.getString("senha"));
                        try{ u.setFoto_perfil(rs.getBytes("foto_perfil")); }catch(Exception ignore){}
                        return u;
                    }
                }
            }
            return null;
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return null;
        }
    }

    public boolean atualizarFotoPerfil(int id, byte[] foto) throws ClassNotFoundException{
        String sql = "UPDATE usuario SET foto_perfil = ? WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            if(foto != null){ ps.setBytes(1, foto); } else { ps.setNull(1, java.sql.Types.BLOB); }
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("UsuarioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }
}

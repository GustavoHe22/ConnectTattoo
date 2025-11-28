/*
 Documento   : model/DAO/EnderecoDAO.java
 Data : 10/11/2025 09:15
 Author     : Breno
*/
 package model.DAO;
import config.ConectaDB;
import java.sql.*;
import model.Endereco;
import java.util.List;
import java.util.ArrayList;
import java.text.ParseException;

public class EnderecoDAO {
    
    // Método original que retorna boolean
    public boolean cadastrar(Endereco e) throws ClassNotFoundException{
        String sql = "INSERT INTO endereco (rua, bairro, cidade, numero, cep, complemento, UF, domicilio) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            ps.setString(1, e.getRua());
            ps.setString(2, e.getBairro());
            ps.setString(3, e.getCidade());
            ps.setString(4, e.getNumero());
            ps.setString(5, e.getCep());
            ps.setString(6, e.getComplemento());
            ps.setString(7, e.getUF());
            ps.setBoolean(8, e.isDomicilio());
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("EnderecoDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }
    
    // Novo método que cadastra e retorna o ID gerado
    public int cadastrarERetornarId(Endereco e) throws ClassNotFoundException{
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try{
            conn = ConectaDB.conectar();
            
            // Usar PreparedStatement para evitar SQL Injection e obter o ID gerado
            String sql = "INSERT INTO endereco (rua, bairro, cidade, numero, cep, complemento, UF, domicilio) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            
            pstmt.setString(1, e.getRua());
            pstmt.setString(2, e.getBairro());
            pstmt.setString(3, e.getCidade());
            pstmt.setString(4, e.getNumero());
            pstmt.setString(5, e.getCep());
            pstmt.setString(6, e.getComplemento());
            pstmt.setString(7, e.getUF());
            pstmt.setBoolean(8, e.isDomicilio());
            
            System.out.println("EnderecoDAO SQL: " + sql);
            pstmt.executeUpdate();
            
            // Obter o ID gerado
            rs = pstmt.getGeneratedKeys();
            if (rs.next()) {
                int id = rs.getInt(1);
                System.out.println("EnderecoDAO: cadastro realizado com ID: " + id);
                return id;
            } else {
                System.out.println("EnderecoDAO: erro ao obter ID gerado");
                return -1;
            }
            
        }catch(SQLException ex){
            System.out.println("EnderecoDAO: erro SQL - " + ex.getMessage());
            ex.printStackTrace();
            return -1;
        }finally{
            try{
                if(rs != null) rs.close();
                if(pstmt != null) pstmt.close();
                if(conn != null) conn.close();
            }catch(SQLException ex){
                System.out.println("EnderecoDAO: erro ao fechar conexão - " + ex.getMessage());
            }
        }
    }

    public List<Endereco> consulta_geral() throws ClassNotFoundException, ParseException{
        List<Endereco> lst = new ArrayList<>();
        String sql = "SELECT id, rua, bairro, cidade, numero, cep, complemento, UF, domicilio FROM endereco ORDER BY id ASC";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Endereco e = new Endereco();
                    e.setId(rs.getInt("id"));
                    e.setRua(rs.getString("rua"));
                    e.setBairro(rs.getString("bairro"));
                    e.setCidade(rs.getString("cidade"));
                    e.setNumero(rs.getString("numero"));
                    e.setCep(rs.getString("cep"));
                    e.setComplemento(rs.getString("complemento"));
                    e.setUF(rs.getString("UF"));
                    e.setDomicilio(rs.getBoolean("domicilio"));
                    lst.add(e);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("EnderecoDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public boolean excluir(int p_id) throws ClassNotFoundException{
        String sql = "DELETE FROM endereco WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            ps.setInt(1, p_id);
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("EnderecoDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean alterar(Endereco e) throws ClassNotFoundException{
        String sql = "UPDATE endereco SET rua=?, bairro=?, cidade=?, numero=?, cep=?, complemento=?, UF=?, domicilio=? WHERE id = ?";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return false;
            ps.setString(1, e.getRua());
            ps.setString(2, e.getBairro());
            ps.setString(3, e.getCidade());
            ps.setString(4, e.getNumero());
            ps.setString(5, e.getCep());
            ps.setString(6, e.getComplemento());
            ps.setString(7, e.getUF());
            ps.setBoolean(8, e.isDomicilio());
            ps.setInt(9, e.getId());
            return ps.executeUpdate() > 0;
        }catch(SQLException ex){
            System.out.println("EnderecoDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }
}

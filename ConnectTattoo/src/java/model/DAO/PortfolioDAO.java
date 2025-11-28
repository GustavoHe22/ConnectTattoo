/*
 Documento   : model/DAO/PortfolioDAO.java
 Data : 13/11/2025 16:20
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
import model.Portfolio;
import model.Estilo;

public class PortfolioDAO {
    public boolean inserir(int idTatuador, String nomeTatuador, byte[] imagem) throws ClassNotFoundException{
        String sql = "INSERT INTO portfolio (id_tatuador, nome_tatuador, imagem) VALUES (?, ?, ?)";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS) : null){
            if(ps == null) return false;
            ps.setInt(1, idTatuador);
            ps.setString(2, nomeTatuador);
            ps.setBytes(3, imagem);
            ps.executeUpdate();
            return true;
        }catch(SQLException ex){
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public int inserirERetornarId(int idTatuador, String nomeTatuador, byte[] imagem) throws ClassNotFoundException{
        String sql = "INSERT INTO portfolio (id_tatuador, nome_tatuador, imagem) VALUES (?, ?, ?)";
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS) : null){
            if(ps == null) return -1;
            ps.setInt(1, idTatuador);
            ps.setString(2, nomeTatuador);
            ps.setBytes(3, imagem);
            ps.executeUpdate();
            try(ResultSet rs = ps.getGeneratedKeys()){
                if(rs.next()) return rs.getInt(1);
            }
            return -1;
        }catch(SQLException ex){
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return -1;
        }
    }

    public List<Portfolio> listarPorTatuador(int idTatuador) throws ClassNotFoundException{
        String sql = "SELECT id, id_tatuador, nome_tatuador, imagem FROM portfolio WHERE id_tatuador = ? ORDER BY id DESC";
        List<Portfolio> lst = new ArrayList<Portfolio>();
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            ps.setInt(1, idTatuador);
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Portfolio p = new Portfolio();
                    p.setId(rs.getInt("id"));
                    p.setId_tatuador(rs.getInt("id_tatuador"));
                    p.setNome_tatuador(rs.getString("nome_tatuador"));
                    p.setImagem(rs.getBytes("imagem"));
                    lst.add(p);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public boolean excluir(int id, int ownerId) throws ClassNotFoundException{
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return false;
            try(PreparedStatement ps1 = conn.prepareStatement("DELETE FROM estilo_tatuagem_portfolio WHERE id_portfolio = ?")){
                ps1.setInt(1, id);
                ps1.executeUpdate();
            }
            try(PreparedStatement ps2 = conn.prepareStatement("DELETE FROM portfolio WHERE id = ? AND id_tatuador = ?")){
                ps2.setInt(1, id);
                ps2.setInt(2, ownerId);
                return ps2.executeUpdate() > 0;
            }
        }catch(SQLException ex){
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }
    public boolean savePortfolio(Portfolio p) throws ClassNotFoundException {
        String sql = "INSERT INTO portfolio (id_tatuador, nome_tatuador, imagem) VALUES (?, ?, ?)";
        try (Connection conn = ConectaDB.conectar();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return false;
            ps.setInt(1, p.getId_tatuador());
            ps.setString(2, p.getNome_tatuador());
            if (p.getImagem() != null) {
                ps.setBytes(3, p.getImagem());
            } else {
                ps.setNull(3, java.sql.Types.BLOB);
            }
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean savePortfolio(Portfolio p, InputStream imageStream, int length) throws ClassNotFoundException {
        String sql = "INSERT INTO portfolio (id_tatuador, nome_tatuador, imagem) VALUES (?, ?, ?)";
        try (Connection conn = ConectaDB.conectar();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return false;
            ps.setInt(1, p.getId_tatuador());
            ps.setString(2, p.getNome_tatuador());
            if (imageStream != null && length > 0) {
                ps.setBinaryStream(3, imageStream, length);
            } else {
                ps.setNull(3, java.sql.Types.BLOB);
            }
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public Portfolio getPortfolioById(int id) throws ClassNotFoundException {
        String sql = "SELECT id, id_tatuador, nome_tatuador, imagem FROM portfolio WHERE id = ?";
        try (Connection conn = ConectaDB.conectar();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return null;
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Portfolio p = new Portfolio();
                    p.setId(rs.getInt("id"));
                    p.setId_tatuador(rs.getInt("id_tatuador"));
                    p.setNome_tatuador(rs.getString("nome_tatuador"));
                    p.setImagem(rs.getBytes("imagem"));
                    return p;
                }
            }
            return null;
        } catch (SQLException ex) {
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return null;
        }
    }


    public List<Estilo> listarEstilos() throws ClassNotFoundException{
        String sql = "SELECT id, estilo_tatuagem FROM estilo ORDER BY estilo_tatuagem ASC";
        List<Estilo> lst = new ArrayList<>();
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return lst;
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()){
                    Estilo e = new Estilo();
                    e.setId(rs.getInt("id"));
                    e.setEstilo_tatuagem(rs.getString("estilo_tatuagem"));
                    lst.add(e);
                }
            }
            return lst;
        }catch(SQLException ex){
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public List<Integer> listarEstiloIdsPorPortfolio(int portfolioId) throws ClassNotFoundException{
        String sql = "SELECT id_estilo FROM estilo_tatuagem_portfolio WHERE id_portfolio = ?";
        List<Integer> ids = new ArrayList<>();
        try(Connection conn = ConectaDB.conectar(); PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null){
            if(ps == null) return ids;
            ps.setInt(1, portfolioId);
            try(ResultSet rs = ps.executeQuery()){
                while(rs.next()) ids.add(rs.getInt(1));
            }
            return ids;
        }catch(SQLException ex){
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return ids;
        }
    }

    public boolean substituirEstilosDoPortfolio(int portfolioId, List<Integer> estiloIds) throws ClassNotFoundException{
        String del = "DELETE FROM estilo_tatuagem_portfolio WHERE id_portfolio = ?";
        String ins = "INSERT INTO estilo_tatuagem_portfolio (id_estilo, id_portfolio) VALUES (?, ?)";
        try(Connection conn = ConectaDB.conectar()){
            if(conn == null) return false;
            try(PreparedStatement pd = conn.prepareStatement(del)){
                pd.setInt(1, portfolioId);
                pd.executeUpdate();
            }
            if(estiloIds != null){
                for(Integer eid : estiloIds){
                    try(PreparedStatement pi = conn.prepareStatement(ins)){
                        pi.setInt(1, eid);
                        pi.setInt(2, portfolioId);
                        pi.executeUpdate();
                    }
                }
            }
            return true;
        }catch(SQLException ex){
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean copiarEstilos(int oldPortfolioId, int newPortfolioId) throws ClassNotFoundException{
        List<Integer> estilos = listarEstiloIdsPorPortfolio(oldPortfolioId);
        return substituirEstilosDoPortfolio(newPortfolioId, estilos);
    }

    public List<Portfolio> getPortfoliosByArtist(int id_tatuador) throws ClassNotFoundException {
        String sql = "SELECT id, id_tatuador, nome_tatuador, imagem FROM portfolio WHERE id_tatuador = ? ORDER BY id ASC";
        List<Portfolio> lst = new ArrayList<>();
        try (Connection conn = ConectaDB.conectar();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return lst;
            ps.setInt(1, id_tatuador);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Portfolio p = new Portfolio();
                    p.setId(rs.getInt("id"));
                    p.setId_tatuador(rs.getInt("id_tatuador"));
                    p.setNome_tatuador(rs.getString("nome_tatuador"));
                    p.setImagem(rs.getBytes("imagem"));
                    lst.add(p);
                }
            }
            return lst;
        } catch (SQLException ex) {
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public List<Portfolio> getAllPortfolios() throws ClassNotFoundException {
        String sql = "SELECT id, id_tatuador, nome_tatuador, imagem FROM portfolio ORDER BY id ASC";
        List<Portfolio> lst = new ArrayList<>();
        try (Connection conn = ConectaDB.conectar();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return lst;
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Portfolio p = new Portfolio();
                    p.setId(rs.getInt("id"));
                    p.setId_tatuador(rs.getInt("id_tatuador"));
                    p.setNome_tatuador(rs.getString("nome_tatuador"));
                    p.setImagem(rs.getBytes("imagem"));
                    lst.add(p);
                }
            }
            return lst;
        } catch (SQLException ex) {
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return lst;
        }
    }

    public boolean updatePortfolio(Portfolio p) throws ClassNotFoundException {
        String sql = "UPDATE portfolio SET id_tatuador = ?, nome_tatuador = ?, imagem = ? WHERE id = ?";
        try (Connection conn = ConectaDB.conectar();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return false;
            ps.setInt(1, p.getId_tatuador());
            ps.setString(2, p.getNome_tatuador());
            if (p.getImagem() != null) {
                ps.setBytes(3, p.getImagem());
            } else {
                ps.setNull(3, java.sql.Types.BLOB);
            }
            ps.setInt(4, p.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean updatePortfolio(Portfolio p, InputStream imageStream, int length) throws ClassNotFoundException {
        String sql = "UPDATE portfolio SET id_tatuador = ?, nome_tatuador = ?, imagem = ? WHERE id = ?";
        try (Connection conn = ConectaDB.conectar();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return false;
            ps.setInt(1, p.getId_tatuador());
            ps.setString(2, p.getNome_tatuador());
            if (imageStream != null && length > 0) {
                ps.setBinaryStream(3, imageStream, length);
            } else {
                ps.setNull(3, java.sql.Types.BLOB);
            }
            ps.setInt(4, p.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }

    public boolean deletePortfolio(int id) throws ClassNotFoundException {
        String sql = "DELETE FROM portfolio WHERE id = ?";
        try (Connection conn = ConectaDB.conectar();
             PreparedStatement ps = conn != null ? conn.prepareStatement(sql) : null) {
            if (ps == null) return false;
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            System.out.println("PortfolioDAO: erro SQL - " + ex.getMessage());
            return false;
        }
    }
}

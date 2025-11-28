 /*
  * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
  * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
  */
package config;
import java.sql.*;

/** *
 * @author alunocmc
 */
public class ConectaDB {
    
    public static Connection conectar() throws ClassNotFoundException{
        //com.mysql.cj.jdbc.Driver
        Connection conn = null;
        try{
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/conecttattoo?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC","root","");
            System.out.println("ConectaDB: conexão estabelecida");
        }
        catch(SQLException ex){
            System.out.println("ConectaDB: falha na conexão - " + ex.getMessage());
        }
        return conn;
    }
}

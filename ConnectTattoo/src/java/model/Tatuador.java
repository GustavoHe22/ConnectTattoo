/*
 Documento   : model/Tatuador.java
 Data : 21/11/2025 17:35
 Author     : Victor
*/
 /*
  * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
  * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
  */
package model;
import java.util.Date;

/**
 *
 * @author Adilson Lima
 */
public class Tatuador {
    //Atributos
    private int id;
    private String nome;
    private String email;
    private String telefone;
    private String sexo;
    private String CPF;
    private Date nasc;
    private String senha;
    private int id_endereco;
    private byte[] foto_perfil;
    


// Métodos

    // Setter
    public void setId(int p_id) {
        this.id = p_id;
    }

    public void setNome(String p_nome) {
        this.nome = p_nome;
    }

    public void setEmail(String p_email) {
        this.email = p_email;
    }

    public void setTelefone(String p_telefone) {
        this.telefone = p_telefone;
    }

    public void setSexo(String p_sexo) {
        this.sexo = p_sexo;
    }

    public void setCPF(String p_CPF) {
        this.CPF = p_CPF;
    }

    public void setNasc(Date p_nasc) {
        this.nasc = p_nasc;
    }

    public void setSenha(String p_senha) {
        this.senha = p_senha;
    }

    public void setId_endereco(int p_id_endereco) {
        this.id_endereco = p_id_endereco;
    }

    
    // Getter
    
    public int getId() {
        return this.id;
    }

    public String getNome() {
        return this.nome;
    }

    public String getEmail() {
        return this.email;
    }

    public String getTelefone() {
        return this.telefone;
    }

    public String getSexo() {
        return this.sexo;
    }

    public String getCPF() {
        return this.CPF;
    }

    public Date getNasc() {
        return this.nasc;
    }

    public String getSenha() {
        return this.senha;
    }

    public int getId_endereco() {
        return this.id_endereco;
    }
    public void setFoto_perfil(byte[] p_foto) {
        this.foto_perfil = p_foto;
    }

    public byte[] getFoto_perfil() {
        return this.foto_perfil;
    }

        
}

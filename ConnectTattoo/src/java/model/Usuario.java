/*
 Documento   : model/Usuario.java
 Data : 22/11/2025 09:55
 Author     : Breno
*/
 package model;

import java.util.Date;

public class Usuario {
    private int id;
    private String nome;
    private String email;
    private String sexo;
    private String telefone;
    private String CPF;
    private Date nasc;
    private String senha;
    private byte[] foto_perfil;

    public void setId(int p_id) {
        this.id = p_id;
    }

    public void setNome(String p_nome) {
        this.nome = p_nome;
    }

    public void setEmail(String p_email) {
        this.email = p_email;
    }

    public void setSexo(String p_sexo) {
        this.sexo = p_sexo;
    }

    public void setTelefone(String p_telefone) {
        this.telefone = p_telefone;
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

    public int getId() {
        return this.id;
    }

    public String getNome() {
        return this.nome;
    }

    public String getEmail() {
        return this.email;
    }

    public String getSexo() {
        return this.sexo;
    }

    public String getTelefone() {
        return this.telefone;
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

    public void setFoto_perfil(byte[] p_foto) {
        this.foto_perfil = p_foto;
    }

    public byte[] getFoto_perfil() {
        return this.foto_perfil;
    }
    
    
}

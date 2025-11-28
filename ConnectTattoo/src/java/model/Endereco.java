/*
 Documento   : model/Endereco.java
 Data : 24/11/2025 16:45
 Author     : Victor
*/
 package model;

public class Endereco {
    private int id;
    private String rua;
    private String bairro;
    private String cidade;
    private String numero;
    private String cep;
    private String complemento;
    private String UF;
    private boolean domicilio;

    public void setId(int p_id) {
        this.id = p_id;
    }

    public void setRua(String p_rua) {
        this.rua = p_rua;
    }

    public void setBairro(String p_bairro) {
        this.bairro = p_bairro;
    }

    public void setCidade(String p_cidade) {
        this.cidade = p_cidade;
    }

    public void setNumero(String p_numero) {
        this.numero = p_numero;
    }

    public void setCep(String p_cep) {
        this.cep = p_cep;
    }

    public void setComplemento(String p_complemento) {
        this.complemento = p_complemento;
    }

    public void setUF(String p_UF) {
        this.UF = p_UF;
    }

    public void setDomicilio(boolean p_domicilio) {
        this.domicilio = p_domicilio;
    }

    public int getId() {
        return this.id;
    }

    public String getRua() {
        return this.rua;
    }

    public String getBairro() {
        return this.bairro;
    }

    public String getCidade() {
        return this.cidade;
    }

    public String getNumero() {
        return this.numero;
    }

    public String getCep() {
        return this.cep;
    }

    public String getComplemento() {
        return this.complemento;
    }

    public String getUF() {
        return this.UF;
    }

    public boolean isDomicilio() {
        return this.domicilio;
    }
}

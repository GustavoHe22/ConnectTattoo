/*
 Documento   : model/Portfolio.java
 Data : 23/11/2025 11:10
 Author     : Gustavo
*/
 package model;

public class Portfolio {
    private int id;
    private int id_tatuador;
    private String nome_tatuador;
    private byte[] imagem;
    private String mimeType;

    public void setId(int p_id) {
        this.id = p_id;
    }

    public void setId_tatuador(int p_id_tatuador) {
        this.id_tatuador = p_id_tatuador;
    }

    public void setNome_tatuador(String p_nome_tatuador) {
        this.nome_tatuador = p_nome_tatuador;
    }

    public void setImagem(byte[] p_imagem) {
        this.imagem = p_imagem;
    }

    public void setMimeType(String p_mimeType) {
        this.mimeType = p_mimeType;
    }

    public int getId() {
        return this.id;
    }

    public int getId_tatuador() {
        return this.id_tatuador;
    }

    public String getNome_tatuador() {
        return this.nome_tatuador;
    }

    public byte[] getImagem() {
        return this.imagem;
    }

    public String getMimeType() {
        return this.mimeType;
    }


}

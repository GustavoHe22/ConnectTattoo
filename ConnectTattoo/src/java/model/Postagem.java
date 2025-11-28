/*
 Documento   : model/Postagem.java
 Data : 17/11/2025 15:25
 Author     : Gustavo
*/
 package model;

import java.sql.Timestamp;

public class Postagem {
    private int id;
    private int id_tatuador;
    private String descricao;
    private byte[] imagem;
    private Timestamp data;

    public void setId(int p_id) {
        this.id = p_id;
    }

    public void setId_tatuador(int p_id_tatuador) {
        this.id_tatuador = p_id_tatuador;
    }

    public void setDescricao(String p_descricao) {
        this.descricao = p_descricao;
    }

    public void setImagem(byte[] p_imagem) {
        this.imagem = p_imagem;
    }

    public void setData(Timestamp p_data) {
        this.data = p_data;
    }

    public int getId() {
        return this.id;
    }

    public int getId_tatuador() {
        return this.id_tatuador;
    }

    public String getDescricao() {
        return this.descricao;
    }

    public byte[] getImagem() {
        return this.imagem;
    }

    public Timestamp getData() {
        return this.data;
    }


}

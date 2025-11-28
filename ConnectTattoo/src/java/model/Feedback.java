/*
 Documento   : model/Feedback.java
 Data : 19/11/2025 10:05
 Author     : Breno
*/
 package model;

import java.util.Date;

public class Feedback {
    private int id;
    private String mensagem;
    private Date dataCriacao;
    private int id_tatuador;
    private Integer nota;
    private String nome_usuario;

    public void setId(int p_id) {
        this.id = p_id;
    }

    public void setMensagem(String p_mensagem) {
        this.mensagem = p_mensagem;
    }

    public void setDataCriacao(Date p_dataCriacao) {
        this.dataCriacao = p_dataCriacao;
    }

    public void setId_tatuador(int p_id_tatuador) {
        this.id_tatuador = p_id_tatuador;
    }

    public int getId() {
        return this.id;
    }

    public String getMensagem() {
        return this.mensagem;
    }

    public Date getDataCriacao() {
        return this.dataCriacao;
    }

    public int getId_tatuador() {
        return this.id_tatuador;
    }

    public void setNota(Integer p_nota) {
        this.nota = p_nota;
    }

    public Integer getNota() {
        return this.nota;
    }

    public void setNome_usuario(String p_nome) {
        this.nome_usuario = p_nome;
    }

    public String getNome_usuario() {
        return this.nome_usuario;
    }
}

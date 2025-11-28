/*
 Documento   : model/Interacao.java
 Data : 15/11/2025 09:50
 Author     : Victor
*/
 package model;

import java.sql.Timestamp;

public class Interacao {
    private int id;
    private int id_tatuador;
    private int id_usuario;
    private int id_postagem;
    private Timestamp data;
    private String comentario;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getId_tatuador() { return id_tatuador; }
    public void setId_tatuador(int id_tatuador) { this.id_tatuador = id_tatuador; }

    public int getId_usuario() { return id_usuario; }
    public void setId_usuario(int id_usuario) { this.id_usuario = id_usuario; }

    public int getId_postagem() { return id_postagem; }
    public void setId_postagem(int id_postagem) { this.id_postagem = id_postagem; }

    public Timestamp getData() { return data; }
    public void setData(Timestamp data) { this.data = data; }

    public String getComentario() { return comentario; }
    public void setComentario(String comentario) { this.comentario = comentario; }
}

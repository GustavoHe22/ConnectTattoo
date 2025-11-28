/*
 Documento   : model/Estilo.java
 Data : 20/11/2025 12:40
 Author     : Gustavo
*/
 package model;

public class Estilo {
    private int id;
    private String estilo_tatuagem;

    public void setId(int p_id) { this.id = p_id; }

    public void setEstilo_tatuagem(String p_nome) { this.estilo_tatuagem = p_nome; }

    public int getId() { return this.id; }

    public String getEstilo_tatuagem() { return this.estilo_tatuagem; }
}

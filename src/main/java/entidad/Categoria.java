package entidad;

import java.io.Serializable;

/** Categoria de la carta (Entradas, Sopas, ...). */
public class Categoria implements Serializable {
	private static final long serialVersionUID = 1L;

	private int id;
	private String nombre;
	private String descripcion;
	private String imagen;
	private int orden;
	private boolean estado;
	private int totalPlatos;

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public String getNombre() {
		return nombre;
	}

	public void setNombre(String nombre) {
		this.nombre = nombre;
	}

	public String getDescripcion() {
		return descripcion;
	}

	public void setDescripcion(String descripcion) {
		this.descripcion = descripcion;
	}

	public String getImagen() {
		return imagen;
	}

	public void setImagen(String imagen) {
		this.imagen = imagen;
	}

	public int getOrden() {
		return orden;
	}

	public void setOrden(int orden) {
		this.orden = orden;
	}

	public boolean isEstado() {
		return estado;
	}

	public void setEstado(boolean estado) {
		this.estado = estado;
	}

	public int getTotalPlatos() {
		return totalPlatos;
	}

	public void setTotalPlatos(int totalPlatos) {
		this.totalPlatos = totalPlatos;
	}

}

package entidad;

import java.io.Serializable;

/** Fotografia adicional (galeria) de un plato. */
public class ProductoImagen implements Serializable {
	private static final long serialVersionUID = 1L;

	private int id;
	private int idProducto;
	private String ruta;
	private int orden;

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public int getIdProducto() {
		return idProducto;
	}

	public void setIdProducto(int idProducto) {
		this.idProducto = idProducto;
	}

	public String getRuta() {
		return ruta;
	}

	public void setRuta(String ruta) {
		this.ruta = ruta;
	}

	public int getOrden() {
		return orden;
	}

	public void setOrden(int orden) {
		this.orden = orden;
	}

}

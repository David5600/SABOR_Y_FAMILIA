package entidad;

import java.io.Serializable;
import java.math.BigDecimal;

/** Plato dentro del carrito. El precio es solo informativo: al confirmar se vuelve a leer de la base. */
public class CarritoItem implements Serializable {
	private static final long serialVersionUID = 1L;

	private int idProducto;
	private String nombre;
	private String categoria;
	private String imagen;
	private BigDecimal precio;
	private int cantidad;

	public int getIdProducto() {
		return idProducto;
	}

	public void setIdProducto(int idProducto) {
		this.idProducto = idProducto;
	}

	public String getNombre() {
		return nombre;
	}

	public void setNombre(String nombre) {
		this.nombre = nombre;
	}

	public String getCategoria() {
		return categoria;
	}

	public void setCategoria(String categoria) {
		this.categoria = categoria;
	}

	public String getImagen() {
		return imagen;
	}

	public void setImagen(String imagen) {
		this.imagen = imagen;
	}

	public BigDecimal getPrecio() {
		return precio;
	}

	public void setPrecio(BigDecimal precio) {
		this.precio = precio;
	}

	public int getCantidad() {
		return cantidad;
	}

	public void setCantidad(int cantidad) {
		this.cantidad = cantidad;
	}

	public BigDecimal getSubtotal() {
		return precio.multiply(BigDecimal.valueOf(cantidad));
	}

}

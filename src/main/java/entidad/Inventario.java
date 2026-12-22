package entidad;

import java.io.Serializable;

/** Existencias de un plato. */
public class Inventario implements Serializable {
	private static final long serialVersionUID = 1L;

	private int idProducto;
	private String nombre;
	private String categoria;
	private int stockActual;
	private int stockMinimo;
	private String unidad;
	private boolean bajo;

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

	public int getStockActual() {
		return stockActual;
	}

	public void setStockActual(int stockActual) {
		this.stockActual = stockActual;
	}

	public int getStockMinimo() {
		return stockMinimo;
	}

	public void setStockMinimo(int stockMinimo) {
		this.stockMinimo = stockMinimo;
	}

	public String getUnidad() {
		return unidad;
	}

	public void setUnidad(String unidad) {
		this.unidad = unidad;
	}

	public boolean isBajo() {
		return bajo;
	}

	public void setBajo(boolean bajo) {
		this.bajo = bajo;
	}

}

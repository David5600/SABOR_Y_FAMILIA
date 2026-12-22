package entidad;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/** Plato o bebida de la carta. */
public class Producto implements Serializable {
	private static final long serialVersionUID = 1L;

	private int id;
	private int idCategoria;
	private String categoria;
	private String nombre;
	private String descripcion;
	private BigDecimal precio;
	private String imagen;
	private boolean disponible;
	private boolean destacado;
	private boolean estado;
	private Integer stockActual;
	private Integer stockMinimo;
	private List<ProductoImagen> galeria = new ArrayList<>();

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public int getIdCategoria() {
		return idCategoria;
	}

	public void setIdCategoria(int idCategoria) {
		this.idCategoria = idCategoria;
	}

	public String getCategoria() {
		return categoria;
	}

	public void setCategoria(String categoria) {
		this.categoria = categoria;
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

	public BigDecimal getPrecio() {
		return precio;
	}

	public void setPrecio(BigDecimal precio) {
		this.precio = precio;
	}

	public String getImagen() {
		return imagen;
	}

	public void setImagen(String imagen) {
		this.imagen = imagen;
	}

	public boolean isDisponible() {
		return disponible;
	}

	public void setDisponible(boolean disponible) {
		this.disponible = disponible;
	}

	public boolean isDestacado() {
		return destacado;
	}

	public void setDestacado(boolean destacado) {
		this.destacado = destacado;
	}

	public boolean isEstado() {
		return estado;
	}

	public void setEstado(boolean estado) {
		this.estado = estado;
	}

	public Integer getStockActual() {
		return stockActual;
	}

	public void setStockActual(Integer stockActual) {
		this.stockActual = stockActual;
	}

	public Integer getStockMinimo() {
		return stockMinimo;
	}

	public void setStockMinimo(Integer stockMinimo) {
		this.stockMinimo = stockMinimo;
	}

	public List<ProductoImagen> getGaleria() {
		return galeria;
	}

	public void setGaleria(List<ProductoImagen> galeria) {
		this.galeria = galeria;
	}

	/** Se puede pedir: esta marcado como disponible y, si lleva inventario, queda stock. */
	public boolean isPedible() {
		return disponible && (stockActual == null || stockActual > 0);
	}

	public boolean isPocoStock() {
		return stockActual != null && stockMinimo != null && stockActual <= stockMinimo;
	}

}

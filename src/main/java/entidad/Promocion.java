package entidad;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDate;

/** Promocion que el cliente canjea con un cupon al confirmar el pedido. */
public class Promocion implements Serializable {
	private static final long serialVersionUID = 1L;

	private int id;
	private String titulo;
	private String descripcion;
	private String tipo;
	private BigDecimal valor;
	private String codigo;
	private BigDecimal minimoCompra;
	private LocalDate fechaInicio;
	private LocalDate fechaFin;
	private String imagen;
	private boolean activa;
	private BigDecimal descuentoCalculado;

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public String getTitulo() {
		return titulo;
	}

	public void setTitulo(String titulo) {
		this.titulo = titulo;
	}

	public String getDescripcion() {
		return descripcion;
	}

	public void setDescripcion(String descripcion) {
		this.descripcion = descripcion;
	}

	public String getTipo() {
		return tipo;
	}

	public void setTipo(String tipo) {
		this.tipo = tipo;
	}

	public BigDecimal getValor() {
		return valor;
	}

	public void setValor(BigDecimal valor) {
		this.valor = valor;
	}

	public String getCodigo() {
		return codigo;
	}

	public void setCodigo(String codigo) {
		this.codigo = codigo;
	}

	public BigDecimal getMinimoCompra() {
		return minimoCompra;
	}

	public void setMinimoCompra(BigDecimal minimoCompra) {
		this.minimoCompra = minimoCompra;
	}

	public LocalDate getFechaInicio() {
		return fechaInicio;
	}

	public void setFechaInicio(LocalDate fechaInicio) {
		this.fechaInicio = fechaInicio;
	}

	public LocalDate getFechaFin() {
		return fechaFin;
	}

	public void setFechaFin(LocalDate fechaFin) {
		this.fechaFin = fechaFin;
	}

	public String getImagen() {
		return imagen;
	}

	public void setImagen(String imagen) {
		this.imagen = imagen;
	}

	public boolean isActiva() {
		return activa;
	}

	public void setActiva(boolean activa) {
		this.activa = activa;
	}

	public BigDecimal getDescuentoCalculado() {
		return descuentoCalculado;
	}

	public void setDescuentoCalculado(BigDecimal descuentoCalculado) {
		this.descuentoCalculado = descuentoCalculado;
	}

	/** Texto corto para la etiqueta de la tarjeta: "10% dscto." o "S/ 15 dscto.". */
	public String getEtiquetaDescuento() {
		if (valor == null) {
			return "";
		}
		if ("PORCENTAJE".equals(tipo)) {
			return valor.stripTrailingZeros().toPlainString() + "% dscto.";
		}
		return "S/ " + valor.stripTrailingZeros().toPlainString() + " dscto.";
	}

	public boolean isVigente() {
		java.time.LocalDate hoy = java.time.LocalDate.now();
		return activa && fechaInicio != null && fechaFin != null
				&& !hoy.isBefore(fechaInicio) && !hoy.isAfter(fechaFin);
	}

}

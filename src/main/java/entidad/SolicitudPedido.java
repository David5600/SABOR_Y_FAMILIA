package entidad;

import java.time.LocalDateTime;

/** Datos del formulario de confirmacion del pedido, ya validados. */
public class SolicitudPedido {
	private int idUsuario;
	private String modalidad;
	private Integer idMesa;
	private LocalDateTime fechaRecojo;
	private String observaciones;
	private Integer idZona;
	private String direccion;
	private String referenciaEntrega;
	private String telefonoEntrega;
	private String metodoPago;
	private String referenciaPago;
	private String codigoCupon;

	public int getIdUsuario() {
		return idUsuario;
	}

	public void setIdUsuario(int idUsuario) {
		this.idUsuario = idUsuario;
	}

	public String getModalidad() {
		return modalidad;
	}

	public void setModalidad(String modalidad) {
		this.modalidad = modalidad;
	}

	public Integer getIdMesa() {
		return idMesa;
	}

	public void setIdMesa(Integer idMesa) {
		this.idMesa = idMesa;
	}

	public LocalDateTime getFechaRecojo() {
		return fechaRecojo;
	}

	public void setFechaRecojo(LocalDateTime fechaRecojo) {
		this.fechaRecojo = fechaRecojo;
	}

	public String getObservaciones() {
		return observaciones;
	}

	public void setObservaciones(String observaciones) {
		this.observaciones = observaciones;
	}

	public Integer getIdZona() {
		return idZona;
	}

	public void setIdZona(Integer idZona) {
		this.idZona = idZona;
	}

	public String getDireccion() {
		return direccion;
	}

	public void setDireccion(String direccion) {
		this.direccion = direccion;
	}

	public String getReferenciaEntrega() {
		return referenciaEntrega;
	}

	public void setReferenciaEntrega(String referenciaEntrega) {
		this.referenciaEntrega = referenciaEntrega;
	}

	public String getTelefonoEntrega() {
		return telefonoEntrega;
	}

	public void setTelefonoEntrega(String telefonoEntrega) {
		this.telefonoEntrega = telefonoEntrega;
	}

	public String getMetodoPago() {
		return metodoPago;
	}

	public void setMetodoPago(String metodoPago) {
		this.metodoPago = metodoPago;
	}

	public String getReferenciaPago() {
		return referenciaPago;
	}

	public void setReferenciaPago(String referenciaPago) {
		this.referenciaPago = referenciaPago;
	}

	public String getCodigoCupon() {
		return codigoCupon;
	}

	public void setCodigoCupon(String codigoCupon) {
		this.codigoCupon = codigoCupon;
	}

}

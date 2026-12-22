package entidad;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/** Pedido de un cliente. Para las listas solo se llenan los datos de resumen; el detalle carga todo. */
public class Pedido implements Serializable {
	private static final long serialVersionUID = 1L;

	private int id;
	private String codigo;
	private int idUsuario;
	private String cliente;
	private String nombres;
	private String apellidos;
	private String correo;
	private String telefonoCliente;
	private String modalidad;
	private String estado;
	private BigDecimal subtotal;
	private BigDecimal descuento;
	private BigDecimal costoEnvio;
	private BigDecimal total;
	private Integer idPromocion;
	private String codigoCupon;
	private Integer idMesa;
	private Integer numeroMesa;
	private Integer capacidadMesa;
	private LocalDateTime fechaRecojo;
	private String observaciones;
	private LocalDateTime fechaPedido;
	private LocalDateTime fechaActualizacion;
	private int items;
	private Integer idPago;
	private String metodoPago;
	private String estadoPago;
	private String codigoOperacion;
	private String referenciaPago;
	private LocalDateTime fechaPago;
	private Integer idZona;
	private String zona;
	private String direccion;
	private String referenciaEntrega;
	private String telefonoEntrega;
	private LocalDateTime fechaSalida;
	private LocalDateTime fechaEntrega;
	private Integer tiempoEstimadoMin;
	private List<DetallePedido> detalle = new ArrayList<>();
	private List<HistorialEstado> historial = new ArrayList<>();

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public String getCodigo() {
		return codigo;
	}

	public void setCodigo(String codigo) {
		this.codigo = codigo;
	}

	public int getIdUsuario() {
		return idUsuario;
	}

	public void setIdUsuario(int idUsuario) {
		this.idUsuario = idUsuario;
	}

	public String getCliente() {
		return cliente;
	}

	public void setCliente(String cliente) {
		this.cliente = cliente;
	}

	public String getNombres() {
		return nombres;
	}

	public void setNombres(String nombres) {
		this.nombres = nombres;
	}

	public String getApellidos() {
		return apellidos;
	}

	public void setApellidos(String apellidos) {
		this.apellidos = apellidos;
	}

	public String getCorreo() {
		return correo;
	}

	public void setCorreo(String correo) {
		this.correo = correo;
	}

	public String getTelefonoCliente() {
		return telefonoCliente;
	}

	public void setTelefonoCliente(String telefonoCliente) {
		this.telefonoCliente = telefonoCliente;
	}

	public String getModalidad() {
		return modalidad;
	}

	public void setModalidad(String modalidad) {
		this.modalidad = modalidad;
	}

	public String getEstado() {
		return estado;
	}

	public void setEstado(String estado) {
		this.estado = estado;
	}

	public BigDecimal getSubtotal() {
		return subtotal;
	}

	public void setSubtotal(BigDecimal subtotal) {
		this.subtotal = subtotal;
	}

	public BigDecimal getDescuento() {
		return descuento;
	}

	public void setDescuento(BigDecimal descuento) {
		this.descuento = descuento;
	}

	public BigDecimal getCostoEnvio() {
		return costoEnvio;
	}

	public void setCostoEnvio(BigDecimal costoEnvio) {
		this.costoEnvio = costoEnvio;
	}

	public BigDecimal getTotal() {
		return total;
	}

	public void setTotal(BigDecimal total) {
		this.total = total;
	}

	public Integer getIdPromocion() {
		return idPromocion;
	}

	public void setIdPromocion(Integer idPromocion) {
		this.idPromocion = idPromocion;
	}

	public String getCodigoCupon() {
		return codigoCupon;
	}

	public void setCodigoCupon(String codigoCupon) {
		this.codigoCupon = codigoCupon;
	}

	public Integer getIdMesa() {
		return idMesa;
	}

	public void setIdMesa(Integer idMesa) {
		this.idMesa = idMesa;
	}

	public Integer getNumeroMesa() {
		return numeroMesa;
	}

	public void setNumeroMesa(Integer numeroMesa) {
		this.numeroMesa = numeroMesa;
	}

	public Integer getCapacidadMesa() {
		return capacidadMesa;
	}

	public void setCapacidadMesa(Integer capacidadMesa) {
		this.capacidadMesa = capacidadMesa;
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

	public LocalDateTime getFechaPedido() {
		return fechaPedido;
	}

	public void setFechaPedido(LocalDateTime fechaPedido) {
		this.fechaPedido = fechaPedido;
	}

	public LocalDateTime getFechaActualizacion() {
		return fechaActualizacion;
	}

	public void setFechaActualizacion(LocalDateTime fechaActualizacion) {
		this.fechaActualizacion = fechaActualizacion;
	}

	public int getItems() {
		return items;
	}

	public void setItems(int items) {
		this.items = items;
	}

	public Integer getIdPago() {
		return idPago;
	}

	public void setIdPago(Integer idPago) {
		this.idPago = idPago;
	}

	public String getMetodoPago() {
		return metodoPago;
	}

	public void setMetodoPago(String metodoPago) {
		this.metodoPago = metodoPago;
	}

	public String getEstadoPago() {
		return estadoPago;
	}

	public void setEstadoPago(String estadoPago) {
		this.estadoPago = estadoPago;
	}

	public String getCodigoOperacion() {
		return codigoOperacion;
	}

	public void setCodigoOperacion(String codigoOperacion) {
		this.codigoOperacion = codigoOperacion;
	}

	public String getReferenciaPago() {
		return referenciaPago;
	}

	public void setReferenciaPago(String referenciaPago) {
		this.referenciaPago = referenciaPago;
	}

	public LocalDateTime getFechaPago() {
		return fechaPago;
	}

	public void setFechaPago(LocalDateTime fechaPago) {
		this.fechaPago = fechaPago;
	}

	public Integer getIdZona() {
		return idZona;
	}

	public void setIdZona(Integer idZona) {
		this.idZona = idZona;
	}

	public String getZona() {
		return zona;
	}

	public void setZona(String zona) {
		this.zona = zona;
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

	public LocalDateTime getFechaSalida() {
		return fechaSalida;
	}

	public void setFechaSalida(LocalDateTime fechaSalida) {
		this.fechaSalida = fechaSalida;
	}

	public LocalDateTime getFechaEntrega() {
		return fechaEntrega;
	}

	public void setFechaEntrega(LocalDateTime fechaEntrega) {
		this.fechaEntrega = fechaEntrega;
	}

	public Integer getTiempoEstimadoMin() {
		return tiempoEstimadoMin;
	}

	public void setTiempoEstimadoMin(Integer tiempoEstimadoMin) {
		this.tiempoEstimadoMin = tiempoEstimadoMin;
	}

	public List<DetallePedido> getDetalle() {
		return detalle;
	}

	public void setDetalle(List<DetallePedido> detalle) {
		this.detalle = detalle;
	}

	public List<HistorialEstado> getHistorial() {
		return historial;
	}

	public void setHistorial(List<HistorialEstado> historial) {
		this.historial = historial;
	}

	public util.enums.EstadoPedido getEstadoEnum() {
		return util.enums.EstadoPedido.desde(estado);
	}

	public util.enums.Modalidad getModalidadEnum() {
		return util.enums.Modalidad.desde(modalidad);
	}

	/** Estados a los que puede pasar ahora (vacio si ya esta finalizado). */
	public List<util.enums.EstadoPedido> getSiguientesEstados() {
		util.enums.EstadoPedido actual = getEstadoEnum();
		util.enums.Modalidad mod = getModalidadEnum();
		return (actual == null || mod == null) ? new ArrayList<>() : actual.siguientes(mod);
	}

	public boolean isFinalizado() {
		util.enums.EstadoPedido actual = getEstadoEnum();
		return actual != null && actual.isFinal();
	}

	/** El cliente solo puede cancelar mientras nadie lo ha confirmado. */
	public boolean isCancelablePorCliente() {
		return util.enums.EstadoPedido.PENDIENTE.name().equals(estado);
	}

}

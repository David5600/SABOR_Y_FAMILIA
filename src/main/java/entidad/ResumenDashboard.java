package entidad;

import java.io.Serializable;
import java.math.BigDecimal;

/** Cifras del panel del administrador. */
public class ResumenDashboard implements Serializable {
	private static final long serialVersionUID = 1L;

	private int totalUsuarios;
	private int totalTrabajadores;
	private int pedidosHoy;
	private int pedidosPendientes;
	private int pedidosEnCurso;
	private int pedidosCompletados;
	private BigDecimal ingresos;
	private BigDecimal ingresosHoy;
	private int productosDisponibles;
	private int productosPocoStock;

	public int getTotalUsuarios() {
		return totalUsuarios;
	}

	public void setTotalUsuarios(int totalUsuarios) {
		this.totalUsuarios = totalUsuarios;
	}

	public int getTotalTrabajadores() {
		return totalTrabajadores;
	}

	public void setTotalTrabajadores(int totalTrabajadores) {
		this.totalTrabajadores = totalTrabajadores;
	}

	public int getPedidosHoy() {
		return pedidosHoy;
	}

	public void setPedidosHoy(int pedidosHoy) {
		this.pedidosHoy = pedidosHoy;
	}

	public int getPedidosPendientes() {
		return pedidosPendientes;
	}

	public void setPedidosPendientes(int pedidosPendientes) {
		this.pedidosPendientes = pedidosPendientes;
	}

	public int getPedidosEnCurso() {
		return pedidosEnCurso;
	}

	public void setPedidosEnCurso(int pedidosEnCurso) {
		this.pedidosEnCurso = pedidosEnCurso;
	}

	public int getPedidosCompletados() {
		return pedidosCompletados;
	}

	public void setPedidosCompletados(int pedidosCompletados) {
		this.pedidosCompletados = pedidosCompletados;
	}

	public BigDecimal getIngresos() {
		return ingresos;
	}

	public void setIngresos(BigDecimal ingresos) {
		this.ingresos = ingresos;
	}

	public BigDecimal getIngresosHoy() {
		return ingresosHoy;
	}

	public void setIngresosHoy(BigDecimal ingresosHoy) {
		this.ingresosHoy = ingresosHoy;
	}

	public int getProductosDisponibles() {
		return productosDisponibles;
	}

	public void setProductosDisponibles(int productosDisponibles) {
		this.productosDisponibles = productosDisponibles;
	}

	public int getProductosPocoStock() {
		return productosPocoStock;
	}

	public void setProductosPocoStock(int productosPocoStock) {
		this.productosPocoStock = productosPocoStock;
	}

}

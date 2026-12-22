package entidad;

import java.io.Serializable;
import java.math.BigDecimal;

/** Totales de un periodo. */
public class ResumenReporte implements Serializable {
	private static final long serialVersionUID = 1L;

	private int pedidos;
	private BigDecimal ventas;
	private BigDecimal ticketPromedio;
	private int cancelados;
	private int entregados;

	public int getPedidos() {
		return pedidos;
	}

	public void setPedidos(int pedidos) {
		this.pedidos = pedidos;
	}

	public BigDecimal getVentas() {
		return ventas;
	}

	public void setVentas(BigDecimal ventas) {
		this.ventas = ventas;
	}

	public BigDecimal getTicketPromedio() {
		return ticketPromedio;
	}

	public void setTicketPromedio(BigDecimal ticketPromedio) {
		this.ticketPromedio = ticketPromedio;
	}

	public int getCancelados() {
		return cancelados;
	}

	public void setCancelados(int cancelados) {
		this.cancelados = cancelados;
	}

	public int getEntregados() {
		return entregados;
	}

	public void setEntregados(int entregados) {
		this.entregados = entregados;
	}

}

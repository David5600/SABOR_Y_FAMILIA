package entidad;

import java.io.Serializable;
import java.math.BigDecimal;

/** Fila generica de un reporte: una etiqueta con una cantidad y un monto. */
public class FilaReporte implements Serializable {
	private static final long serialVersionUID = 1L;

	private String etiqueta;
	private long cantidad;
	private BigDecimal monto;

	public String getEtiqueta() {
		return etiqueta;
	}

	public void setEtiqueta(String etiqueta) {
		this.etiqueta = etiqueta;
	}

	public long getCantidad() {
		return cantidad;
	}

	public void setCantidad(long cantidad) {
		this.cantidad = cantidad;
	}

	public BigDecimal getMonto() {
		return monto;
	}

	public void setMonto(BigDecimal monto) {
		this.monto = monto;
	}

}

package entidad;

import java.io.Serializable;
import java.math.BigDecimal;

/** Zona de reparto con su tarifa de envio. */
public class ZonaDelivery implements Serializable {
	private static final long serialVersionUID = 1L;

	private int id;
	private String nombre;
	private BigDecimal costoEnvio;
	private int tiempoEstimadoMin;
	private boolean activa;

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public String getNombre() {
		return nombre;
	}

	public void setNombre(String nombre) {
		this.nombre = nombre;
	}

	public BigDecimal getCostoEnvio() {
		return costoEnvio;
	}

	public void setCostoEnvio(BigDecimal costoEnvio) {
		this.costoEnvio = costoEnvio;
	}

	public int getTiempoEstimadoMin() {
		return tiempoEstimadoMin;
	}

	public void setTiempoEstimadoMin(int tiempoEstimadoMin) {
		this.tiempoEstimadoMin = tiempoEstimadoMin;
	}

	public boolean isActiva() {
		return activa;
	}

	public void setActiva(boolean activa) {
		this.activa = activa;
	}

}

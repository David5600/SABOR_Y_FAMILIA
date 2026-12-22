package entidad;

import java.io.Serializable;

/** Parametro de configuracion general. */
public class ConfigItem implements Serializable {
	private static final long serialVersionUID = 1L;

	private String clave;
	private String valor;
	private String descripcion;

	public String getClave() {
		return clave;
	}

	public void setClave(String clave) {
		this.clave = clave;
	}

	public String getValor() {
		return valor;
	}

	public void setValor(String valor) {
		this.valor = valor;
	}

	public String getDescripcion() {
		return descripcion;
	}

	public void setDescripcion(String descripcion) {
		this.descripcion = descripcion;
	}

}

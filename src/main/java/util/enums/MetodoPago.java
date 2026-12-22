package util.enums;

public enum MetodoPago {
	EFECTIVO("Efectivo", "bi-cash-coin"),
	TARJETA("Tarjeta (simulada)", "bi-credit-card"),
	YAPE("Yape (simulado)", "bi-phone"),
	PLIN("Plin (simulado)", "bi-phone-vibrate");

	private final String etiqueta;
	private final String icono;

	MetodoPago(String etiqueta, String icono) {
		this.etiqueta = etiqueta;
		this.icono = icono;
	}

	public String getCodigo() {
		return name();
	}

	public String getEtiqueta() {
		return etiqueta;
	}

	public String getIcono() {
		return icono;
	}

	public static MetodoPago desde(String texto) {
		if (texto == null) {
			return null;
		}
		try {
			return valueOf(texto.trim().toUpperCase());
		} catch (IllegalArgumentException e) {
			return null;
		}
	}
}

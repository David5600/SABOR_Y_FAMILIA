package util.enums;

public enum Modalidad {
	DELIVERY("Delivery", "bi-bicycle"),
	RECOJO("Recojo en local", "bi-bag-check"),
	MESA("Atención en mesa", "bi-cup-hot");

	private final String etiqueta;
	private final String icono;

	Modalidad(String etiqueta, String icono) {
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

	public static Modalidad desde(String texto) {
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

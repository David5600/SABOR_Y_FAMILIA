package util.enums;

public enum EstadoMesa {
	DISPONIBLE("Disponible", "estado-entregado"),
	OCUPADA("Ocupada", "estado-cancelado"),
	RESERVADA("Reservada", "estado-pendiente"),
	INACTIVA("Inactiva", "estado-inactivo");

	private final String etiqueta;
	private final String claseCss;

	EstadoMesa(String etiqueta, String claseCss) {
		this.etiqueta = etiqueta;
		this.claseCss = claseCss;
	}

	public String getCodigo() {
		return name();
	}

	public String getEtiqueta() {
		return etiqueta;
	}

	public String getClaseCss() {
		return claseCss;
	}

	public static EstadoMesa desde(String texto) {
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

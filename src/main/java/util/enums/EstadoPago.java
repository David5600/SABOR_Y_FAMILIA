package util.enums;

public enum EstadoPago {
	PENDIENTE("Pendiente", "estado-pendiente"),
	PAGADO("Pagado", "estado-entregado"),
	ANULADO("Anulado", "estado-cancelado");

	private final String etiqueta;
	private final String claseCss;

	EstadoPago(String etiqueta, String claseCss) {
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

	public static EstadoPago desde(String texto) {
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

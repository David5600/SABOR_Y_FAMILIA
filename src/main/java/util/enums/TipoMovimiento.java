package util.enums;

public enum TipoMovimiento {
	ENTRADA("Entrada (suma al stock)"),
	SALIDA("Salida (resta del stock)"),
	AJUSTE("Ajuste (fija el stock en la cantidad indicada)");

	private final String etiqueta;

	TipoMovimiento(String etiqueta) {
		this.etiqueta = etiqueta;
	}

	public String getCodigo() {
		return name();
	}

	public String getEtiqueta() {
		return etiqueta;
	}

	public static TipoMovimiento desde(String texto) {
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

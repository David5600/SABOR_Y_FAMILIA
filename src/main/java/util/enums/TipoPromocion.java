package util.enums;

public enum TipoPromocion {
	PORCENTAJE("Porcentaje (%)"),
	MONTO("Monto fijo (S/)");

	private final String etiqueta;

	TipoPromocion(String etiqueta) {
		this.etiqueta = etiqueta;
	}

	public String getCodigo() {
		return name();
	}

	public String getEtiqueta() {
		return etiqueta;
	}

	public static TipoPromocion desde(String texto) {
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

package util.enums;

public enum Turno {
	MANANA("Mañana"),
	TARDE("Tarde"),
	NOCHE("Noche"),
	COMPLETO("Jornada completa");

	private final String etiqueta;

	Turno(String etiqueta) {
		this.etiqueta = etiqueta;
	}

	public String getCodigo() {
		return name();
	}

	public String getEtiqueta() {
		return etiqueta;
	}

	public static Turno desde(String texto) {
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

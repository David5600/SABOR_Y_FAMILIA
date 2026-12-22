package util;

/** Regla de negocio incumplida; el mensaje esta pensado para mostrarse al usuario tal cual. */
public class NegocioException extends RuntimeException {
	private static final long serialVersionUID = 1L;

	public NegocioException(String mensaje) {
		super(mensaje);
	}
}

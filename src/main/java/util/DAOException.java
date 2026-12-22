package util;

/** Fallo tecnico al hablar con la base de datos (conexion caida, SQL mal formado...). */
public class DAOException extends RuntimeException {
	private static final long serialVersionUID = 1L;

	public DAOException(String mensaje, Throwable causa) {
		super(mensaje, causa);
	}
}

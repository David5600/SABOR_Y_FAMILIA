package util;

/** Valores fijos compartidos por toda la aplicacion. */
public final class Constantes {

	// Roles: coinciden con la columna roles.nombre de la base de datos
	public static final String ROL_ADMINISTRADOR = "ADMINISTRADOR";
	public static final String ROL_TRABAJADOR = "TRABAJADOR";
	public static final String ROL_USUARIO = "USUARIO";

	// Atributos de sesion y de contexto
	public static final String SESION_USUARIO = "usuarioLogueado";
	public static final String SESION_CARRITO = "carrito";
	public static final String SESION_CSRF = "csrfToken";
	public static final String SESION_DESTINO = "destinoTrasLogin";
	public static final String FLASH_OK = "flashOk";
	public static final String FLASH_ERROR = "flashError";
	public static final String CONTEXTO_CONFIG = "config";
	public static final String CONTEXTO_CONECTADOS = "usuariosConectados";

	public static final int TIEMPO_INACTIVIDAD = 30 * 60; // segundos
	public static final int MAX_CANTIDAD_POR_PLATO = 20;
	public static final int MINUTOS_TOKEN_RECUPERACION = 30;
	public static final int MAX_BYTES_IMAGEN = 3 * 1024 * 1024;

	private Constantes() {
	}
}

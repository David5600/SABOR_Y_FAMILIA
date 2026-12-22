package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Unico punto de conexion con MySQL.
 *
 * Para configurar tu equipo solo cambia USUARIO, CLAVE y (si hace falta) BASE_DE_DATOS.
 * Ningun otro archivo del proyecto contiene datos de conexion.
 */
public final class Conexion {

	// ====================== EDITA SOLO ESTAS TRES LINEAS ======================
	private static final String USUARIO = "root";
	private static final String CLAVE = "TU_CLAVE_DE_MYSQL";
	private static final String BASE_DE_DATOS = "BD_SABOR_FAMILIA";
	// ==========================================================================

	private static final String SERVIDOR = "localhost";
	private static final String PUERTO = "3306";

	private Conexion() {
	}

	/**
	 * Abre una conexion nueva. Quien la pide debe cerrarla (try-with-resources).
	 * Las propiedades de sistema sf.db.usuario / sf.db.clave / sf.db.nombre / sf.db.servidor
	 * permiten cambiar los valores sin tocar el codigo (solo se usan en pruebas automaticas).
	 */
	public static Connection getConnection() {
		String usuario = System.getProperty("sf.db.usuario", USUARIO);
		String clave = System.getProperty("sf.db.clave", CLAVE);
		String base = System.getProperty("sf.db.nombre", BASE_DE_DATOS);
		String servidor = System.getProperty("sf.db.servidor", SERVIDOR);

		String url = "jdbc:mysql://" + servidor + ":" + PUERTO + "/" + base
				+ "?useSSL=false&allowPublicKeyRetrieval=true"
				+ "&useUnicode=true&characterEncoding=UTF-8";
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			return DriverManager.getConnection(url, usuario, clave);
		} catch (ClassNotFoundException e) {
			throw new DAOException("No se encontro el driver de MySQL. Agrega mysql-connector-j-9.1.0.jar al Build Path "
					+ "y a WEB-INF/lib.", e);
		} catch (SQLException e) {
			throw new DAOException("No se pudo conectar con MySQL (" + e.getMessage() + "). Revisa usuario, clave y "
					+ "nombre de la base en util/Conexion.java y que el script SQL este ejecutado.", e);
		}
	}

	/** Prueba rapida usada por test.TestConexion. */
	public static boolean probar() {
		try (Connection cn = getConnection()) {
			return cn.isValid(3);
		} catch (SQLException | DAOException e) {
			System.err.println(e.getMessage());
			return false;
		}
	}
}

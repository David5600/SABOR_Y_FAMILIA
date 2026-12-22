package util;

import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.Reader;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Unico punto de conexion con MySQL.
 *
 * Las credenciales NO viven en esta clase: se leen de un archivo externo
 * database.properties que esta excluido de Git (ver .gitignore). La plantilla
 * sin credenciales reales esta en src/main/resources/database.properties.example.
 *
 * Ubicacion del archivo (en este orden):
 *   1. Ruta indicada por la propiedad de sistema -Dsf.db.archivo=RUTA
 *   2. Recurso del classpath: /database.properties
 *      En Eclipse: src/main/resources/database.properties se copia a build/classes
 *      y, al ejecutar en Tomcat 9, a WEB-INF/classes. Funciona igual en pruebas
 *      (Run As > Java Application) y en la web desplegada (Run on Server / WAR).
 *
 * Las propiedades de sistema sf.db.usuario, sf.db.clave, sf.db.nombre,
 * sf.db.servidor y sf.db.puerto tienen prioridad sobre el archivo (se usan en
 * las pruebas automatizadas). Ningun valor sensible se imprime ni se registra.
 */
public final class Conexion {

	private static final String ARCHIVO = "database.properties";
	private static final String PROP_ARCHIVO = "sf.db.archivo";

	// Valores por defecto NO sensibles (los datos sensibles solo salen del archivo o de -Dsf.db.*)
	private static final String SERVIDOR_POR_DEFECTO = "localhost";
	private static final String PUERTO_POR_DEFECTO = "3306";
	private static final String BASE_POR_DEFECTO = "BD_SABOR_FAMILIA";

	private static final Properties CONFIG = new Properties();
	private static final String ERROR_CONFIG;

	static {
		String error = null;
		String ruta = System.getProperty(PROP_ARCHIVO);
		if (ruta != null && !ruta.isBlank()) {
			String rutaLimpia = ruta.trim();
			try (Reader in = Files.newBufferedReader(Paths.get(rutaLimpia), StandardCharsets.UTF_8)) {
				CONFIG.load(in);
			} catch (IOException | InvalidPathException e) {
				error = "No se pudo leer el archivo indicado en -D" + PROP_ARCHIVO + "=" + rutaLimpia + ".";
			}
		} else {
			try (InputStream in = Conexion.class.getResourceAsStream("/" + ARCHIVO)) {
				if (in == null) {
					error = "No se encontro " + ARCHIVO + " en el classpath.";
				} else {
					try (Reader reader = new InputStreamReader(in, StandardCharsets.UTF_8)) {
						CONFIG.load(reader);
					}
				}
			} catch (IOException e) {
				error = "No se pudo leer " + ARCHIVO + " del classpath.";
			}
		}
		ERROR_CONFIG = error;
	}

	private Conexion() {
	}

	/** Lee un valor: primero la propiedad de sistema, luego el archivo y por ultimo el valor por defecto. */
	private static String valor(String propiedadSistema, String claveArchivo, String porDefecto) {
		String valor = System.getProperty(propiedadSistema);
		if (valor == null) {
			valor = CONFIG.getProperty(claveArchivo);
		}
		return valor != null ? valor : porDefecto;
	}

	private static String mensajeConfiguracionFaltante(boolean faltaUsuario, boolean faltaClave) {
		StringBuilder sb = new StringBuilder("Falta configurar ");
		if (faltaUsuario && faltaClave) {
			sb.append("el usuario y la clave");
		} else if (faltaUsuario) {
			sb.append("el usuario");
		} else {
			sb.append("la clave");
		}
		sb.append(" de MySQL. ");
		if (ERROR_CONFIG != null) {
			sb.append(ERROR_CONFIG).append(' ');
		}
		sb.append("Copia database.properties.example como src/main/resources/database.properties y completa tus datos ")
				.append("(o indica otra ruta con -D").append(PROP_ARCHIVO).append("=RUTA, o usa -Dsf.db.usuario / -Dsf.db.clave).");
		return sb.toString();
	}

	/**
	 * Abre una conexion nueva. Quien la pide debe cerrarla (try-with-resources).
	 * Las propiedades de sistema sf.db.usuario / sf.db.clave / sf.db.nombre / sf.db.servidor / sf.db.puerto
	 * tienen prioridad sobre database.properties (se usan en pruebas automaticas).
	 */
	public static Connection getConnection() {
		String usuario = valor("sf.db.usuario", "usuario", null);
		String clave = valor("sf.db.clave", "clave", null);
		String base = valor("sf.db.nombre", "nombre", BASE_POR_DEFECTO);
		String servidor = valor("sf.db.servidor", "servidor", SERVIDOR_POR_DEFECTO);
		String puerto = valor("sf.db.puerto", "puerto", PUERTO_POR_DEFECTO);

		if (usuario == null || clave == null) {
			throw new DAOException(mensajeConfiguracionFaltante(usuario == null, clave == null), null);
		}

		String url = "jdbc:mysql://" + servidor + ":" + puerto + "/" + base
				+ "?useSSL=false&allowPublicKeyRetrieval=true"
				+ "&useUnicode=true&characterEncoding=UTF-8";
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			return DriverManager.getConnection(url, usuario, clave);
		} catch (ClassNotFoundException e) {
			throw new DAOException("No se encontro el driver de MySQL. Agrega mysql-connector-j-9.1.0.jar al Build Path "
					+ "y a WEB-INF/lib.", e);
		} catch (SQLException e) {
			throw new DAOException("No se pudo conectar con MySQL (" + e.getMessage() + "). Revisa usuario, clave, "
					+ "servidor, puerto y nombre de la base en database.properties (o en las propiedades -Dsf.db.*) "
					+ "y que el script SQL este ejecutado.", e);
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

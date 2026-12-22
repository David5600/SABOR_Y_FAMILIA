package listeners;

import java.sql.Driver;
import java.sql.DriverManager;
import java.util.Collections;
import java.util.Enumeration;
import java.util.LinkedHashMap;
import java.util.Map;

import javax.servlet.ServletContext;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

import dao.DAOFactory;
import util.Archivos;
import util.Constantes;

/** Al arrancar: carga la configuracion del restaurante. Al detener: libera los drivers JDBC. */
@WebListener
public class AppListener implements ServletContextListener {

	@Override
	public void contextInitialized(ServletContextEvent evento) {
		ServletContext contexto = evento.getServletContext();
		cargarConfiguracion(contexto);
		try {
			System.out.println("[Sabor & Familia] Imagenes subidas en: " + Archivos.directorio());
		} catch (RuntimeException e) {
			System.err.println("[Sabor & Familia] " + e.getMessage());
		}
	}

	/** Lee la tabla configuracion y la deja en el contexto como ${applicationScope.config}. */
	public static void cargarConfiguracion(ServletContext contexto) {
		Map<String, String> config;
		try {
			config = DAOFactory.getDaoFactory(DAOFactory.MYSQL).getConfiguracion().comoMapa();
		} catch (RuntimeException e) {
			// Si la base aun no esta lista la web igual arranca y muestra el aviso de conexion al entrar
			System.err.println("[Sabor & Familia] No se pudo leer la configuracion: " + e.getMessage());
			config = new LinkedHashMap<>();
			config.put("nombre_restaurante", "Sabor & Familia");
			config.put("eslogan", "La sazón de casa, servida en familia");
		}
		contexto.setAttribute(Constantes.CONTEXTO_CONFIG, Collections.unmodifiableMap(config));
	}

	@Override
	public void contextDestroyed(ServletContextEvent evento) {
		Enumeration<Driver> drivers = DriverManager.getDrivers();
		while (drivers.hasMoreElements()) {
			Driver driver = drivers.nextElement();
			if (driver.getClass().getClassLoader() == getClass().getClassLoader()) {
				try {
					DriverManager.deregisterDriver(driver);
				} catch (java.sql.SQLException e) {
					System.err.println("No se pudo liberar el driver " + driver + ": " + e.getMessage());
				}
			}
		}
	}
}

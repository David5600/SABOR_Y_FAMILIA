package interfaces;

import java.util.List;
import java.util.Map;

import entidad.ConfigItem;

public interface ConfiguracionInterface {

	List<ConfigItem> listar();

	/** Los mismos datos como mapa clave -> valor (lo que usan las JSP). */
	Map<String, String> comoMapa();

	void guardar(String clave, String valor);
}

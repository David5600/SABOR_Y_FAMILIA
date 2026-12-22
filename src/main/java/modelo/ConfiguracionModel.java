package modelo;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import entidad.ConfigItem;
import interfaces.ConfiguracionInterface;

public class ConfiguracionModel extends ModeloBase implements ConfiguracionInterface {

	@Override
	public List<ConfigItem> listar() {
		return lista("sp_listar_configuracion()", rs -> {
			ConfigItem c = new ConfigItem();
			c.setClave(rs.getString("clave"));
			c.setValor(rs.getString("valor"));
			c.setDescripcion(rs.getString("descripcion"));
			return c;
		});
	}

	@Override
	public Map<String, String> comoMapa() {
		Map<String, String> mapa = new LinkedHashMap<>();
		for (ConfigItem c : listar()) {
			mapa.put(c.getClave(), c.getValor());
		}
		return mapa;
	}

	@Override
	public void guardar(String clave, String valor) {
		ejecutar("sp_guardar_configuracion(?,?)", cs -> {
			cs.setString(1, clave);
			cs.setString(2, valor);
		});
	}
}

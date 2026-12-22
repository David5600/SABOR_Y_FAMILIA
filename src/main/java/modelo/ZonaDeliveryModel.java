package modelo;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import entidad.ZonaDelivery;
import interfaces.ZonaDeliveryInterface;

public class ZonaDeliveryModel extends ModeloBase implements ZonaDeliveryInterface {

	private static ZonaDelivery mapear(ResultSet rs) throws SQLException {
		ZonaDelivery z = new ZonaDelivery();
		z.setId(rs.getInt("id_zona"));
		z.setNombre(rs.getString("nombre"));
		z.setCostoEnvio(rs.getBigDecimal("costo_envio"));
		z.setTiempoEstimadoMin(rs.getInt("tiempo_estimado_min"));
		z.setActiva(rs.getBoolean("activa"));
		return z;
	}

	@Override
	public List<ZonaDelivery> listar(boolean soloActivas) {
		return lista("sp_listar_zonas(?)", cs -> cs.setInt(1, soloActivas ? 1 : 0), ZonaDeliveryModel::mapear);
	}

	@Override
	public ZonaDelivery obtener(int idZona) {
		return uno("sp_obtener_zona(?)", cs -> cs.setInt(1, idZona), ZonaDeliveryModel::mapear);
	}

	@Override
	public void registrar(ZonaDelivery z) {
		ejecutar("sp_registrar_zona(?,?,?,?)", cs -> {
			cs.setString(1, z.getNombre());
			cs.setBigDecimal(2, z.getCostoEnvio());
			cs.setInt(3, z.getTiempoEstimadoMin());
			cs.setInt(4, z.isActiva() ? 1 : 0);
		});
	}

	@Override
	public void actualizar(ZonaDelivery z) {
		ejecutar("sp_actualizar_zona(?,?,?,?,?)", cs -> {
			cs.setInt(1, z.getId());
			cs.setString(2, z.getNombre());
			cs.setBigDecimal(3, z.getCostoEnvio());
			cs.setInt(4, z.getTiempoEstimadoMin());
			cs.setInt(5, z.isActiva() ? 1 : 0);
		});
	}

	@Override
	public int eliminar(int idZona) {
		return ejecutar("sp_eliminar_zona(?,?)", cs -> {
			cs.setInt(1, idZona);
			cs.registerOutParameter(2, Types.INTEGER);
		}, cs -> cs.getInt(2));
	}
}

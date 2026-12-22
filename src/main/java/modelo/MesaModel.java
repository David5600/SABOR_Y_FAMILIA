package modelo;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import entidad.Mesa;
import interfaces.MesaInterface;

public class MesaModel extends ModeloBase implements MesaInterface {

	private static Mesa mapear(ResultSet rs) throws SQLException {
		Mesa m = new Mesa();
		m.setId(rs.getInt("id_mesa"));
		m.setNumero(rs.getInt("numero"));
		m.setCapacidad(rs.getInt("capacidad"));
		m.setUbicacion(rs.getString("ubicacion"));
		m.setEstado(rs.getString("estado"));
		return m;
	}

	@Override
	public List<Mesa> listar(boolean soloDisponibles) {
		return lista("sp_listar_mesas(?)", cs -> cs.setInt(1, soloDisponibles ? 1 : 0), MesaModel::mapear);
	}

	@Override
	public Mesa obtener(int idMesa) {
		return uno("sp_obtener_mesa(?)", cs -> cs.setInt(1, idMesa), MesaModel::mapear);
	}

	@Override
	public void registrar(Mesa m) {
		ejecutar("sp_registrar_mesa(?,?,?,?)", cs -> {
			cs.setInt(1, m.getNumero());
			cs.setInt(2, m.getCapacidad());
			setTextoNulo(cs, 3, m.getUbicacion());
			cs.setString(4, m.getEstado());
		});
	}

	@Override
	public void actualizar(Mesa m) {
		ejecutar("sp_actualizar_mesa(?,?,?,?,?)", cs -> {
			cs.setInt(1, m.getId());
			cs.setInt(2, m.getNumero());
			cs.setInt(3, m.getCapacidad());
			setTextoNulo(cs, 4, m.getUbicacion());
			cs.setString(5, m.getEstado());
		});
	}

	@Override
	public void cambiarEstado(int idMesa, String estado) {
		ejecutar("sp_cambiar_estado_mesa(?,?)", cs -> {
			cs.setInt(1, idMesa);
			cs.setString(2, estado);
		});
	}

	@Override
	public int eliminar(int idMesa) {
		return ejecutar("sp_eliminar_mesa(?,?)", cs -> {
			cs.setInt(1, idMesa);
			cs.registerOutParameter(2, Types.INTEGER);
		}, cs -> cs.getInt(2));
	}
}

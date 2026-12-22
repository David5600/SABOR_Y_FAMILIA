package modelo;

import java.sql.Date;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import entidad.Trabajador;
import entidad.Usuario;
import interfaces.TrabajadorInterface;
import util.Constantes;
import util.Seguridad;

public class TrabajadorModel extends ModeloBase implements TrabajadorInterface {

	private static Trabajador mapear(ResultSet rs) throws SQLException {
		Trabajador t = new Trabajador();
		t.setIdTrabajador(rs.getInt("id_trabajador"));
		t.setDni(rs.getString("dni"));
		t.setTurno(rs.getString("turno"));
		t.setFechaIngreso(fecha(rs, "fecha_ingreso"));
		t.setObservaciones(rs.getString("observaciones"));
		t.setUsuario(UsuarioModel.mapear(rs, false));
		return t;
	}

	@Override
	public int registrar(Trabajador t, String claveEnClaro) {
		Usuario u = t.getUsuario();
		String hash = Seguridad.hashClave(claveEnClaro);
		return ejecutar("sp_registrar_trabajador(?,?,?,?,?,?,?,?,?,?)", cs -> {
			cs.setString(1, u.getNombres());
			cs.setString(2, u.getApellidos());
			cs.setString(3, u.getCorreo());
			cs.setString(4, hash);
			setTextoNulo(cs, 5, u.getTelefono());
			cs.setString(6, t.getDni());
			cs.setString(7, t.getTurno());
			cs.setDate(8, Date.valueOf(t.getFechaIngreso()));
			setTextoNulo(cs, 9, t.getObservaciones());
			cs.registerOutParameter(10, Types.INTEGER);
		}, cs -> cs.getInt(10));
	}

	@Override
	public Trabajador obtener(int idTrabajador) {
		return uno("sp_obtener_trabajador(?)", cs -> cs.setInt(1, idTrabajador), TrabajadorModel::mapear);
	}

	@Override
	public List<Trabajador> listar(String buscar) {
		return lista("sp_listar_trabajadores(?)", cs -> setTextoNulo(cs, 1, buscar), TrabajadorModel::mapear);
	}

	@Override
	public void actualizar(Trabajador t) {
		Usuario u = t.getUsuario();
		ejecutar("sp_actualizar_trabajador(?,?,?,?,?,?,?,?,?,?)", cs -> {
			cs.setInt(1, t.getIdTrabajador());
			cs.setString(2, u.getNombres());
			cs.setString(3, u.getApellidos());
			cs.setString(4, u.getCorreo());
			setTextoNulo(cs, 5, u.getTelefono());
			cs.setString(6, t.getDni());
			cs.setString(7, t.getTurno());
			cs.setDate(8, Date.valueOf(t.getFechaIngreso()));
			setTextoNulo(cs, 9, t.getObservaciones());
			cs.setInt(10, u.isEstado() ? 1 : 0);
		});
	}

	@Override
	public void eliminar(int idTrabajador) {
		ejecutar("sp_eliminar_trabajador(?)", cs -> cs.setInt(1, idTrabajador));
	}

	/** Constante usada al crear cuentas de trabajador desde el panel. */
	public static final String ROL = Constantes.ROL_TRABAJADOR;
}

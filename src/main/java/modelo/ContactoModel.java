package modelo;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import entidad.MensajeContacto;
import interfaces.ContactoInterface;

public class ContactoModel extends ModeloBase implements ContactoInterface {

	private static MensajeContacto mapear(ResultSet rs) throws SQLException {
		MensajeContacto m = new MensajeContacto();
		m.setId(rs.getInt("id_mensaje"));
		m.setNombre(rs.getString("nombre"));
		m.setCorreo(rs.getString("correo"));
		m.setTelefono(rs.getString("telefono"));
		m.setAsunto(rs.getString("asunto"));
		m.setMensaje(rs.getString("mensaje"));
		m.setLeido(rs.getBoolean("leido"));
		m.setFecha(fechaHora(rs, "fecha"));
		return m;
	}

	@Override
	public void registrar(MensajeContacto m) {
		ejecutar("sp_registrar_mensaje(?,?,?,?,?)", cs -> {
			cs.setString(1, m.getNombre());
			cs.setString(2, m.getCorreo());
			setTextoNulo(cs, 3, m.getTelefono());
			cs.setString(4, m.getAsunto());
			cs.setString(5, m.getMensaje());
		});
	}

	@Override
	public List<MensajeContacto> listar() {
		return lista("sp_listar_mensajes()", ContactoModel::mapear);
	}

	@Override
	public void marcarLeido(int idMensaje, boolean leido) {
		ejecutar("sp_marcar_mensaje_leido(?,?)", cs -> {
			cs.setInt(1, idMensaje);
			cs.setInt(2, leido ? 1 : 0);
		});
	}

	@Override
	public void eliminar(int idMensaje) {
		ejecutar("sp_eliminar_mensaje(?)", cs -> cs.setInt(1, idMensaje));
	}
}

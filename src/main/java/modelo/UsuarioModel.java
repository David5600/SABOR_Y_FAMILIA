package modelo;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.List;

import entidad.Usuario;
import interfaces.UsuarioInterface;
import util.Constantes;
import util.NegocioException;
import util.Seguridad;

public class UsuarioModel extends ModeloBase implements UsuarioInterface {

	static Usuario mapear(ResultSet rs, boolean conClave) throws SQLException {
		Usuario u = new Usuario();
		u.setId(rs.getInt("id_usuario"));
		u.setIdRol(rs.getInt("id_rol"));
		u.setRol(rs.getString("rol"));
		u.setNombres(rs.getString("nombres"));
		u.setApellidos(rs.getString("apellidos"));
		u.setCorreo(rs.getString("correo"));
		if (conClave) {
			u.setClave(rs.getString("clave"));
		}
		u.setTelefono(rs.getString("telefono"));
		u.setEstado(rs.getBoolean("estado"));
		u.setFechaRegistro(fechaHora(rs, "fecha_registro"));
		u.setUltimoAcceso(fechaHora(rs, "ultimo_acceso"));
		return u;
	}

	@Override
	public Usuario autenticar(String correo, String clave) {
		Usuario u = uno("sp_login_obtener(?)", cs -> cs.setString(1, correo), rs -> mapear(rs, true));
		// Siempre se calcula el hash (aunque el correo no exista) para que la demora no delate cuentas
		boolean correcta = Seguridad.verificarClave(clave, u == null ? null : u.getClave());
		if (u == null || !correcta) {
			return null;
		}
		if (!u.isEstado()) {
			throw new NegocioException("Tu cuenta está desactivada. Comunícate con el restaurante.");
		}
		u.setClave(null);
		return u;
	}

	@Override
	public void registrarAcceso(int idUsuario) {
		ejecutar("sp_registrar_acceso(?)", cs -> cs.setInt(1, idUsuario));
	}

	@Override
	public int registrar(Usuario u, String claveEnClaro, String rol) {
		String hash = Seguridad.hashClave(claveEnClaro);
		return ejecutar("sp_registrar_usuario(?,?,?,?,?,?,?)", cs -> {
			cs.setString(1, rol);
			cs.setString(2, u.getNombres());
			cs.setString(3, u.getApellidos());
			cs.setString(4, u.getCorreo());
			cs.setString(5, hash);
			setTextoNulo(cs, 6, u.getTelefono());
			cs.registerOutParameter(7, Types.INTEGER);
		}, cs -> cs.getInt(7));
	}

	@Override
	public Usuario obtener(int idUsuario) {
		return uno("sp_obtener_usuario(?)", cs -> cs.setInt(1, idUsuario), rs -> mapear(rs, false));
	}

	@Override
	public void actualizarDatos(Usuario u) {
		ejecutar("sp_actualizar_usuario(?,?,?,?,?)", cs -> {
			cs.setInt(1, u.getId());
			cs.setString(2, u.getNombres());
			cs.setString(3, u.getApellidos());
			cs.setString(4, u.getCorreo());
			setTextoNulo(cs, 5, u.getTelefono());
		});
	}

	@Override
	public void cambiarClave(int idUsuario, String nuevaClaveEnClaro) {
		String hash = Seguridad.hashClave(nuevaClaveEnClaro);
		ejecutar("sp_cambiar_clave(?,?)", cs -> {
			cs.setInt(1, idUsuario);
			cs.setString(2, hash);
		});
	}

	@Override
	public boolean claveActualCorrecta(int idUsuario, String claveEnClaro) {
		String hash = uno("sp_obtener_clave(?)", cs -> cs.setInt(1, idUsuario), rs -> rs.getString("clave"));
		return Seguridad.verificarClave(claveEnClaro, hash);
	}

	@Override
	public List<Usuario> listar(String buscar) {
		return lista("sp_listar_usuarios(?)", cs -> setTextoNulo(cs, 1, buscar), rs -> mapear(rs, false));
	}

	@Override
	public void cambiarEstado(int idUsuario, boolean activo) {
		ejecutar("sp_cambiar_estado_usuario(?,?)", cs -> {
			cs.setInt(1, idUsuario);
			cs.setInt(2, activo ? 1 : 0);
		});
	}

	@Override
	public int eliminar(int idUsuario) {
		return ejecutar("sp_eliminar_usuario(?,?)", cs -> {
			cs.setInt(1, idUsuario);
			cs.registerOutParameter(2, Types.INTEGER);
		}, cs -> cs.getInt(2));
	}

	@Override
	public String crearTokenRecuperacion(String correo) {
		String token = Seguridad.generarToken();
		Integer id = ejecutar("sp_crear_token_recuperacion(?,?,?,?)", cs -> {
			cs.setString(1, correo);
			cs.setString(2, Seguridad.sha256Hex(token));
			cs.setInt(3, Constantes.MINUTOS_TOKEN_RECUPERACION);
			cs.registerOutParameter(4, Types.INTEGER);
		}, cs -> {
			int v = cs.getInt(4);
			return cs.wasNull() ? null : v;
		});
		return id == null ? null : token;
	}

	@Override
	public Integer validarToken(String token) {
		if (token == null || token.isBlank()) {
			return null;
		}
		return uno("sp_validar_token_recuperacion(?)", cs -> cs.setString(1, Seguridad.sha256Hex(token)),
				rs -> rs.getInt("id_usuario"));
	}
}

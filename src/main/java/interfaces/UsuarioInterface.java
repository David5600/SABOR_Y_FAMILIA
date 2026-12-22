package interfaces;

import java.util.List;

import entidad.Usuario;

public interface UsuarioInterface {

	/** Devuelve la cuenta si correo y clave son correctos; null si no. Lanza NegocioException si la cuenta esta desactivada. */
	Usuario autenticar(String correo, String clave);

	void registrarAcceso(int idUsuario);

	/** Crea una cuenta con el rol indicado (ADMINISTRADOR no se crea desde la web). Devuelve el id nuevo. */
	int registrar(Usuario usuario, String claveEnClaro, String rol);

	Usuario obtener(int idUsuario);

	void actualizarDatos(Usuario usuario);

	void cambiarClave(int idUsuario, String nuevaClaveEnClaro);

	boolean claveActualCorrecta(int idUsuario, String claveEnClaro);

	List<Usuario> listar(String buscar);

	void cambiarEstado(int idUsuario, boolean activo);

	/** 1 eliminado, 0 no existe, -1 tiene pedidos. */
	int eliminar(int idUsuario);

	/** Crea el enlace de recuperacion. Devuelve el token en claro o null si el correo no existe. */
	String crearTokenRecuperacion(String correo);

	/** Id del dueno del token si sirve (vigente y sin usar); si no, null. */
	Integer validarToken(String token);
}

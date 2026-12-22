package entidad;

import java.io.Serializable;
import java.time.LocalDateTime;

/** Cuenta del sistema. El rol (ADMINISTRADOR, TRABAJADOR o USUARIO) decide a que paneles puede entrar. */
public class Usuario implements Serializable {
	private static final long serialVersionUID = 1L;

	private int id;
	private int idRol;
	private String rol;
	private String nombres;
	private String apellidos;
	private String correo;
	private String clave;
	private String telefono;
	private boolean estado;
	private LocalDateTime fechaRegistro;
	private LocalDateTime ultimoAcceso;

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public int getIdRol() {
		return idRol;
	}

	public void setIdRol(int idRol) {
		this.idRol = idRol;
	}

	public String getRol() {
		return rol;
	}

	public void setRol(String rol) {
		this.rol = rol;
	}

	public String getNombres() {
		return nombres;
	}

	public void setNombres(String nombres) {
		this.nombres = nombres;
	}

	public String getApellidos() {
		return apellidos;
	}

	public void setApellidos(String apellidos) {
		this.apellidos = apellidos;
	}

	public String getCorreo() {
		return correo;
	}

	public void setCorreo(String correo) {
		this.correo = correo;
	}

	public String getClave() {
		return clave;
	}

	public void setClave(String clave) {
		this.clave = clave;
	}

	public String getTelefono() {
		return telefono;
	}

	public void setTelefono(String telefono) {
		this.telefono = telefono;
	}

	public boolean isEstado() {
		return estado;
	}

	public void setEstado(boolean estado) {
		this.estado = estado;
	}

	public LocalDateTime getFechaRegistro() {
		return fechaRegistro;
	}

	public void setFechaRegistro(LocalDateTime fechaRegistro) {
		this.fechaRegistro = fechaRegistro;
	}

	public LocalDateTime getUltimoAcceso() {
		return ultimoAcceso;
	}

	public void setUltimoAcceso(LocalDateTime ultimoAcceso) {
		this.ultimoAcceso = ultimoAcceso;
	}

	public String getNombreCompleto() {
		return (nombres == null ? "" : nombres) + " " + (apellidos == null ? "" : apellidos);
	}

	public boolean isAdministrador() {
		return util.Constantes.ROL_ADMINISTRADOR.equals(rol);
	}

	public boolean isTrabajador() {
		return util.Constantes.ROL_TRABAJADOR.equals(rol);
	}

	public boolean isCliente() {
		return util.Constantes.ROL_USUARIO.equals(rol);
	}

}

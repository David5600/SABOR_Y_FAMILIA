package interfaces;

import java.util.List;

import entidad.MensajeContacto;

public interface ContactoInterface {

	void registrar(MensajeContacto mensaje);

	List<MensajeContacto> listar();

	void marcarLeido(int idMensaje, boolean leido);

	void eliminar(int idMensaje);
}

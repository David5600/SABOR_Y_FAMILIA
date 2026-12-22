package interfaces;

import java.util.List;

import entidad.Trabajador;

public interface TrabajadorInterface {

	int registrar(Trabajador trabajador, String claveEnClaro);

	Trabajador obtener(int idTrabajador);

	List<Trabajador> listar(String buscar);

	void actualizar(Trabajador trabajador);

	void eliminar(int idTrabajador);
}

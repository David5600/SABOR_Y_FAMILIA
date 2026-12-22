package interfaces;

import java.util.List;

import entidad.Mesa;

public interface MesaInterface {

	List<Mesa> listar(boolean soloDisponibles);

	Mesa obtener(int idMesa);

	void registrar(Mesa mesa);

	void actualizar(Mesa mesa);

	void cambiarEstado(int idMesa, String estado);

	/** 1 eliminada, 0 no existe, -1 tiene pedidos. */
	int eliminar(int idMesa);
}

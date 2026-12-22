package interfaces;

import java.util.List;

import entidad.ZonaDelivery;

public interface ZonaDeliveryInterface {

	List<ZonaDelivery> listar(boolean soloActivas);

	ZonaDelivery obtener(int idZona);

	void registrar(ZonaDelivery zona);

	void actualizar(ZonaDelivery zona);

	/** 1 eliminada, 0 no existe, -1 ya tiene envios. */
	int eliminar(int idZona);
}

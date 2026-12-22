package interfaces;

import java.util.List;

import entidad.EnvioDelivery;

public interface DeliveryInterface {

	List<EnvioDelivery> listar(Integer idZona, boolean soloActivos);
}

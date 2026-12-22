package interfaces;

import java.time.LocalDate;
import java.util.List;

import entidad.Pago;

public interface PagoInterface {

	List<Pago> listar(String metodo, String estado, LocalDate desde, LocalDate hasta);

	void actualizarEstado(int idPago, String estado);
}

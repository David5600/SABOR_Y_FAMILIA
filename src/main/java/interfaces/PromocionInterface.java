package interfaces;

import java.math.BigDecimal;
import java.util.List;

import entidad.Promocion;

public interface PromocionInterface {

	List<Promocion> listar(boolean soloVigentes);

	Promocion obtener(int idPromocion);

	void registrar(Promocion promocion);

	/** Si promocion.getImagen() es null se conserva la imagen actual. */
	void actualizar(Promocion promocion);

	void eliminar(int idPromocion);

	/** Cupon vigente que cumple el minimo de compra, con el descuento ya calculado; null si no sirve. */
	Promocion validarCupon(String codigo, BigDecimal subtotal);
}

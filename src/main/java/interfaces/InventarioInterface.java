package interfaces;

import java.util.List;

import entidad.Inventario;
import entidad.MovimientoInventario;

public interface InventarioInterface {

	List<Inventario> listar(boolean soloBajoMinimo, String buscar);

	Inventario obtener(int idProducto);

	/** tipo: ENTRADA, SALIDA o AJUSTE. */
	void registrarMovimiento(int idProducto, String tipo, int cantidad, String motivo, int idUsuario);

	void actualizarMinimo(int idProducto, int stockMinimo, String unidad);

	List<MovimientoInventario> movimientos(Integer idProducto, int limite);
}

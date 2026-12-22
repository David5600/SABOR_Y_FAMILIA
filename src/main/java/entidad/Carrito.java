package entidad;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import util.Constantes;

/** Carrito de compras guardado en la sesion. Una linea por plato. */
public class Carrito implements Serializable {
	private static final long serialVersionUID = 1L;

	private final Map<Integer, CarritoItem> items = new LinkedHashMap<>();

	/** Suma cantidad al plato (sin pasar del maximo por plato). */
	public void agregar(Producto producto, int cantidad) {
		CarritoItem item = items.get(producto.getId());
		if (item == null) {
			item = new CarritoItem();
			item.setIdProducto(producto.getId());
			item.setNombre(producto.getNombre());
			item.setCategoria(producto.getCategoria());
			item.setImagen(producto.getImagen());
			item.setPrecio(producto.getPrecio());
			item.setCantidad(0);
			items.put(producto.getId(), item);
		}
		item.setPrecio(producto.getPrecio());
		item.setCantidad(Math.min(Constantes.MAX_CANTIDAD_POR_PLATO, item.getCantidad() + cantidad));
	}

	/** Fija la cantidad; 0 o menos quita el plato. */
	public void actualizar(int idProducto, int cantidad) {
		CarritoItem item = items.get(idProducto);
		if (item == null) {
			return;
		}
		if (cantidad <= 0) {
			items.remove(idProducto);
		} else {
			item.setCantidad(Math.min(Constantes.MAX_CANTIDAD_POR_PLATO, cantidad));
		}
	}

	public void eliminar(int idProducto) {
		items.remove(idProducto);
	}

	public void vaciar() {
		items.clear();
	}

	public List<CarritoItem> getItems() {
		return new ArrayList<>(items.values());
	}

	public boolean isVacio() {
		return items.isEmpty();
	}

	public int getCantidadTotal() {
		int total = 0;
		for (CarritoItem i : items.values()) {
			total += i.getCantidad();
		}
		return total;
	}

	public BigDecimal getSubtotal() {
		BigDecimal total = BigDecimal.ZERO;
		for (CarritoItem i : items.values()) {
			total = total.add(i.getSubtotal());
		}
		return total;
	}
}

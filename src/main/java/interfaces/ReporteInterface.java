package interfaces;

import java.time.LocalDate;
import java.util.List;

import entidad.FilaReporte;
import entidad.Inventario;
import entidad.ResumenDashboard;
import entidad.ResumenReporte;

public interface ReporteInterface {

	ResumenDashboard dashboard();

	List<Inventario> pocoStock(int limite);

	ResumenReporte resumen(LocalDate desde, LocalDate hasta);

	List<FilaReporte> ventasDiarias(LocalDate desde, LocalDate hasta);

	List<FilaReporte> topProductos(LocalDate desde, LocalDate hasta, int limite);

	List<FilaReporte> porModalidad(LocalDate desde, LocalDate hasta);

	List<FilaReporte> porMetodoPago(LocalDate desde, LocalDate hasta);

	List<FilaReporte> porCategoria(LocalDate desde, LocalDate hasta);
}

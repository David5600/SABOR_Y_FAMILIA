package modelo;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

import entidad.Promocion;
import interfaces.PromocionInterface;

public class PromocionModel extends ModeloBase implements PromocionInterface {

	private static Promocion mapear(ResultSet rs) throws SQLException {
		Promocion p = new Promocion();
		p.setId(rs.getInt("id_promocion"));
		p.setTitulo(rs.getString("titulo"));
		p.setDescripcion(rs.getString("descripcion"));
		p.setTipo(rs.getString("tipo"));
		p.setValor(rs.getBigDecimal("valor"));
		p.setCodigo(rs.getString("codigo"));
		p.setMinimoCompra(rs.getBigDecimal("minimo_compra"));
		p.setFechaInicio(fecha(rs, "fecha_inicio"));
		p.setFechaFin(fecha(rs, "fecha_fin"));
		p.setImagen(rs.getString("imagen"));
		p.setActiva(rs.getBoolean("activa"));
		return p;
	}

	@Override
	public List<Promocion> listar(boolean soloVigentes) {
		return lista("sp_listar_promociones(?)", cs -> cs.setInt(1, soloVigentes ? 1 : 0), PromocionModel::mapear);
	}

	@Override
	public Promocion obtener(int idPromocion) {
		return uno("sp_obtener_promocion(?)", cs -> cs.setInt(1, idPromocion), PromocionModel::mapear);
	}

	private static void parametros(java.sql.CallableStatement cs, int desde, Promocion p) throws SQLException {
		cs.setString(desde, p.getTitulo());
		setTextoNulo(cs, desde + 1, p.getDescripcion());
		cs.setString(desde + 2, p.getTipo());
		cs.setBigDecimal(desde + 3, p.getValor());
		cs.setString(desde + 4, p.getCodigo());
		cs.setBigDecimal(desde + 5, p.getMinimoCompra());
		cs.setDate(desde + 6, java.sql.Date.valueOf(p.getFechaInicio()));
		cs.setDate(desde + 7, java.sql.Date.valueOf(p.getFechaFin()));
		setTextoNulo(cs, desde + 8, p.getImagen());
		cs.setInt(desde + 9, p.isActiva() ? 1 : 0);
	}

	@Override
	public void registrar(Promocion p) {
		ejecutar("sp_registrar_promocion(?,?,?,?,?,?,?,?,?,?)", cs -> parametros(cs, 1, p));
	}

	@Override
	public void actualizar(Promocion p) {
		ejecutar("sp_actualizar_promocion(?,?,?,?,?,?,?,?,?,?,?)", cs -> {
			cs.setInt(1, p.getId());
			parametros(cs, 2, p);
		});
	}

	@Override
	public void eliminar(int idPromocion) {
		ejecutar("sp_eliminar_promocion(?)", cs -> cs.setInt(1, idPromocion));
	}

	@Override
	public Promocion validarCupon(String codigo, BigDecimal subtotal) {
		return uno("sp_validar_cupon(?,?)", cs -> {
			cs.setString(1, codigo);
			cs.setBigDecimal(2, subtotal);
		}, rs -> {
			Promocion p = mapear(rs);
			p.setDescuentoCalculado(rs.getBigDecimal("descuento_calculado"));
			return p;
		});
	}
}

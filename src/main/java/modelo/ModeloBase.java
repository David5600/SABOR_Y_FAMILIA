package modelo;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

import util.Conexion;
import util.DAOException;
import util.NegocioException;

/**
 * Base de todos los modelos: abre la conexion, llama al procedimiento almacenado, lee el resultado y
 * traduce los errores. Los errores de negocio de MySQL (SQLSTATE 45000) se convierten en
 * NegocioException con el mensaje del procedimiento; cualquier otro fallo es un DAOException.
 */
abstract class ModeloBase {

	@FunctionalInterface
	protected interface Preparador {
		void preparar(CallableStatement cs) throws SQLException;
	}

	@FunctionalInterface
	protected interface Mapeador<T> {
		T mapear(ResultSet rs) throws SQLException;
	}

	@FunctionalInterface
	protected interface Lector<R> {
		R leer(CallableStatement cs) throws SQLException;
	}

	private static final Preparador SIN_PARAMETROS = cs -> {
	};

	// ---------------------------------------------------------------- consultas

	protected <T> List<T> lista(String llamada, Preparador p, Mapeador<T> m) {
		try (Connection cn = Conexion.getConnection()) {
			return lista(cn, llamada, p, m);
		} catch (SQLException e) {
			throw traducir(llamada, e);
		}
	}

	protected <T> List<T> lista(String llamada, Mapeador<T> m) {
		return lista(llamada, SIN_PARAMETROS, m);
	}

	protected <T> List<T> lista(Connection cn, String llamada, Preparador p, Mapeador<T> m) {
		List<T> resultado = new ArrayList<>();
		try (CallableStatement cs = cn.prepareCall("{call " + llamada + "}")) {
			p.preparar(cs);
			try (ResultSet rs = cs.executeQuery()) {
				while (rs.next()) {
					resultado.add(m.mapear(rs));
				}
			}
		} catch (SQLException e) {
			throw traducir(llamada, e);
		}
		return resultado;
	}

	protected <T> T uno(String llamada, Preparador p, Mapeador<T> m) {
		List<T> filas = lista(llamada, p, m);
		return filas.isEmpty() ? null : filas.get(0);
	}

	protected <T> T uno(Connection cn, String llamada, Preparador p, Mapeador<T> m) {
		List<T> filas = lista(cn, llamada, p, m);
		return filas.isEmpty() ? null : filas.get(0);
	}

	// --------------------------------------------------------------- ejecuciones

	protected void ejecutar(String llamada, Preparador p) {
		ejecutar(llamada, p, cs -> null);
	}

	/** Ejecuta el procedimiento y devuelve lo que lea de sus parametros OUT. */
	protected <R> R ejecutar(String llamada, Preparador p, Lector<R> lector) {
		try (Connection cn = Conexion.getConnection()) {
			return ejecutar(cn, llamada, p, lector);
		} catch (SQLException e) {
			throw traducir(llamada, e);
		}
	}

	protected void ejecutar(Connection cn, String llamada, Preparador p) {
		ejecutar(cn, llamada, p, cs -> null);
	}

	protected <R> R ejecutar(Connection cn, String llamada, Preparador p, Lector<R> lector) {
		try (CallableStatement cs = cn.prepareCall("{call " + llamada + "}")) {
			p.preparar(cs);
			cs.execute();
			return lector.leer(cs);
		} catch (SQLException e) {
			throw traducir(llamada, e);
		}
	}

	// ------------------------------------------------------------------ errores

	protected static RuntimeException traducir(String llamada, SQLException e) {
		if ("45000".equals(e.getSQLState())) {
			return new NegocioException(e.getMessage());
		}
		String nombre = llamada.contains("(") ? llamada.substring(0, llamada.indexOf('(')) : llamada;
		return new DAOException("Error de base de datos en " + nombre + ": " + e.getMessage(), e);
	}

	// ---------------------------------------------------------- lectura de datos

	protected static LocalDateTime fechaHora(ResultSet rs, String columna) throws SQLException {
		Timestamp t = rs.getTimestamp(columna);
		return t == null ? null : t.toLocalDateTime();
	}

	protected static LocalDate fecha(ResultSet rs, String columna) throws SQLException {
		java.sql.Date d = rs.getDate(columna);
		return d == null ? null : d.toLocalDate();
	}

	protected static Integer enteroNulo(ResultSet rs, String columna) throws SQLException {
		int v = rs.getInt(columna);
		return rs.wasNull() ? null : v;
	}

	protected static void setEnteroNulo(CallableStatement cs, int pos, Integer valor) throws SQLException {
		if (valor == null) {
			cs.setNull(pos, java.sql.Types.INTEGER);
		} else {
			cs.setInt(pos, valor);
		}
	}

	protected static void setFechaNula(CallableStatement cs, int pos, LocalDate valor) throws SQLException {
		if (valor == null) {
			cs.setNull(pos, java.sql.Types.DATE);
		} else {
			cs.setDate(pos, java.sql.Date.valueOf(valor));
		}
	}

	protected static void setTextoNulo(CallableStatement cs, int pos, String valor) throws SQLException {
		if (valor == null || valor.isEmpty()) {
			cs.setNull(pos, java.sql.Types.VARCHAR);
		} else {
			cs.setString(pos, valor);
		}
	}
}

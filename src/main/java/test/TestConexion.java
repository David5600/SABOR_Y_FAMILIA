package test;

import util.Conexion;

/** Ejecutar como "Java Application" para comprobar la conexion con MySQL antes de levantar Tomcat. */
public class TestConexion {

	public static void main(String[] args) {
		if (Conexion.probar()) {
			System.out.println("OK: conexion exitosa con MySQL.");
		} else {
			System.out.println("ERROR: no se pudo conectar. Revisa util/Conexion.java (usuario, clave y base de datos).");
		}
	}
}

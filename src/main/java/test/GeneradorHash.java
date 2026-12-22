package test;

import util.Seguridad;

/**
 * Genera el hash de una contrasena para pegarlo en la tabla usuarios (por ejemplo para crear otro
 * administrador a mano). Uso: Run As > Java Application, o pasar la contrasena como argumento.
 */
public class GeneradorHash {

	public static void main(String[] args) {
		String clave = args.length > 0 ? args[0] : "Admin123*";
		System.out.println("Contrasena: " + clave);
		System.out.println("Hash      : " + Seguridad.hashClave(clave));
	}
}

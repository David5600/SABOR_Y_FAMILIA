package util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Base64;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/** Hash de contrasenas (PBKDF2-SHA256 con sal) y generacion de tokens. */
public final class Seguridad {

	private static final String ALGORITMO = "PBKDF2WithHmacSHA256";
	private static final int ITERACIONES = 120_000;
	private static final int BYTES_SAL = 16;
	private static final int BITS_HASH = 256;
	private static final SecureRandom ALEATORIO = new SecureRandom();

	/** Hash falso para gastar el mismo tiempo cuando el correo no existe (evita adivinar cuentas por la demora). */
	private static final String HASH_FALSO = hashClave("clave-que-nadie-conoce");

	private Seguridad() {
	}

	/** Formato guardado en la base: pbkdf2$iteraciones$sal(base64)$hash(base64). */
	public static String hashClave(String clave) {
		byte[] sal = new byte[BYTES_SAL];
		ALEATORIO.nextBytes(sal);
		byte[] hash = derivar(clave.toCharArray(), sal, ITERACIONES);
		return "pbkdf2$" + ITERACIONES + "$" + Base64.getEncoder().encodeToString(sal) + "$"
				+ Base64.getEncoder().encodeToString(hash);
	}

	public static boolean verificarClave(String claveIngresada, String almacenada) {
		if (claveIngresada == null) {
			return false;
		}
		String objetivo = (almacenada == null) ? HASH_FALSO : almacenada;
		String[] partes = objetivo.split("\\$");
		if (partes.length != 4 || !"pbkdf2".equals(partes[0])) {
			derivar(claveIngresada.toCharArray(), new byte[BYTES_SAL], ITERACIONES);
			return false;
		}
		try {
			int iteraciones = Integer.parseInt(partes[1]);
			byte[] sal = Base64.getDecoder().decode(partes[2]);
			byte[] esperado = Base64.getDecoder().decode(partes[3]);
			byte[] calculado = derivar(claveIngresada.toCharArray(), sal, iteraciones);
			boolean coincide = MessageDigest.isEqual(esperado, calculado);
			return coincide && almacenada != null;
		} catch (IllegalArgumentException e) {
			return false;
		}
	}

	/** Token aleatorio de 256 bits, seguro para usar en URL. */
	public static String generarToken() {
		byte[] bytes = new byte[32];
		ALEATORIO.nextBytes(bytes);
		return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
	}

	public static String sha256Hex(String texto) {
		try {
			byte[] digest = MessageDigest.getInstance("SHA-256").digest(texto.getBytes(StandardCharsets.UTF_8));
			StringBuilder sb = new StringBuilder();
			for (byte b : digest) {
				sb.append(String.format("%02x", b));
			}
			return sb.toString();
		} catch (NoSuchAlgorithmException e) {
			throw new IllegalStateException("SHA-256 no disponible", e);
		}
	}

	/** Comparacion en tiempo constante (para tokens CSRF). */
	public static boolean iguales(String a, String b) {
		if (a == null || b == null) {
			return false;
		}
		return MessageDigest.isEqual(a.getBytes(StandardCharsets.UTF_8), b.getBytes(StandardCharsets.UTF_8));
	}

	private static byte[] derivar(char[] clave, byte[] sal, int iteraciones) {
		try {
			PBEKeySpec spec = new PBEKeySpec(clave, sal, iteraciones, BITS_HASH);
			return SecretKeyFactory.getInstance(ALGORITMO).generateSecret(spec).getEncoded();
		} catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
			throw new IllegalStateException("No se pudo calcular el hash de la contrasena", e);
		}
	}
}

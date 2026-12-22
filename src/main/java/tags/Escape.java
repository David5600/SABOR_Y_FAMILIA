package tags;

/** Escapado HTML para las etiquetas propias (las JSP usan c:out para el resto). */
final class Escape {

	private Escape() {
	}

	static String html(String texto) {
		if (texto == null) {
			return "";
		}
		StringBuilder sb = new StringBuilder(texto.length() + 16);
		for (int i = 0; i < texto.length(); i++) {
			char c = texto.charAt(i);
			switch (c) {
			case '&':
				sb.append("&amp;");
				break;
			case '<':
				sb.append("&lt;");
				break;
			case '>':
				sb.append("&gt;");
				break;
			case '"':
				sb.append("&quot;");
				break;
			case '\'':
				sb.append("&#39;");
				break;
			default:
				sb.append(c);
			}
		}
		return sb.toString();
	}
}

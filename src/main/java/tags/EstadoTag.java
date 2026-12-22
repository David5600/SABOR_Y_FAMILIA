package tags;

import java.io.IOException;

import javax.servlet.jsp.JspException;
import javax.servlet.jsp.tagext.SimpleTagSupport;

/** &lt;sf:estado valor="${p.estado}" tipo="pedido"/&gt; dibuja la etiqueta de color del estado. */
public class EstadoTag extends SimpleTagSupport {

	private String valor;
	private String tipo = "pedido";

	public void setValor(String valor) {
		this.valor = valor;
	}

	public void setTipo(String tipo) {
		this.tipo = tipo;
	}

	@Override
	public void doTag() throws JspException, IOException {
		String etiqueta;
		String clase;
		switch (tipo) {
		case "pago":
			etiqueta = FuncionesEL.etiquetaEstadoPago(valor);
			clase = FuncionesEL.claseEstadoPago(valor);
			break;
		case "mesa":
			etiqueta = FuncionesEL.etiquetaEstadoMesa(valor);
			clase = FuncionesEL.claseEstadoMesa(valor);
			break;
		default:
			etiqueta = FuncionesEL.etiquetaEstado(valor);
			clase = FuncionesEL.claseEstado(valor);
		}
		getJspContext().getOut().write("<span class=\"badge-estado " + Escape.html(clase) + "\">" + Escape.html(etiqueta)
				+ "</span>");
	}
}

package banco.excepciones;

/**
 * Excepción lanzada cuando las credenciales de autenticación son inválidas o la cuenta de usuario está inactiva.
 */
public class AutenticacionException extends BancoException {
    private static final long serialVersionUID = 1L;

    public AutenticacionException(String mensaje) {
        super(mensaje);
    }

    public AutenticacionException(String mensaje, Throwable causa) {
        super(mensaje, causa);
    }
}

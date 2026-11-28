package banco.excepciones;

/**
 * Excepción lanzada cuando un usuario intenta acceder a un recurso o acción para la cual su rol no tiene privilegios.
 */
public class AccesoDenegadoException extends BancoException {
    private static final long serialVersionUID = 1L;

    public AccesoDenegadoException(String mensaje) {
        super(mensaje);
    }

    public AccesoDenegadoException(String mensaje, Throwable causa) {
        super(mensaje, causa);
    }
}

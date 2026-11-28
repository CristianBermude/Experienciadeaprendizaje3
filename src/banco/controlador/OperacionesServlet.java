package banco.controlador;

import banco.excepciones.AccesoDenegadoException;
import banco.excepciones.BancoException;
import banco.excepciones.CuentaBloqueadaException;
import banco.excepciones.FondosInsuficientesException;
import banco.excepciones.TransaccionInvalidaException;
import banco.modelo.Cuenta;
import banco.modelo.Transaccion;
import banco.modelo.Usuario;
import banco.servicio.BancoServicio;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * Servlet para orquestación de transacciones financieras en plataforma Web:
 * Depósitos, Retiros y Transferencias atómicas ACID.
 */
@WebServlet(name = "OperacionesServlet", urlPatterns = {"/app/operaciones"})
public class OperacionesServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger logger = LogManager.getLogger(OperacionesServlet.class);
    private BancoServicio bancoServicio;

    @Override
    public void init() throws ServletException {
        super.init();
        this.bancoServicio = new BancoServicio();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");

        try {
            cargarCuentasEnRequest(req, usuario);
            List<Transaccion> historial = usuario.getRol() == Usuario.Rol.CLIENTE && usuario.getIdCliente() != null
                    ? obtenerHistorialCliente(usuario.getIdCliente())
                    : bancoServicio.listarTransacciones();

            req.setAttribute("historial", historial);
            req.getRequestDispatcher("/WEB-INF/views/operaciones.jsp").forward(req, resp);

        } catch (BancoException e) {
            logger.error("Error al cargar pantalla de operaciones: {}", e.getMessage(), e);
            req.setAttribute("error", "Error al cargar cuentas: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/operaciones.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession(false);
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");

        String tipoOperacion = req.getParameter("tipoOperacion");
        String montoStr = req.getParameter("monto");
        String descripcion = req.getParameter("descripcion");

        double monto = 0.0;
        try {
            monto = Double.parseDouble(montoStr.replace(",", "."));
        } catch (Exception e) {
            req.setAttribute("error", "Monto monetario inválido.");
            recargarYForward(req, resp, usuario);
            return;
        }

        try {
            if ("DEPOSITO".equalsIgnoreCase(tipoOperacion)) {
                // Solo Admin y Cajero pueden realizar depósitos en ventanilla
                if (usuario.getRol() == Usuario.Rol.CLIENTE) {
                    throw new AccesoDenegadoException("Los clientes deben realizar depósitos en ventanilla o cajero.");
                }
                int idCuenta = Integer.parseInt(req.getParameter("idCuenta"));
                Transaccion tx = bancoServicio.realizarDeposito(idCuenta, monto, descripcion);
                req.setAttribute("exito", "Depósito procesado exitosamente. Código: " + tx.getCodigoTransaccion() + " (Monto: $" + String.format("%.2f", tx.getMonto()) + ")");

            } else if ("RETIRO".equalsIgnoreCase(tipoOperacion)) {
                // Solo Admin y Cajero pueden realizar retiros en ventanilla
                if (usuario.getRol() == Usuario.Rol.CLIENTE) {
                    throw new AccesoDenegadoException("Los retiros en efectivo deben realizarse en ventanilla.");
                }
                int idCuenta = Integer.parseInt(req.getParameter("idCuenta"));
                Transaccion tx = bancoServicio.realizarRetiro(idCuenta, monto, descripcion);
                req.setAttribute("exito", "Retiro procesado exitosamente. Código: " + tx.getCodigoTransaccion() + " (Monto: $" + String.format("%.2f", tx.getMonto()) + ")");

            } else if ("TRANSFERENCIA".equalsIgnoreCase(tipoOperacion)) {
                int idOrigen = Integer.parseInt(req.getParameter("idCuentaOrigen"));
                int idDestino = Integer.parseInt(req.getParameter("idCuentaDestino"));

                // Si es cliente, validar que la cuenta de origen le pertenezca
                if (usuario.getRol() == Usuario.Rol.CLIENTE) {
                    validarPropiedadCuenta(idOrigen, usuario.getIdCliente());
                }

                Transaccion tx = bancoServicio.realizarTransferencia(idOrigen, idDestino, monto, descripcion);
                req.setAttribute("exito", "Transferencia ACID completada con éxito. Código: " + tx.getCodigoTransaccion() + " (Monto: $" + String.format("%.2f", tx.getMonto()) + ")");
            } else {
                req.setAttribute("error", "Tipo de operación no reconocido.");
            }

        } catch (FondosInsuficientesException e) {
            logger.warn("Operación web rechazada por fondos insuficientes: {}", e.getMessage());
            req.setAttribute("error", "FONDOS INSUFICIENTES: Saldo disponible $" + String.format("%.2f", e.getSaldoDisponible())
                    + ", requerido $" + String.format("%.2f", e.getMontoRequerido()) + ".");
        } catch (CuentaBloqueadaException e) {
            logger.warn("Operación web rechazada por cuenta bloqueada: {}", e.getMessage());
            req.setAttribute("error", "CUENTA BLOQUEADA: " + e.getMessage());
        } catch (TransaccionInvalidaException | AccesoDenegadoException e) {
            logger.warn("Operación web inválida: {}", e.getMessage());
            req.setAttribute("error", e.getMessage());
        } catch (BancoException e) {
            logger.error("Error transaccional en plataforma web: {}", e.getMessage(), e);
            req.setAttribute("error", "Error interno al ejecutar la transacción: " + e.getMessage());
        } catch (Exception e) {
            logger.error("Error inesperado en operaciones: {}", e.getMessage(), e);
            req.setAttribute("error", "Error inesperado: " + e.getMessage());
        }

        recargarYForward(req, resp, usuario);
    }

    private void validarPropiedadCuenta(int idCuenta, Integer idCliente) throws BancoException {
        if (idCliente == null) {
            throw new AccesoDenegadoException("Su usuario no está vinculado a ningún cliente.");
        }
        Cuenta c = bancoServicio.buscarCuentaPorId(idCuenta);
        if (c == null || c.getIdCliente() != idCliente) {
            throw new AccesoDenegadoException("Solo puede debitar fondos desde sus propias cuentas bancarias.");
        }
    }

    private void cargarCuentasEnRequest(HttpServletRequest req, Usuario usuario) throws BancoException {
        if (usuario.getRol() == Usuario.Rol.CLIENTE && usuario.getIdCliente() != null) {
            req.setAttribute("cuentasOrigen", bancoServicio.listarCuentasDeCliente(usuario.getIdCliente()));
            req.setAttribute("todasLasCuentas", bancoServicio.reporteCuentasActivas());
        } else {
            List<Cuenta> activas = bancoServicio.reporteCuentasActivas();
            req.setAttribute("cuentasOrigen", activas);
            req.setAttribute("todasLasCuentas", activas);
        }
    }

    private List<Transaccion> obtenerHistorialCliente(int idCliente) throws BancoException {
        List<Cuenta> cuentas = bancoServicio.listarCuentasDeCliente(idCliente);
        List<Transaccion> movimientos = new ArrayList<>();
        for (Cuenta c : cuentas) {
            movimientos.addAll(bancoServicio.listarTransaccionesPorCuenta(c.getIdCuenta()));
        }
        movimientos.sort((t1, t2) -> {
            if (t1.getFechaHora() == null || t2.getFechaHora() == null) return 0;
            return t2.getFechaHora().compareTo(t1.getFechaHora());
        });
        return movimientos;
    }

    private void recargarYForward(HttpServletRequest req, HttpServletResponse resp, Usuario usuario)
            throws ServletException, IOException {
        try {
            cargarCuentasEnRequest(req, usuario);
            List<Transaccion> historial = usuario.getRol() == Usuario.Rol.CLIENTE && usuario.getIdCliente() != null
                    ? obtenerHistorialCliente(usuario.getIdCliente())
                    : bancoServicio.listarTransacciones();
            req.setAttribute("historial", historial);
        } catch (BancoException ignored) {}
        req.getRequestDispatcher("/WEB-INF/views/operaciones.jsp").forward(req, resp);
    }
}

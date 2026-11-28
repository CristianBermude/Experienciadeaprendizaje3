package banco.controlador;

import banco.excepciones.BancoException;
import banco.modelo.Cliente;
import banco.modelo.Cuenta;
import banco.modelo.Transaccion;
import banco.modelo.Usuario;
import banco.servicio.BancoServicio;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * Servlet del Dashboard interactivo del Banco.
 * Adapta la vista dinámicamente según el rol del usuario autenticado:
 * - ADMINISTRADOR / CAJERO: Estadísticas globales, conteos y transacciones recientes.
 * - CLIENTE: Cuentas propias, saldo total en custodia e historial personal de movimientos.
 */
@WebServlet(name = "DashboardServlet", urlPatterns = {"/app/dashboard"})
public class DashboardServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger logger = LogManager.getLogger(DashboardServlet.class);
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
            if (usuario.getRol() == Usuario.Rol.CLIENTE) {
                // Vista personalizada para el Cliente
                Integer idCliente = usuario.getIdCliente();
                List<Cuenta> misCuentas = new ArrayList<>();
                List<Transaccion> misMovimientos = new ArrayList<>();
                double saldoTotalCliente = 0.0;
                Cliente clienteInfo = null;

                if (idCliente != null && idCliente > 0) {
                    clienteInfo = bancoServicio.buscarClientePorId(idCliente);
                    misCuentas = bancoServicio.listarCuentasDeCliente(idCliente);
                    for (Cuenta c : misCuentas) {
                        saldoTotalCliente += c.getSaldo();
                        misMovimientos.addAll(bancoServicio.listarTransaccionesPorCuenta(c.getIdCuenta()));
                    }
                    // Ordenar movimientos cronológicamente descendente
                    misMovimientos.sort((t1, t2) -> {
                        if (t1.getFechaHora() == null || t2.getFechaHora() == null) return 0;
                        return t2.getFechaHora().compareTo(t1.getFechaHora());
                    });
                }

                req.setAttribute("clienteInfo", clienteInfo);
                req.setAttribute("misCuentas", misCuentas);
                req.setAttribute("misMovimientos", misMovimientos);
                req.setAttribute("saldoTotalCliente", saldoTotalCliente);

            } else {
                // Vista gerencial y operativa para Administrador y Cajero
                Map<String, Object> stats = bancoServicio.obtenerEstadisticasGlobales();
                List<Transaccion> ultimasTransacciones = bancoServicio.listarTransacciones();
                if (ultimasTransacciones.size() > 10) {
                    ultimasTransacciones = ultimasTransacciones.subList(0, 10);
                }

                req.setAttribute("stats", stats);
                req.setAttribute("ultimasTransacciones", ultimasTransacciones);
            }

            req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req, resp);

        } catch (BancoException e) {
            logger.error("Error al cargar datos del dashboard: {}", e.getMessage(), e);
            req.setAttribute("error", "Error al cargar la información del panel: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req, resp);
        }
    }
}

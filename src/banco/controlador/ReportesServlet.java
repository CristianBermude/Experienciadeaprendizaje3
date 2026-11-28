package banco.controlador;

import banco.excepciones.BancoException;
import banco.modelo.Cuenta;
import banco.modelo.Transaccion;
import banco.servicio.BancoServicio;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * Servlet de Reportes Gerenciales y Cuadre Contable.
 * Soporta los 5 reportes de cátedra:
 * 1. Cuentas Activas
 * 2. Cuentas Bloqueadas
 * 3. Clientes Registrados con saldo consolidado
 * 4. Historial Transaccional
 * 5. Totales acumulados y cuadre contable
 */
@WebServlet(name = "ReportesServlet", urlPatterns = {"/app/reportes"})
public class ReportesServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger logger = LogManager.getLogger(ReportesServlet.class);
    private BancoServicio bancoServicio;

    @Override
    public void init() throws ServletException {
        super.init();
        this.bancoServicio = new BancoServicio();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String tipo = req.getParameter("tipo");
        if (tipo == null || tipo.trim().isEmpty()) {
            tipo = "activas";
        }

        try {
            double totalDep = bancoServicio.obtenerTotalDepositado();
            double totalRet = bancoServicio.obtenerTotalRetirado();
            double totalTrf = bancoServicio.obtenerTotalTransferido();

            req.setAttribute("totalDepositado", totalDep);
            req.setAttribute("totalRetirado", totalRet);
            req.setAttribute("totalTransferido", totalTrf);
            req.setAttribute("tipoActual", tipo);

            switch (tipo.toLowerCase()) {
                case "bloqueadas":
                    List<Cuenta> bloqueadas = bancoServicio.reporteCuentasBloqueadas();
                    req.setAttribute("datosReporte", bloqueadas);
                    break;
                case "clientes":
                    List<Map<String, Object>> clientesConsolidados = bancoServicio.reporteClientesRegistrados();
                    req.setAttribute("datosReporte", clientesConsolidados);
                    break;
                case "historial":
                    List<Transaccion> historial = bancoServicio.reporteHistorialTransacciones();
                    req.setAttribute("datosReporte", historial);
                    break;
                case "activas":
                default:
                    List<Cuenta> activas = bancoServicio.reporteCuentasActivas();
                    req.setAttribute("datosReporte", activas);
                    break;
            }

            req.getRequestDispatcher("/WEB-INF/views/reportes.jsp").forward(req, resp);

        } catch (BancoException e) {
            logger.error("Error al generar reporte tipo '{}': {}", tipo, e.getMessage(), e);
            req.setAttribute("error", "Error al generar reporte: " + e.getMessage());
            req.getRequestDispatcher("/WEB-INF/views/reportes.jsp").forward(req, resp);
        }
    }
}

package banco.controlador;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

/**
 * Servlet para visualización en vivo de la bitácora de auditoría Log4J 2 (logs/banco.log).
 * Acceso restringido al rol ADMINISTRADOR.
 */
@WebServlet(name = "LogsServlet", urlPatterns = {"/app/logs"})
public class LogsServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final Logger logger = LogManager.getLogger(LogsServlet.class);

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        List<String> lineasLog = new ArrayList<>();
        File archivoLog = new File("logs/banco.log");

        if (!archivoLog.exists()) {
            archivoLog = new File("/usr/local/tomcat/logs/banco.log");
        }

        if (archivoLog.exists()) {
            try (BufferedReader reader = new BufferedReader(new FileReader(archivoLog))) {
                String linea;
                while ((linea = reader.readLine()) != null) {
                    lineasLog.add(linea);
                }
            } catch (IOException e) {
                logger.error("Error al leer bitácora física Log4j: {}", e.getMessage(), e);
            }
        }

        // Mostrar las últimas 200 líneas en orden cronológico inverso
        int totalLineas = lineasLog.size();
        int desde = Math.max(0, totalLineas - 200);
        List<String> ultimas = new ArrayList<>(lineasLog.subList(desde, totalLineas));
        Collections.reverse(ultimas);

        req.setAttribute("lineasLog", ultimas);
        req.setAttribute("totalLineas", totalLineas);
        req.setAttribute("rutaArchivo", archivoLog.getAbsolutePath());
        req.setAttribute("archivoExiste", archivoLog.exists());

        req.getRequestDispatcher("/WEB-INF/views/visor_logs.jsp").forward(req, resp);
    }
}

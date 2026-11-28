<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="banco.modelo.Usuario" %>
<%@ page import="java.util.List" %>
<%
    request.setAttribute("activePage", "logs");
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String cp = request.getContextPath();
    List<String> lineasLog = (List<String>) request.getAttribute("lineasLog");
    Integer totalLineas = (Integer) request.getAttribute("totalLineas");
    if (totalLineas == null) totalLineas = 0;
    String rutaArchivo = (String) request.getAttribute("rutaArchivo");
    Boolean archivoExiste = (Boolean) request.getAttribute("archivoExiste");
    if (archivoExiste == null) archivoExiste = false;
%>
<jsp:include page="layout/header.jsp">
    <jsp:param name="title" value="Auditoría Log4j 2 — Banco Académico UDB"/>
</jsp:include>

<div class="row mb-4 align-items-center">
    <div class="col-md-8">
        <h2 class="fw-bold text-dark mb-1">Bitácora de Auditoría en Vivo (Apache Log4j 2)</h2>
        <p class="text-muted mb-0">Trazabilidad en tiempo real de operaciones, transacciones ACID y excepciones.</p>
    </div>
    <div class="col-md-4 text-md-end mt-3 mt-md-0">
        <a href="<%= cp %>/app/logs" class="btn btn-outline-primary fw-semibold">
            <i class="bi bi-arrow-clockwise me-1"></i> Actualizar Bitácora
        </a>
    </div>
</div>

<div class="card stat-card shadow-sm mb-4">
    <div class="card-header bg-dark text-white py-3 d-flex justify-content-between align-items-center">
        <div>
            <i class="bi bi-terminal-fill text-warning me-2"></i>
            <span class="font-monospace small">logs/banco.log</span>
            <span class="badge bg-secondary ms-2"><%= totalLineas %> líneas registradas</span>
        </div>
        <div>
            <% if (archivoExiste) { %>
            <span class="badge bg-success"><i class="bi bi-check-circle me-1"></i> Archivo Activo</span>
            <% } else { %>
            <span class="badge bg-warning text-dark"><i class="bi bi-exclamation-circle me-1"></i> Esperando eventos</span>
            <% } %>
        </div>
    </div>
    <div class="card-body p-0 bg-black text-light font-monospace small" style="max-height: 540px; overflow-y: auto;">
        <div class="p-3">
            <% if (lineasLog != null && !lineasLog.isEmpty()) { 
                for (String linea : lineasLog) { 
                    String claseColor = "text-light";
                    if (linea.contains("[ERROR]")) {
                        claseColor = "text-danger fw-bold";
                    } else if (linea.contains("[WARN]")) {
                        claseColor = "text-warning fw-bold";
                    } else if (linea.contains("[INFO]")) {
                        claseColor = "text-info";
                    }
            %>
            <div class="<%= claseColor %> py-1 border-bottom border-secondary border-opacity-25">
                <%= linea.replace("<", "&lt;").replace(">", "&gt;") %>
            </div>
            <% } } else { %>
            <div class="text-muted text-center py-5">
                No hay líneas en la bitácora física por el momento. Realice depósitos, retiros o transferencias para generar eventos.
            </div>
            <% } %>
        </div>
    </div>
    <div class="card-footer bg-light small text-muted">
        Ruta física detectada: <code><%= rutaArchivo %></code>
    </div>
</div>

<jsp:include page="layout/footer.jsp"/>

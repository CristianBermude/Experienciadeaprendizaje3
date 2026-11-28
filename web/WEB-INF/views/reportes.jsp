<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="banco.modelo.Usuario" %>
<%@ page import="banco.modelo.Cuenta" %>
<%@ page import="banco.modelo.Transaccion" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    request.setAttribute("activePage", "reportes");
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String cp = request.getContextPath();
    String tipo = (String) request.getAttribute("tipoActual");
    if (tipo == null) tipo = "activas";
    Double totalDep = (Double) request.getAttribute("totalDepositado");
    Double totalRet = (Double) request.getAttribute("totalRetirado");
    Double totalTrf = (Double) request.getAttribute("totalTransferido");
    if (totalDep == null) totalDep = 0.0;
    if (totalRet == null) totalRet = 0.0;
    if (totalTrf == null) totalTrf = 0.0;
    Object datosReporte = request.getAttribute("datosReporte");
%>
<jsp:include page="layout/header.jsp">
    <jsp:param name="title" value="Reportes Gerenciales — Banco Académico UDB"/>
</jsp:include>

<div class="row mb-4">
    <div class="col-12">
        <h2 class="fw-bold text-dark mb-1">Reportes Gerenciales y Cuadre Contable</h2>
        <p class="text-muted mb-0">Consultas analíticas especializadas requeridas por la cátedra de POO.</p>
    </div>
</div>

<!-- TARJETAS DE CUADRE CONTABLE -->
<div class="row g-3 mb-4">
    <div class="col-md-4">
        <div class="card stat-card bg-white p-3 border-start border-4 border-success">
            <div class="text-muted small text-uppercase fw-semibold">Total Depositado Acumulado</div>
            <div class="fs-4 fw-bold text-success mt-1">$<%= String.format("%.2f", totalDep) %></div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card stat-card bg-white p-3 border-start border-4 border-danger">
            <div class="text-muted small text-uppercase fw-semibold">Total Retirado Acumulado</div>
            <div class="fs-4 fw-bold text-danger mt-1">$<%= String.format("%.2f", totalRet) %></div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card stat-card bg-white p-3 border-start border-4 border-primary">
            <div class="text-muted small text-uppercase fw-semibold">Total Transferido en Custodia</div>
            <div class="fs-4 fw-bold text-primary mt-1">$<%= String.format("%.2f", totalTrf) %></div>
        </div>
    </div>
</div>

<!-- SELECTOR DE REPORTES -->
<div class="card stat-card shadow-sm mb-4">
    <div class="card-header bg-white py-3">
        <div class="d-flex flex-wrap gap-2">
            <a href="<%= cp %>/app/reportes?tipo=activas" class="btn btn-sm <%= "activas".equalsIgnoreCase(tipo) ? "btn-primary" : "btn-outline-primary" %>">
                <i class="bi bi-check-circle me-1"></i> 1. Cuentas Activas
            </a>
            <a href="<%= cp %>/app/reportes?tipo=bloqueadas" class="btn btn-sm <%= "bloqueadas".equalsIgnoreCase(tipo) ? "btn-warning" : "btn-outline-warning" %>">
                <i class="bi bi-lock me-1"></i> 2. Cuentas Bloqueadas
            </a>
            <a href="<%= cp %>/app/reportes?tipo=clientes" class="btn btn-sm <%= "clientes".equalsIgnoreCase(tipo) ? "btn-info" : "btn-outline-info" %>">
                <i class="bi bi-people me-1"></i> 3. Clientes con Saldo Consolidado
            </a>
            <a href="<%= cp %>/app/reportes?tipo=historial" class="btn btn-sm <%= "historial".equalsIgnoreCase(tipo) ? "btn-dark" : "btn-outline-dark" %>">
                <i class="bi bi-clock-history me-1"></i> 4. Historial Transaccional Completo
            </a>
        </div>
    </div>

    <div class="card-body p-0">
        <div class="table-responsive">
            <% if ("activas".equalsIgnoreCase(tipo) || "bloqueadas".equalsIgnoreCase(tipo)) { 
                List<Cuenta> cuentas = (List<Cuenta>) datosReporte;
            %>
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light small">
                    <tr>
                        <th>Número de Cuenta</th>
                        <th>ID Titular</th>
                        <th>Tipo</th>
                        <th>Estado</th>
                        <th>Rendimiento Mensual</th>
                        <th class="text-end">Saldo</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (cuentas != null && !cuentas.isEmpty()) { for (Cuenta c : cuentas) { %>
                    <tr>
                        <td class="fw-bold text-primary"><%= c.getNumeroCuenta() %></td>
                        <td>Cliente #<%= c.getIdCliente() %></td>
                        <td><span class="badge bg-light text-dark border"><%= c.getTipoCuenta() %></span></td>
                        <td>
                            <span class="badge <%= c.getEstado().name().equals("ACTIVA") ? "badge-estado-activa" : "badge-estado-bloqueada" %>">
                                <%= c.getEstado() %>
                            </span>
                        </td>
                        <td class="small text-muted">+$<%= String.format("%.2f", c.calcularRendimientoEstimadoMensual()) %></td>
                        <td class="text-end fw-bold text-success">$<%= String.format("%.2f", c.getSaldo()) %></td>
                    </tr>
                    <% } } else { %>
                    <tr><td colspan="6" class="text-center text-muted py-4">Sin registros para este reporte.</td></tr>
                    <% } %>
                </tbody>
            </table>

            <% } else if ("clientes".equalsIgnoreCase(tipo)) { 
                List<Map<String, Object>> clientesConsolidados = (List<Map<String, Object>>) datosReporte;
            %>
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light small">
                    <tr>
                        <th>Código</th>
                        <th>DUI</th>
                        <th>Nombre Completo</th>
                        <th>Estado</th>
                        <th>Cuentas Vinculadas</th>
                        <th class="text-end">Saldo Consolidado Total</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (clientesConsolidados != null && !clientesConsolidados.isEmpty()) { 
                        for (Map<String, Object> map : clientesConsolidados) { %>
                    <tr>
                        <td class="fw-bold text-primary"><%= map.get("codigoCliente") %></td>
                        <td class="font-monospace small"><%= map.get("dui") %></td>
                        <td class="fw-semibold"><%= map.get("nombreCompleto") %></td>
                        <td><span class="badge bg-light text-dark border"><%= map.get("estado") %></span></td>
                        <td><span class="badge bg-secondary"><%= map.get("totalCuentas") %> cuentas</span></td>
                        <td class="text-end fw-bold text-success">$<%= String.format("%.2f", (Double) map.get("saldoConsolidado")) %></td>
                    </tr>
                    <% } } else { %>
                    <tr><td colspan="6" class="text-center text-muted py-4">Sin clientes registrados.</td></tr>
                    <% } %>
                </tbody>
            </table>

            <% } else if ("historial".equalsIgnoreCase(tipo)) { 
                List<Transaccion> txs = (List<Transaccion>) datosReporte;
            %>
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light small">
                    <tr>
                        <th>Código TX</th>
                        <th>Fecha y Hora</th>
                        <th>Tipo</th>
                        <th>Cuenta Origen</th>
                        <th>Cuenta Destino</th>
                        <th class="text-end">Monto</th>
                        <th>Concepto / Descripción</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (txs != null && !txs.isEmpty()) { for (Transaccion tx : txs) { %>
                    <tr>
                        <td class="fw-semibold text-primary"><%= tx.getCodigoTransaccion() %></td>
                        <td class="small text-muted"><%= tx.getFechaHora() != null ? tx.getFechaHora().toString().substring(0, 19) : "" %></td>
                        <td>
                            <% if (tx.getTipo() == Transaccion.Tipo.DEPOSITO) { %>
                            <span class="badge bg-success">DEPÓSITO</span>
                            <% } else if (tx.getTipo() == Transaccion.Tipo.RETIRO) { %>
                            <span class="badge bg-danger">RETIRO</span>
                            <% } else { %>
                            <span class="badge bg-primary">TRANSFERENCIA</span>
                            <% } %>
                        </td>
                        <td><%= tx.getNumeroCuentaOrigen() != null ? tx.getNumeroCuentaOrigen() : ("ID #" + tx.getIdCuentaOrigen()) %></td>
                        <td><%= tx.getNumeroCuentaDestino() != null ? tx.getNumeroCuentaDestino() : (tx.getIdCuentaDestino() != null ? "ID #" + tx.getIdCuentaDestino() : "-") %></td>
                        <td class="text-end fw-bold">$<%= String.format("%.2f", tx.getMonto()) %></td>
                        <td class="small text-muted"><%= tx.getDescripcion() %></td>
                    </tr>
                    <% } } else { %>
                    <tr><td colspan="7" class="text-center text-muted py-4">No hay transacciones registradas.</td></tr>
                    <% } %>
                </tbody>
            </table>
            <% } %>
        </div>
    </div>
</div>

<jsp:include page="layout/footer.jsp"/>

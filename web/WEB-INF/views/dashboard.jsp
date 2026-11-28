<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="banco.modelo.Usuario" %>
<%@ page import="banco.modelo.Cliente" %>
<%@ page import="banco.modelo.Cuenta" %>
<%@ page import="banco.modelo.Transaccion" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%
    request.setAttribute("activePage", "dashboard");
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String cp = request.getContextPath();
%>
<jsp:include page="layout/header.jsp">
    <jsp:param name="title" value="Dashboard Principal — Banco Académico UDB"/>
</jsp:include>

<% if (request.getParameter("error") != null && "acceso_denegado".equals(request.getParameter("error"))) { %>
<div class="alert alert-warning alert-dismissible fade show d-flex align-items-center" role="alert">
    <i class="bi bi-shield-exclamation fs-4 me-2"></i>
    <div><strong>Acceso restringido:</strong> Su rol actual (<strong><%= usuario.getRol() %></strong>) no posee permisos para acceder al módulo solicitado.</div>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
<% } %>

<% if (usuario.getRol() == Usuario.Rol.CLIENTE) { 
    Cliente cli = (Cliente) request.getAttribute("clienteInfo");
    List<Cuenta> misCuentas = (List<Cuenta>) request.getAttribute("misCuentas");
    List<Transaccion> misMovimientos = (List<Transaccion>) request.getAttribute("misMovimientos");
    Double saldoTotal = (Double) request.getAttribute("saldoTotalCliente");
    if (saldoTotal == null) saldoTotal = 0.0;
%>
<!-- VISTA EXCLUSIVA PARA EL ROL CLIENTE -->
<div class="row mb-4">
    <div class="col-12">
        <div class="card border-0 bg-primary text-white shadow-sm p-4 rounded-4" style="background: linear-gradient(135deg, #1e3a8a 0%, #0284c7 100%);">
            <div class="d-flex flex-wrap justify-content-between align-items-center">
                <div>
                    <span class="badge bg-white text-primary mb-2 px-3 py-1 fw-bold">PORTAL CLIENTE</span>
                    <h2 class="fw-bold mb-1">¡Bienvenido, <%= cli != null ? cli.getNombreCompleto() : usuario.getNombreCompleto() %>!</h2>
                    <p class="mb-0 text-white-50">
                        Código: <strong><%= cli != null ? cli.getCodigoCliente() : "N/A" %></strong> · 
                        DUI: <strong><%= cli != null ? cli.getDui() : "N/A" %></strong>
                    </p>
                </div>
                <div class="text-md-end mt-3 mt-md-0 bg-white bg-opacity-10 p-3 rounded-3">
                    <div class="text-white-50 small text-uppercase">Saldo Total Consolidado</div>
                    <div class="fs-2 fw-bold text-warning">$<%= String.format("%.2f", saldoTotal) %></div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="row g-4 mb-4">
    <div class="col-lg-5">
        <div class="card stat-card shadow-sm h-100">
            <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
                <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-wallet2 text-primary me-2"></i>Mis Cuentas Bancarias</h5>
                <a href="<%= cp %>/app/operaciones" class="btn btn-sm btn-primary">
                    <i class="bi bi-send me-1"></i> Transferir
                </a>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light small">
                            <tr>
                                <th>Número de Cuenta</th>
                                <th>Tipo</th>
                                <th>Estado</th>
                                <th class="text-end">Saldo</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (misCuentas != null && !misCuentas.isEmpty()) { 
                                for (Cuenta c : misCuentas) { %>
                            <tr>
                                <td class="fw-semibold text-primary"><%= c.getNumeroCuenta() %></td>
                                <td><span class="badge bg-light text-dark border"><%= c.getTipoCuenta() %></span></td>
                                <td>
                                    <span class="badge <%= c.getEstado().name().equals("ACTIVA") ? "badge-estado-activa" : "badge-estado-bloqueada" %>">
                                        <%= c.getEstado() %>
                                    </span>
                                </td>
                                <td class="text-end fw-bold text-success">$<%= String.format("%.2f", c.getSaldo()) %></td>
                            </tr>
                            <% } } else { %>
                            <tr><td colspan="4" class="text-center text-muted py-4">No posee cuentas bancarias asociadas.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <div class="col-lg-7">
        <div class="card stat-card shadow-sm h-100">
            <div class="card-header bg-white py-3">
                <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-clock-history text-primary me-2"></i>Historial Reciente de Mis Movimientos</h5>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light small">
                            <tr>
                                <th>Código</th>
                                <th>Fecha</th>
                                <th>Tipo</th>
                                <th>Detalle</th>
                                <th class="text-end">Monto</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (misMovimientos != null && !misMovimientos.isEmpty()) { 
                                for (Transaccion tx : misMovimientos) { %>
                            <tr>
                                <td class="small fw-semibold"><%= tx.getCodigoTransaccion() %></td>
                                <td class="small text-muted"><%= tx.getFechaHora() != null ? tx.getFechaHora().toString().substring(0, 16) : "" %></td>
                                <td>
                                    <% if (tx.getTipo() == Transaccion.Tipo.DEPOSITO) { %>
                                    <span class="badge bg-success">Depósito</span>
                                    <% } else if (tx.getTipo() == Transaccion.Tipo.RETIRO) { %>
                                    <span class="badge bg-danger">Retiro</span>
                                    <% } else { %>
                                    <span class="badge bg-primary">Transferencia</span>
                                    <% } %>
                                </td>
                                <td class="small text-truncate" style="max-width: 180px;"><%= tx.getDescripcion() %></td>
                                <td class="text-end fw-bold">$<%= String.format("%.2f", tx.getMonto()) %></td>
                            </tr>
                            <% } } else { %>
                            <tr><td colspan="5" class="text-center text-muted py-4">Sin transacciones registradas.</td></tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<% } else { 
    // VISTA PARA ADMINISTRADOR Y CAJERO
    Map<String, Object> stats = (Map<String, Object>) request.getAttribute("stats");
    List<Transaccion> ultimas = (List<Transaccion>) request.getAttribute("ultimasTransacciones");
%>
<div class="row mb-4 align-items-center">
    <div class="col-md-8">
        <h2 class="fw-bold text-dark mb-1">Panel de Control Gerencial</h2>
        <p class="text-muted mb-0">
            Bienvenido, <strong><%= usuario.getNombreCompleto() %></strong> · 
            Sesión activa como <span class="badge <%= usuario.getRol() == Usuario.Rol.ADMINISTRADOR ? "badge-rol-admin" : "badge-rol-cajero" %>"><%= usuario.getRol() %></span>
        </p>
    </div>
    <div class="col-md-4 text-md-end mt-3 mt-md-0">
        <a href="<%= cp %>/app/operaciones" class="btn btn-primary fw-semibold shadow-sm">
            <i class="bi bi-plus-circle me-1"></i> Nueva Operación
        </a>
    </div>
</div>

<!-- TARJETAS DE MÉTRICAS GLOBALES -->
<div class="row g-3 mb-4">
    <div class="col-sm-6 col-xl-2">
        <div class="card stat-card bg-white p-3 h-100">
            <div class="text-muted small text-uppercase fw-semibold">Clientes</div>
            <div class="d-flex justify-content-between align-items-center mt-2">
                <span class="fs-3 fw-bold text-primary"><%= stats != null ? stats.get("totalClientes") : "0" %></span>
                <i class="bi bi-people fs-2 text-primary opacity-50"></i>
            </div>
            <small class="text-muted"><%= stats != null ? stats.get("clientesActivos") : "0" %> activos</small>
        </div>
    </div>

    <div class="col-sm-6 col-xl-2">
        <div class="card stat-card bg-white p-3 h-100">
            <div class="text-muted small text-uppercase fw-semibold">Cuentas</div>
            <div class="d-flex justify-content-between align-items-center mt-2">
                <span class="fs-3 fw-bold text-info"><%= stats != null ? stats.get("totalCuentas") : "0" %></span>
                <i class="bi bi-wallet2 fs-2 text-info opacity-50"></i>
            </div>
            <small class="text-muted"><%= stats != null ? stats.get("cuentasActivas") : "0" %> activas</small>
        </div>
    </div>

    <div class="col-sm-6 col-xl-2">
        <div class="card stat-card bg-white p-3 h-100">
            <div class="text-muted small text-uppercase fw-semibold">En Custodia</div>
            <div class="d-flex justify-content-between align-items-center mt-2">
                <span class="fs-5 fw-bold text-success">$<%= stats != null ? String.format("%.2f", (Double) stats.get("saldoTotalCustodia")) : "0.00" %></span>
                <i class="bi bi-safe fs-2 text-success opacity-50"></i>
            </div>
            <small class="text-muted">Saldo global</small>
        </div>
    </div>

    <div class="col-sm-6 col-xl-2">
        <div class="card stat-card bg-white p-3 h-100">
            <div class="text-muted small text-uppercase fw-semibold">Depositado</div>
            <div class="d-flex justify-content-between align-items-center mt-2">
                <span class="fs-5 fw-bold text-success">$<%= stats != null ? String.format("%.2f", (Double) stats.get("totalDepositado")) : "0.00" %></span>
                <i class="bi bi-arrow-down-circle fs-2 text-success opacity-50"></i>
            </div>
            <small class="text-muted">Total histórico</small>
        </div>
    </div>

    <div class="col-sm-6 col-xl-2">
        <div class="card stat-card bg-white p-3 h-100">
            <div class="text-muted small text-uppercase fw-semibold">Retirado</div>
            <div class="d-flex justify-content-between align-items-center mt-2">
                <span class="fs-5 fw-bold text-danger">$<%= stats != null ? String.format("%.2f", (Double) stats.get("totalRetirado")) : "0.00" %></span>
                <i class="bi bi-arrow-up-circle fs-2 text-danger opacity-50"></i>
            </div>
            <small class="text-muted">Total histórico</small>
        </div>
    </div>

    <div class="col-sm-6 col-xl-2">
        <div class="card stat-card bg-white p-3 h-100">
            <div class="text-muted small text-uppercase fw-semibold">Transferido</div>
            <div class="d-flex justify-content-between align-items-center mt-2">
                <span class="fs-5 fw-bold text-primary">$<%= stats != null ? String.format("%.2f", (Double) stats.get("totalTransferido")) : "0.00" %></span>
                <i class="bi bi-arrow-left-right fs-2 text-primary opacity-50"></i>
            </div>
            <small class="text-muted"><%= stats != null ? stats.get("totalTransacciones") : "0" %> txs ACID</small>
        </div>
    </div>
</div>

<!-- ÚLTIMAS TRANSACCIONES REGISTRADAS -->
<div class="card stat-card shadow-sm mb-4">
    <div class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
        <h5 class="fw-bold mb-0 text-dark"><i class="bi bi-activity text-primary me-2"></i>Últimas Transacciones Registradas en el Sistema</h5>
        <a href="<%= cp %>/app/reportes?tipo=historial" class="btn btn-sm btn-outline-secondary">Ver historial completo</a>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light small">
                    <tr>
                        <th>Código TX</th>
                        <th>Fecha y Hora</th>
                        <th>Tipo</th>
                        <th>Cuenta Origen</th>
                        <th>Cuenta Destino</th>
                        <th class="text-end">Monto</th>
                        <th>Descripción</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (ultimas != null && !ultimas.isEmpty()) { 
                        for (Transaccion tx : ultimas) { %>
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
        </div>
    </div>
</div>
<% } %>

<jsp:include page="layout/footer.jsp"/>

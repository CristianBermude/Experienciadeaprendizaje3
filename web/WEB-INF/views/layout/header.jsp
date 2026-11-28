<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="banco.modelo.Usuario" %>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    String activePage = (String) request.getAttribute("activePage");
    if (activePage == null) activePage = "";
    String cp = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${param.title != null ? param.title : 'Banco Académico UDB'}</title>
    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Custom CSS -->
    <link href="<%= cp %>/css/styles.css" rel="stylesheet">
</head>
<body>

<nav class="navbar navbar-expand-lg navbar-dark navbar-banco sticky-top">
    <div class="container-fluid px-4">
        <a class="navbar-brand d-flex align-items-center" href="<%= cp %>/app/dashboard">
            <i class="bi bi-bank2 fs-3 text-warning me-2"></i>
            <div>
                <div class="brand-title lh-1">BANCO ACADÉMICO UDB</div>
                <small class="text-white-50" style="font-size: 0.72rem;">Plataforma Web Transaccional · Fase 3</small>
            </div>
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navMenu">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="navMenu">
            <% if (usuario != null) { %>
            <ul class="navbar-nav me-auto mb-2 mb-lg-0 ms-lg-3">
                <li class="nav-item">
                    <a class="nav-link <%= "dashboard".equals(activePage) ? "active fw-bold text-warning" : "" %>" 
                       href="<%= cp %>/app/dashboard">
                        <i class="bi bi-speedometer2 me-1"></i> Dashboard
                    </a>
                </li>

                <li class="nav-item">
                    <a class="nav-link <%= "operaciones".equals(activePage) ? "active fw-bold text-warning" : "" %>" 
                       href="<%= cp %>/app/operaciones">
                        <i class="bi bi-cash-coin me-1"></i> Operaciones
                    </a>
                </li>

                <% if (usuario.getRol() == Usuario.Rol.ADMINISTRADOR || usuario.getRol() == Usuario.Rol.CAJERO) { %>
                <li class="nav-item">
                    <a class="nav-link <%= "clientes".equals(activePage) ? "active fw-bold text-warning" : "" %>" 
                       href="<%= cp %>/app/clientes">
                        <i class="bi bi-people me-1"></i> Clientes
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <%= "cuentas".equals(activePage) ? "active fw-bold text-warning" : "" %>" 
                       href="<%= cp %>/app/cuentas">
                        <i class="bi bi-wallet2 me-1"></i> Cuentas
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link <%= "reportes".equals(activePage) ? "active fw-bold text-warning" : "" %>" 
                       href="<%= cp %>/app/reportes">
                        <i class="bi bi-graph-up me-1"></i> Reportes
                    </a>
                </li>
                <% } %>

                <% if (usuario.getRol() == Usuario.Rol.ADMINISTRADOR) { %>
                <li class="nav-item">
                    <a class="nav-link <%= "logs".equals(activePage) ? "active fw-bold text-warning" : "" %>" 
                       href="<%= cp %>/app/logs">
                        <i class="bi bi-journal-text me-1"></i> Auditoría Log4j
                    </a>
                </li>
                <% } %>
            </ul>

            <div class="d-flex align-items-center text-white">
                <div class="me-3 text-end d-none d-md-block">
                    <div class="fw-semibold small"><%= usuario.getNombreCompleto() %></div>
                    <span class="badge <%= usuario.getRol() == Usuario.Rol.ADMINISTRADOR ? "badge-rol-admin" : (usuario.getRol() == Usuario.Rol.CAJERO ? "badge-rol-cajero" : "badge-rol-cliente") %>">
                        <%= usuario.getRol() %>
                    </span>
                </div>
                <a href="<%= cp %>/logout" class="btn btn-outline-light btn-sm" title="Cerrar Sesión">
                    <i class="bi bi-box-arrow-right me-1"></i> Salir
                </a>
            </div>
            <% } %>
        </div>
    </div>
</nav>

<main class="container-fluid px-4 py-4 flex-grow-1">

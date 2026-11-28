<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String cp = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String msg = request.getParameter("msg");
    String errParam = request.getParameter("error");
    if ("sesion_requerida".equals(errParam)) {
        error = "Debe iniciar sesión para acceder a las funciones del banco.";
    }
    String usuarioAnterior = (String) request.getAttribute("usernameAnterior");
    if (usuarioAnterior == null) usuarioAnterior = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Iniciar Sesión — Banco Académico UDB</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<%= cp %>/css/styles.css" rel="stylesheet">
    <style>
        .login-card {
            max-width: 460px;
            border-radius: 16px;
            box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1);
        }
        .demo-btn {
            font-size: 0.8rem;
            padding: 0.35rem 0.6rem;
        }
    </style>
</head>
<body class="bg-light d-flex align-items-center justify-content-center py-5">

<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-7 col-lg-5">
            <div class="card login-card border-0 bg-white p-4 p-md-5 mx-auto">
                <div class="text-center mb-4">
                    <div class="d-inline-flex p-3 rounded-circle bg-primary bg-opacity-10 text-primary mb-3">
                        <i class="bi bi-bank2 fs-1 text-primary"></i>
                    </div>
                    <h3 class="fw-bold text-dark mb-1">Banco Académico UDB</h3>
                    <p class="text-muted small">Plataforma Web Transaccional · Fase 3</p>
                </div>

                <% if (error != null) { %>
                <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center small py-2" role="alert">
                    <i class="bi bi-exclamation-triangle-fill me-2 fs-5"></i>
                    <div><%= error %></div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
                <% } %>

                <% if ("sesion_cerrada".equals(msg)) { %>
                <div class="alert alert-success alert-dismissible fade show d-flex align-items-center small py-2" role="alert">
                    <i class="bi bi-check-circle-fill me-2 fs-5"></i>
                    <div>Ha cerrado su sesión de forma segura.</div>
                    <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                </div>
                <% } %>

                <form action="<%= cp %>/login" method="post" id="loginForm">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold text-secondary">Usuario</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0 text-muted"><i class="bi bi-person"></i></span>
                            <input type="text" name="username" id="txtUsername" class="form-control border-start-0" 
                                   value="<%= usuarioAnterior %>" placeholder="Ingrese su usuario" required autofocus>
                        </div>
                    </div>

                    <div class="mb-4">
                        <label class="form-label small fw-semibold text-secondary">Contraseña</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0 text-muted"><i class="bi bi-lock"></i></span>
                            <input type="password" name="password" id="txtPassword" class="form-control border-start-0" 
                                   placeholder="Ingrese su contraseña" required>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold shadow-sm">
                        <i class="bi bi-box-arrow-in-right me-1"></i> Iniciar Sesión
                    </button>
                </form>

                <!-- Panel de Acceso Rápido para Demostración Académica -->
                <div class="mt-4 pt-3 border-top">
                    <div class="text-muted small text-center mb-2 fw-semibold">
                        <i class="bi bi-lightning-charge-fill text-warning"></i> Cuentas de Prueba (Rúbrica Fase 3):
                    </div>
                    <div class="d-flex flex-wrap gap-2 justify-content-center">
                        <button type="button" class="btn btn-outline-secondary demo-btn" 
                                onclick="cargarCredenciales('admin', 'admin123')">
                            <span class="badge bg-purple text-white bg-dark">ADMIN</span> admin
                        </button>
                        <button type="button" class="btn btn-outline-secondary demo-btn" 
                                onclick="cargarCredenciales('cajero1', 'cajero123')">
                            <span class="badge bg-primary">CAJERO</span> cajero1
                        </button>
                        <button type="button" class="btn btn-outline-secondary demo-btn" 
                                onclick="cargarCredenciales('crivera', 'cliente123')">
                            <span class="badge bg-success">CLIENTE</span> crivera
                        </button>
                    </div>
                </div>

                <div class="text-center mt-4">
                    <small class="text-muted">POO901 · Universidad Don Bosco (UDB Virtual)</small>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
function cargarCredenciales(user, pass) {
    document.getElementById('txtUsername').value = user;
    document.getElementById('txtPassword').value = pass;
    document.getElementById('loginForm').submit();
}
</script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>

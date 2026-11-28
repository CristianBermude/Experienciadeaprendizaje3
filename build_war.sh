#!/usr/bin/env bash
set -e

# ==============================================================================
# SCRIPT DE COMPILACIÓN Y EMPAQUETADO WAR — BANCO ACADÉMICO UDB (FASE 3)
# ==============================================================================

echo "================================================================================"
echo "  EMPAQUETANDO ARCHIVO WAR WEB — BANCO ACADÉMICO UDB"
echo "================================================================================"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

BUILD_DIR="build/webapp"
DIST_DIR="dist"

# 1. Limpieza de artefactos previos
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/WEB-INF/classes"
mkdir -p "$BUILD_DIR/WEB-INF/lib"
mkdir -p "$DIST_DIR"

# 2. Compilación de fuentes Java
echo "[1/4] Compilando clases Java para Java 17 LTS (Capa de Modelo, Datos, Servicio, Excepciones y Controladores)..."
javac --release 17 -encoding UTF-8 -cp "lib/*:bin" -d "$BUILD_DIR/WEB-INF/classes" $(find src -name "*.java" ! -name "GeneradorCapturas.java")

# 3. Copiar recursos a WEB-INF/classes
echo "[2/4] Copiando configuración Log4j 2 a classpath..."
cp src/log4j2.xml "$BUILD_DIR/WEB-INF/classes/"

# 4. Copiar recursos web (JSP, CSS, WEB-INF/web.xml)
echo "[3/4] Copiando vistas JSP, hojas de estilo y descriptor de despliegue web.xml..."
cp -R web/* "$BUILD_DIR/"

# Copiar librerías requeridas en tiempo de ejecución (excluyendo el servlet-api provisto por Tomcat)
cp lib/mysql-connector-j-*.jar "$BUILD_DIR/WEB-INF/lib/"
cp lib/log4j-api-*.jar "$BUILD_DIR/WEB-INF/lib/"
cp lib/log4j-core-*.jar "$BUILD_DIR/WEB-INF/lib/"
cp lib/jstl-*.jar "$BUILD_DIR/WEB-INF/lib/" 2>/dev/null || true

# 5. Generar archivo WAR
echo "[4/4] Empaquetando dist/banco.war..."
jar -cf "$DIST_DIR/banco.war" -C "$BUILD_DIR" .

echo "================================================================================"
echo "  ¡EMPAQUETADO EXITOSO! Artefacto generado: dist/banco.war"
echo "  Tamaño: $(ls -lh "$DIST_DIR/banco.war" | awk '{print $5}')"
echo "================================================================================"

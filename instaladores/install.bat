@echo off
title Instalador del Sistema de Gestión de Cooperativas - SGGCorp
color 0A

echo.
echo ===============================================
echo 🚀 Bienvenido al instalador de SGGCorp
echo Sistema de Gestión de Cooperativas y Mutualistas
echo ===============================================
echo.

:: ================================
:: Verificar Node.js
:: ================================
echo Verificando versión de Node.js...
node --version > nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Node.js no está instalado.
    echo Se requiere Node.js 20.18.x o superior (LTS).
    echo Última versión LTS 20.x: 20.19.4 (15-Jul-2025)
    echo Descargue desde: https://nodejs.org/dist/latest-v20.x/
    pause
    exit /b 1
)

:: Extraer versión: v20.19.4 → 20, 19, 4
for /f "tokens=1,2,3 delims=." %%a in ('node --version') do (
    set NODE_MAJOR=%%a
    set NODE_MINOR=%%b
    set NODE_PATCH=%%c
)
set NODE_MAJOR=%NODE_MAJOR:~1%

set MIN_NODE_MAJOR=20
set MIN_NODE_MINOR=18

if %NODE_MAJOR% LSS %MIN_NODE_MAJOR% (
    echo ❌ Versión de Node.js no compatible.
    echo Se requiere ^>=%MIN_NODE_MAJOR%.%MIN_NODE_MINOR%.x
    echo Versión actual: v%NODE_MAJOR%.%NODE_MINOR%.%NODE_PATCH%
    echo Última versión recomendada: 20.19.4
    echo Descargue desde: https://nodejs.org/dist/latest-v20.x/
    pause
    exit /b 1
)

if %NODE_MAJOR% EQU %MIN_NODE_MAJOR% if %NODE_MINOR% LSS %MIN_NODE_MINOR% (
    echo ❌ Versión de Node.js no compatible.
    echo Se requiere ^>=%MIN_NODE_MAJOR%.%MIN_NODE_MINOR%.x
    echo Versión actual: v%NODE_MAJOR%.%NODE_MINOR%.%NODE_PATCH%
    echo Última versión recomendada: 20.19.4
    echo Descargue desde: https://nodejs.org/dist/latest-v20.x/
    pause
    exit /b 1
)

if %NODE_MAJOR% GTR %MIN_NODE_MAJOR% (
    echo ✅ Node.js versión compatible detectada: v%NODE_MAJOR%.%NODE_MINOR%.%NODE_PATCH% ^(superior a 20.18.x^)
) else if %NODE_MAJOR% EQU %MIN_NODE_MAJOR% if %NODE_MINOR% GEQ %MIN_NODE_MINOR% (
    echo ✅ Node.js versión compatible detectada: v%NODE_MAJOR%.%NODE_MINOR%.%NODE_PATCH%
)

:: ================================
:: Verificar PostgreSQL (instalado y en ejecución)
:: ================================
echo.
echo Verificando PostgreSQL...

:: 1. ¿Está psql en PATH?
psql --version > nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  PostgreSQL no detectado en PATH.
    echo Se requiere PostgreSQL 16.3 o superior (16.x o 17.x).
    echo Descargue desde: https://www.postgresql.org/download/windows/
    echo.
    echo Asegúrese de:
    echo   - Instalar PostgreSQL ^>=16.3
    echo   - Agregar 'psql' al PATH durante la instalación
    echo   - Iniciar el servicio en puerto 5432
    echo.
    echo Presione cualquier tecla para continuar si ya lo tiene instalado...
    pause
    goto :skip_pg_version_check
)

:: 2. ¿Versión compatible?
for /f "tokens=3" %%v in ('psql --version') do set PG_VERSION=%%v
for /f "delims=." %%a in ("%PG_VERSION%") do set PG_MAJOR=%%a
for /f "tokens=1,2 delims=." %%a in ("%PG_VERSION%") do set PG_MINOR=%%b

set MIN_PG_MAJOR=16
set MIN_PG_MINOR=3

if %PG_MAJOR% LSS %MIN_PG_MAJOR% (
    echo ❌ Versión de PostgreSQL no compatible.
    echo Se requiere ^>=%MIN_PG_MAJOR%.%MIN_PG_MINOR%
    echo Versión actual: %PG_VERSION%
    echo Use PostgreSQL 16.3+ o 17.x desde:
    echo https://www.postgresql.org/download/windows/
    pause
    exit /b 1
)
if %PG_MAJOR% EQU %MIN_PG_MAJOR% if %PG_MINOR% LSS %MIN_PG_MINOR% (
    echo ❌ Versión de PostgreSQL no compatible.
    echo Se requiere ^>=%MIN_PG_MAJOR%.%MIN_PG_MINOR%
    echo Versión actual: %PG_VERSION%
    echo Use PostgreSQL 16.3+ o 17.x desde:
    echo https://www.postgresql.org/download/windows/
    pause
    exit /b 1
)

if %PG_MAJOR% GTR %MIN_PG_MAJOR% (
    echo ✅ PostgreSQL versión compatible detectada: %PG_VERSION% ^(superior a 16.3^)
) else if %PG_MAJOR% EQU %MIN_PG_MAJOR% if %PG_MINOR% GEQ %MIN_PG_MINOR% (
    echo ✅ PostgreSQL versión compatible detectada: %PG_VERSION%
)

:: 3. ¿Está el servicio en ejecución?
echo.
echo Verificando si el servicio de PostgreSQL está en ejecución...

set PG_SERVICE_FOUND=0
for /f "tokens=3" %%s in ('sc queryex type^= service state^= all ^| findstr /i "postgresql postgres"') do (
    sc query "%%s" | findstr /i "RUNNING" > nul
    if !errorlevel! equ 0 (
        echo ✅ Servicio de PostgreSQL en ejecución: %%s
        set PG_SERVICE_FOUND=1
        goto :pg_service_ok
    )
)

if %PG_SERVICE_FOUND% equ 0 (
    echo ⚠️  No se detectó ningún servicio de PostgreSQL en ejecución.
    echo Asegúrese de que el servicio esté iniciado (por ejemplo, 'postgresql-x64-16' o similar).
    echo Puede iniciarlo desde 'Servicios' (services.msc) o con:
    echo   net start postgresql-x64-16
    echo.
    echo Presione cualquier tecla para continuar si ya lo inició manualmente...
    pause
)

:pg_service_ok
:skip_pg_version_check

:: ================================
:: Crear base de datos
:: ================================
echo.
echo 🛠️  Creando base de datos 'sggcorp' (si no existe)...
psql -U postgres -c "CREATE DATABASE sggcorp;" 2>nul
if %errorlevel% equ 0 (
    echo ✅ Base de datos 'sggcorp' creada.
) else (
    echo ℹ️  La base de datos ya existe o no se pudo crear automáticamente.
    echo Asegúrese de que exista una BD llamada 'sggcorp' en PostgreSQL.
)

:: ================================
:: Backend
:: ================================
echo.
if not exist "backend\" (
    echo ❌ Carpeta 'backend' no encontrada. Ejecute este script desde la raíz del proyecto.
    pause
    exit /b 1
)
cd backend

echo 📦 Instalando dependencias del backend...
call npm install

echo.
echo 🔐 Generando archivo .env...
if not exist ".env" (
    echo DATABASE_URL="postgresql://postgres:postgres@localhost:5432/sggcorp?schema=public" > .env
    echo JWT_SECRET=sggcorp-secret-2025 >> .env
    echo PORT=5000 >> .env
    echo ✅ Archivo .env creado con credenciales por defecto.
    echo Cambie la contraseña si su usuario PostgreSQL no es 'postgres' con pass 'postgres'.
) else (
    echo ℹ️  Archivo .env ya existe. No se sobrescribe.
)

echo.
echo 🧪 Ejecutando migraciones de Prisma...
npx prisma migrate dev --name init

echo.
echo ▶️ Iniciando servidor backend en http://localhost:5000...
start "" "http://localhost:5000"
call node server.js

cd ..

:: ================================
:: Frontend
:: ================================
echo.
if not exist "frontend\" (
    echo ❌ Carpeta 'frontend' no encontrada.
    pause
    exit /b 1
)
cd frontend

echo 📦 Instalando dependencias del frontend...
call npm install

echo.
echo ▶️ Iniciando aplicación frontend en http://localhost:5173...
start "" "http://localhost:5173"
call npm run dev

:: ================================
:: Final
:: ================================
echo.
echo 🎉 Instalación completada.
echo Backend: http://localhost:5000
echo Frontend: http://localhost:5173
pause
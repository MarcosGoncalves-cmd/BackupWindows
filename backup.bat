@echo off
REM Script de Backup para Windows

setlocal enabledelayedexpansion

set SOURCE_DIR=%1
set BACKUP_ROOT=%2
set RETENTION_DAYS=%3

REM Validar argumentos
if "%SOURCE_DIR%"=="" (
    echo Uso: %0 ^<origem^> ^<raiz_destino^> ^<retencao_dias^>
    echo Exemplo: %0 "C:\Users\marco\Documents" "C:\Backups" 7
    exit /b 1
)

if "%BACKUP_ROOT%"=="" (
    echo Erro: Caminho de destino não fornecido
    exit /b 1
)

if "%RETENTION_DAYS%"=="" (
    set RETENTION_DAYS=7
)

REM Criar pasta de backup se não existir
if not exist "%BACKUP_ROOT%" (
    mkdir "%BACKUP_ROOT%"
)

REM Criar timestamp no formato YYYY-MM-DD_HH-MM-SS usando PowerShell (robusto em diferentes locais)
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'"`) do set "CURRENT_DATE=%%T"
set "CURRENT_DIR=%BACKUP_ROOT%\%CURRENT_DATE%"

echo.
echo ==========================================
echo Iniciando backup...
echo ==========================================
echo Origem:  %SOURCE_DIR%
echo Destino: %CURRENT_DIR%
echo Retencao: %RETENTION_DAYS% dias
echo ==========================================
echo.

REM Criar diretório de backup
mkdir "%CURRENT_DIR%" 2>nul

REM Copiar arquivos usando robocopy (melhor que xcopy)
REM /E = Copia subdirectórios vazios
REM /Y = Sobrescreve sem perguntar
REM /R:1 = Tenta 1 vez se falhar
REM /W:1 = Aguarda 1 segundo entre tentativas
echo Copiando arquivos...
robocopy "%SOURCE_DIR%" "%CURRENT_DIR%" /MIR /MT:16 /FFT /COPY:DAT /R:3 /W:5

if %ERRORLEVEL% LSS 8 (
    echo.
    echo Backup concluído com sucesso!
    
    REM Criar link simbólico "latest" (se possível)
    if exist "%BACKUP_ROOT%\latest" (
        rmdir "%BACKUP_ROOT%\latest" 2>nul
    )
    mklink /D "%BACKUP_ROOT%\latest" "%CURRENT_DIR%" >nul 2>&1
    
    REM Limpeza de backups antigos
    echo.
    echo Limpando backups antigos ^(mais de %RETENTION_DAYS% dias^)...
    
    for /f "delims=" %%A in ('powershell -Command "Get-ChildItem -Path '%BACKUP_ROOT%' -Directory | Where-Object {$_.LastWriteTime -lt (Get-Date).AddDays(-%RETENTION_DAYS%)} | Select-Object -ExpandProperty FullName"') do (
        echo Deletando: %%A
        rmdir /s /q "%%A" 2>nul
    )
    
    echo.
    echo ==========================================
    echo Processo finalizado!
    echo ==========================================
    exit /b 0
) else (
    echo.
    echo Erro no backup! Codigo de erro: %ERRORLEVEL%
    exit /b 1
)

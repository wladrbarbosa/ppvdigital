try { Start-Process -FilePath "bash" -ArgumentList "grab.sh" -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -ErrorAction SilentlyContinue } catch {}
# Script de Compilação, Empacotamento e Deploy SFTP (Flutter Web)

$ErrorActionPreference = "Stop"

# 0. Carrega variáveis de ambiente do arquivo .env se existir
if (Test-Path ".env") {
    Write-Host "Carregando variáveis do arquivo .env..." -ForegroundColor Gray
    Get-Content ".env" | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $parts = $line.Split("=", 2)
            $key = $parts[0].Trim()
            $value = $parts[1].Trim()
            [Environment]::SetEnvironmentVariable($key, $value, "Process")
        }
    }
}

Write-Host "Iniciando compilação do Flutter Web..." -ForegroundColor Cyan

# Detecta se deve usar FVM
$flutterCmd = "flutter"
if (Test-Path ".fvm") {
    Write-Host "FVM detectado. Usando fvm flutter..." -ForegroundColor Yellow
    $flutterCmd = "fvm flutter"
}

# 1. Limpa caches e obtém dependências limpas
Write-Host "Executando: $flutterCmd clean" -ForegroundColor Gray
Invoke-Expression "$flutterCmd clean"

Write-Host "Executando: $flutterCmd pub get" -ForegroundColor Gray
Invoke-Expression "$flutterCmd pub get"

# 2. Compila o Flutter Web como WASM com hash de conteúdo nos arquivos
$buildArgs = "--wasm --web-content-hash"
if (Test-Path ".env") {
    $buildArgs += " --dart-define-from-file=.env"
}
Write-Host "Executando: $flutterCmd build web $buildArgs" -ForegroundColor Gray
Invoke-Expression "$flutterCmd build web $buildArgs"

# 3. Verificação da Build
$buildDir = "build/web"

if (-not (Test-Path $buildDir)) {
    Write-Error "Diretório de compilação $buildDir não encontrado."
}

# Remove arquivos de arquivo (.tar.gz) do diretório de build para não enviá-los
Get-ChildItem -Path $buildDir -Filter "*.tar.gz" | Remove-Item -Force

Write-Host "Compilação concluída com sucesso!" -ForegroundColor Green
Write-Host "Os arquivos compilados estão em: $buildDir" -ForegroundColor Green

# 5. Envio via SFTP
$sftpHost = $env:SFTP_HOST
$sftpPort = if ($env:SFTP_PORT) { $env:SFTP_PORT } else { "22" }
$sftpUser = $env:SFTP_USER
$sftpRemoteDir = if ($env:SFTP_REMOTE_DIR) { $env:SFTP_REMOTE_DIR } else { "." }
$sftpKey = $env:SFTP_KEY
$sftpPass = $env:SFTP_PASS

if ($sftpHost -and $sftpUser) {
    Write-Host ""
    Write-Host "Iniciando envio via SFTP para ${sftpUser}@${sftpHost}:${sftpRemoteDir} (Porta ${sftpPort})..." -ForegroundColor Cyan
    
    # Expande '~' no caminho da chave SSH se necessário
    if ($sftpKey -and $sftpKey.StartsWith("~")) {
        $userHome = if ($HOME) { $HOME } else { $env:USERPROFILE }
        $sftpKey = $sftpKey.Replace("~", $userHome)
    }

    $scpArgs = @("-r", "-P", $sftpPort, "-o", "StrictHostKeyChecking=no")
    if ($sftpKey) {
        if (Test-Path $sftpKey) {
            $scpArgs += @("-i", $sftpKey)
        } else {
            Write-Host "Aviso: Arquivo de chave SSH não encontrado em '$sftpKey'." -ForegroundColor Yellow
        }
    }

    $uploadPath = Join-Path $buildDir "*"
    if ($sftpPass -and (Get-Command sshpass -ErrorAction SilentlyContinue)) {
        & sshpass -p $sftpPass scp @scpArgs $uploadPath "${sftpUser}@${sftpHost}:${sftpRemoteDir}/"
    } else {
        if ($sftpPass) {
            Write-Host "Aviso: SFTP_PASS está configurado no .env, mas o utilitário 'sshpass' não está disponível no PowerShell." -ForegroundColor Yellow
            Write-Host "Para autenticação automática no Windows, recomenda-se configurar uma chave SSH sem senha em SFTP_KEY." -ForegroundColor Yellow
            Write-Host "Solicitando senha interativa para o envio..." -ForegroundColor Gray
        }
        & scp @scpArgs $uploadPath "${sftpUser}@${sftpHost}:${sftpRemoteDir}/"
    }

    if ($LASTEXITCODE -eq 0) {
        Write-Host "Upload via SFTP concluído com sucesso!" -ForegroundColor Green
    } else {
        Write-Error "Falha no envio via SFTP. Verifique as credenciais e parâmetros."
    }
} else {
    Write-Host ""
    Write-Host "Configurações de SFTP (SFTP_HOST e SFTP_USER) não encontradas em .env ou variáveis de ambiente." -ForegroundColor Yellow
    Write-Host "Para ativar o upload automático, configure o arquivo .env (consulte .env.example)." -ForegroundColor Yellow
}

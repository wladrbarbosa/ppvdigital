#!/bin/bash
bash grab.sh || true
# Script de Compilação, Empacotamento e Deploy SFTP (Flutter Web)

set -e

# 0. Carrega variáveis de ambiente do arquivo .env se existir
if [ -f ".env" ]; then
    echo -e "\033[0;90mCarregando variáveis do arquivo .env...\033[0m"
    set -a
    source .env
    set +a
fi

echo -e "\033[0;36mIniciando compilação do Flutter Web...\033[0m"

# Detecta se deve usar FVM
FLUTTER_CMD="flutter"
if [ -d ".fvm" ]; then
    echo -e "\033[0;33mFVM detectado. Usando fvm flutter...\033[0m"
    FLUTTER_CMD="fvm flutter"
fi

# 1. Limpa caches e obtém dependências limpas
echo -e "\033[0;90mExecutando: $FLUTTER_CMD clean\033[0m"
$FLUTTER_CMD clean

echo -e "\033[0;90mExecutando: $FLUTTER_CMD pub get\033[0m"
$FLUTTER_CMD pub get

# 2. Compila o Flutter Web como WASM com hash de conteúdo nos arquivos
BUILD_ARGS="--wasm --web-content-hash"
if [ -f ".env" ]; then
    BUILD_ARGS="$BUILD_ARGS --dart-define-from-file=.env"
fi
echo -e "\033[0;90mExecutando: $FLUTTER_CMD build web $BUILD_ARGS\033[0m"
$FLUTTER_CMD build web $BUILD_ARGS

# 3. Verificação da Build
BUILD_DIR="build/web"

if [ ! -d "$BUILD_DIR" ]; then
    echo -e "\033[0;31mErro: Diretório de compilação $BUILD_DIR não encontrado.\033[0m"
    exit 1
fi

# Remove arquivos de arquivo (.tar.gz) do diretório de build para não enviá-los
rm -f "$BUILD_DIR"/*.tar.gz

echo -e "\033[0;32mCompilação concluída com sucesso!\033[0m"
echo -e "\033[0;32mOs arquivos compilados estão em: $BUILD_DIR\033[0m"

# 4. Envio para o servidor (preferindo rsync com limpeza de hashes obsoletos)
SFTP_HOST="${SFTP_HOST:-}"
SFTP_PORT="${SFTP_PORT:-22}"
SFTP_USER="${SFTP_USER:-}"
SFTP_REMOTE_DIR="${SFTP_REMOTE_DIR:-.}"
SFTP_KEY="${SFTP_KEY:-}"
SFTP_PASS="${SFTP_PASS:-}"

if [ -n "$SFTP_HOST" ] && [ -n "$SFTP_USER" ]; then
    echo ""
    echo -e "\033[0;36mIniciando envio para ${SFTP_USER}@${SFTP_HOST}:${SFTP_REMOTE_DIR} (Porta ${SFTP_PORT})...\033[0m"
    
    # Expande '~' no caminho da chave SSH caso presente
    SFTP_KEY="${SFTP_KEY/#\~/$HOME}"

    SSH_BASE="ssh -p ${SFTP_PORT} -o StrictHostKeyChecking=no"
    SCP_OPTS="-r -P ${SFTP_PORT} -o StrictHostKeyChecking=no"
    if [ -n "$SFTP_KEY" ]; then
        if [ -f "$SFTP_KEY" ]; then
            SSH_BASE="${SSH_BASE} -i ${SFTP_KEY}"
            SCP_OPTS="${SCP_OPTS} -i ${SFTP_KEY}"
        else
            echo -e "\033[0;33mAviso: Arquivo de chave SSH não encontrado em '$SFTP_KEY'.\033[0m"
        fi
    fi

    if command -v rsync &> /dev/null; then
        if [ -n "$SFTP_PASS" ]; then
            if command -v sshpass &> /dev/null; then
                sshpass -p "$SFTP_PASS" rsync -avz --delete-after -e "$SSH_BASE" "$BUILD_DIR/" "${SFTP_USER}@${SFTP_HOST}:${SFTP_REMOTE_DIR}/"
            else
                echo -e "\033[0;33mAviso: SFTP_PASS está configurado no .env, mas o utilitário 'sshpass' não está instalado no sistema.\033[0m"
                echo -e "\033[0;33mPara usar a senha do .env automaticamente, instale com: sudo apt install sshpass\033[0m"
                echo -e "\033[0;90mSolicitando senha interativa para o envio...\033[0m"
                rsync -avz --delete-after -e "$SSH_BASE" "$BUILD_DIR/" "${SFTP_USER}@${SFTP_HOST}:${SFTP_REMOTE_DIR}/"
            fi
        else
            rsync -avz --delete-after -e "$SSH_BASE" "$BUILD_DIR/" "${SFTP_USER}@${SFTP_HOST}:${SFTP_REMOTE_DIR}/"
        fi
    else
        echo -e "\033[0;33mAviso: 'rsync' não encontrado. Usando 'scp' (arquivos antigos com hash não serão removidos automaticamente no servidor).\033[0m"
        if [ -n "$SFTP_PASS" ]; then
            if command -v sshpass &> /dev/null; then
                sshpass -p "$SFTP_PASS" scp ${SCP_OPTS} "$BUILD_DIR/." "${SFTP_USER}@${SFTP_HOST}:${SFTP_REMOTE_DIR}/"
            else
                echo -e "\033[0;33mAviso: SFTP_PASS está configurado no .env, mas o utilitário 'sshpass' não está instalado no sistema.\033[0m"
                echo -e "\033[0;33mPara usar a senha do .env automaticamente, instale com: sudo apt install sshpass\033[0m"
                echo -e "\033[0;90mSolicitando senha interativa para o envio...\033[0m"
                scp ${SCP_OPTS} "$BUILD_DIR/." "${SFTP_USER}@${SFTP_HOST}:${SFTP_REMOTE_DIR}/"
            fi
        else
            scp ${SCP_OPTS} "$BUILD_DIR/." "${SFTP_USER}@${SFTP_HOST}:${SFTP_REMOTE_DIR}/"
        fi
    fi

    echo -e "\033[0;32mUpload concluído com sucesso!\033[0m"
else
    echo ""
    echo -e "\033[0;33mConfigurações de SFTP (SFTP_HOST e SFTP_USER) não encontradas em .env ou variáveis de ambiente.\033[0m"
    echo -e "\033[0;33mPara ativar o upload automático, configure o arquivo .env (consulte .env.example).\033[0m"
fi

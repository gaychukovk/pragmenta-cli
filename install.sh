#!/bin/sh
# Pragmenta CLI installer for Linux & macOS (amd64 / arm64)
# Usage: curl -fsSL https://pragmenta.ai/install.sh | sh
set -eu

BASE_URL="${PRAGMENTA_DL_URL:-https://pragmenta.ai/dl/cli}"
MANIFEST_URL="${BASE_URL}/manifest.json"
VERSION="${PRAGMENTA_VERSION:-}"

info() { printf '\033[1;34m==>\033[0m %s\n' "$1"; }
err()  { printf '\033[1;31merror:\033[0m %s\n' "$1" >&2; exit 1; }

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || err "не найдена утилита '$1'"
}

need_cmd uname
if command -v curl >/dev/null 2>&1; then
  FETCH="curl -fsSL"
elif command -v wget >/dev/null 2>&1; then
  FETCH="wget -qO-"
else
  err "требуется curl или wget"
fi

OS_RAW="$(uname -s | tr '[:upper:]' '[:lower:]')"
case "$OS_RAW" in
  linux*)  OS="linux" ;;
  darwin*) OS="darwin" ;;
  *)       err "неподдерживаемая ОС: $OS_RAW (для Windows используйте install.ps1)" ;;
esac

ARCH_RAW="$(uname -m)"
case "$ARCH_RAW" in
  x86_64|amd64)   ARCH="amd64" ;;
  arm64|aarch64)  ARCH="arm64" ;;
  *)              err "неподдерживаемая архитектура: $ARCH_RAW" ;;
esac

TMP_DIR="$(mktemp -d 2>/dev/null || mktemp -d -t pragmenta-install)"
trap 'rm -rf "$TMP_DIR"' EXIT INT TERM

if [ -z "$VERSION" ]; then
  info "Определяю последнюю версию Pragmenta CLI..."
  MANIFEST="$($FETCH "$MANIFEST_URL")" || err "не удалось скачать $MANIFEST_URL"
  VERSION="$(printf '%s' "$MANIFEST" | sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
  [ -n "$VERSION" ] || err "не удалось прочитать версию из manifest.json"
fi
VERSION="${VERSION#v}"

BIN_NAME="pragmenta-${OS}-${ARCH}"
RELEASE_BASE="${BASE_URL}/v${VERSION}"
BIN_URL="${RELEASE_BASE}/${BIN_NAME}"
SUMS_URL="${RELEASE_BASE}/SHA256SUMS"

info "Скачиваю Pragmenta CLI v${VERSION} (${OS}/${ARCH})..."
$FETCH "$BIN_URL" > "${TMP_DIR}/${BIN_NAME}" || err "не удалось скачать ${BIN_URL}"
$FETCH "$SUMS_URL" > "${TMP_DIR}/SHA256SUMS" || err "не удалось скачать ${SUMS_URL}"

EXPECTED_SHA="$(awk -v f="$BIN_NAME" '$2 == f || $2 == ("*" f) { print $1; exit }' "${TMP_DIR}/SHA256SUMS")"
[ -n "$EXPECTED_SHA" ] || err "контрольная сумма для ${BIN_NAME} не найдена в SHA256SUMS"

if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL_SHA="$(sha256sum "${TMP_DIR}/${BIN_NAME}" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL_SHA="$(shasum -a 256 "${TMP_DIR}/${BIN_NAME}" | awk '{print $1}')"
else
  err "не найдена утилита sha256sum или shasum для проверки целостности"
fi

if [ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]; then
  err "SHA-256 не совпал! Ожидалось: ${EXPECTED_SHA}, получено: ${ACTUAL_SHA}"
fi
info "Контрольная сумма SHA-256 подтверждена."

INSTALL_DIR="${PRAGMENTA_INSTALL_DIR:-}"
if [ -z "$INSTALL_DIR" ]; then
  if [ "$(id -u)" -eq 0 ] || { [ -d "/usr/local/bin" ] && [ -w "/usr/local/bin" ]; }; then
    INSTALL_DIR="/usr/local/bin"
  elif [ -d "/opt/homebrew/bin" ] && [ -w "/opt/homebrew/bin" ]; then
    INSTALL_DIR="/opt/homebrew/bin"
  elif [ -d "${HOME}/.local/bin" ] || { [ ! -e "${HOME}/.local/bin" ] && [ ! -L "${HOME}/.local/bin" ]; }; then
    INSTALL_DIR="${HOME}/.local/bin"
  else
    INSTALL_DIR="${HOME}/.pragmenta/bin"
  fi
fi

if { [ -e "$INSTALL_DIR" ] || [ -L "$INSTALL_DIR" ]; } && [ ! -d "$INSTALL_DIR" ]; then
  err "${INSTALL_DIR} существует, но это файл или битая ссылка, а не папка. Удалите его или задайте PRAGMENTA_INSTALL_DIR."
fi
mkdir -p "$INSTALL_DIR"
TARGET="${INSTALL_DIR}/prg"
ALIAS_TARGET="${INSTALL_DIR}/pragmenta"
STAGE_TARGET="${TARGET}.tmp.$$"

# Atomic same-filesystem install: prevents ETXTBSY ("Text file busy") on Linux/VPS if prg daemon is running.
cp "${TMP_DIR}/${BIN_NAME}" "$STAGE_TARGET"
chmod 0755 "$STAGE_TARGET"
mv -f "$STAGE_TARGET" "$TARGET"
ln -sf "$TARGET" "$ALIAS_TARGET" 2>/dev/null || true

info "Установлено в ${TARGET} (алиас: ${ALIAS_TARGET})"
"$TARGET" version || true

case ":${PATH}:" in
  *":${INSTALL_DIR}:"*) ;;
  *)
    PATH_LINE="export PATH=\"${INSTALL_DIR}:\$PATH\" # Pragmenta CLI"
    UPDATED_RC=""
    for rc in "${HOME}/.zshrc" "${HOME}/.bashrc" "${HOME}/.profile"; do
      if [ -f "$rc" ] && [ -w "$rc" ]; then
        if ! grep -Fq "$INSTALL_DIR" "$rc" 2>/dev/null; then
          printf '\n%s\n' "$PATH_LINE" >> "$rc"
          UPDATED_RC="$rc"
        fi
        break
      fi
    done
    if [ -n "$UPDATED_RC" ]; then
      info "Добавлено в PATH в ${UPDATED_RC}. Для текущей вкладки терминала выполните:"
      printf '  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
    else
      printf '\nДобавьте в PATH (например в ~/.bashrc или ~/.zshrc):\n'
      printf '  export PATH="%s:$PATH"\n' "$INSTALL_DIR"
    fi
    ;;
esac

printf '\nСледующий шаг:\n  prg login\n\n'

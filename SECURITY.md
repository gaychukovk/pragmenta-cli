# Политика безопасности Pragmenta CLI / Security Policy

## Архитектура безопасности

Pragmenta CLI спроектирован по принципу минимальных привилегий и нулевой сетевой поверхности:

1. **Ноль открытых портов.** Демон не слушает сетевые интерфейсы (TCP/UDP). Связь с сервером поддерживается исключительно через исходящее TLS-соединение `wss://pragmenta.ai/api/chat-v2/vibe/devices/ws`. Локальный IPC между TUI и демоном работает через Unix-сокет с правами `0600` (Linux/macOS) или `127.0.0.1` с 192-битным одноразовым токеном (`0600`, Windows).
2. **Криптографическая привязка устройства (RFC 9449 DPoP P-256).** При выполнении `pragmenta login` на устройстве генерируется приватный ключ ECDSA P-256 (`0600`), который никогда не покидает машину. Каждый HTTP-запрос и WebSocket-upgrade подписывается компактным JWS `ES256` с уникальным `jti`, временем `iat` (±120 с), нормализованным `htu` и хэшем токена `ath`. Украденный токен без приватного ключа устройства бесполезен.
3. **Защита на стороне хоста (Defense-in-Depth).** Даже при получении RPC-запроса от сервера сам демон локально проверяет активный режим:
   - `read` — жёстко отклоняет все изменяющие файловые операции (`fs_write`, `fs_edit`, `fs_multi_edit`, `fs_delete`) и выполнение команд (`pty_exec`, `job_kill`).
   - `workspace` — вычисляет канонический путь через `EvalSymlinks` (включая несуществующие вложенные файлы) и блокирует любой выход за пределы `allowedRoots` / рабочего каталога.
4. **Маскирование секретов.** Потоковый вывод `pty_exec`, результаты `fs_grep` и сообщения об ошибках проходят локальный фильтр, вырезающий приватные ключи PEM, токены `PragDevice`, `Bearer`, `sk-*`, `ghp_*`, `AIza*`, `AKIA*` и пароли в конфигах.
5. **Мгновенный отзыв.** При удалении устройства в веб-интерфейсе или приложении iOS сервер отправляет кадр `revoke`, немедленно разрывает WSS-соединение, а демон очищает локальные ключи и завершает работу.

---

## Проверка подписи релизов (Ed25519)

Все официальные бинарные релизы Pragmenta CLI публикуются вместе с файлом контрольных сумм `SHA256SUMS` и его криптографической подписью `SHA256SUMS.sig` (алгоритм **Ed25519**, кодировка Base64).

### Официальный открытый ключ Ed25519

```text
Key ID (prefix): cb7df1d20f5eff1c
Ed25519 PubKey (hex): cb7df1d20f5eff1c0965fe0ab38e10c8d4720fb9afbbebd2c19cf550e4e5f375
```

Этот же ключ встроен внутрь каждого подписанного бинарника (проверяется командой `pragmenta version --json` -> поле `signingKeyId` и `pragmenta doctor`).

### Автоматическая проверка при обновлении

Команда `pragmenta update` автоматически выполняет полную цепочку проверки:
1. Скачивает `manifest.json`, `SHA256SUMS` и `SHA256SUMS.sig`.
2. Проверяет Ed25519-подпись `SHA256SUMS.sig` против встроенного открытого ключа.
3. Проверяет совпадение SHA-256 между `manifest.json` и подписанным `SHA256SUMS`.
4. Проверяет SHA-256 скачанного бинарного файла и только после этого выполняет атомарную замену.

### Ручная проверка (Linux / macOS)

```sh
VER="1.0.0"
curl -fsSLO "https://pragmenta.ai/dl/cli/v${VER}/SHA256SUMS"
curl -fsSLO "https://pragmenta.ai/dl/cli/v${VER}/SHA256SUMS.sig"
curl -fsSLO "https://pragmenta.ai/dl/cli/v${VER}/pragmenta-linux-amd64"

# Проверка SHA-256 бинарника:
grep pragmenta-linux-amd64 SHA256SUMS | sha256sum -c -

# Проверка Ed25519 подписи через Python (cryptography):
python3 - <<'PY'
import base64
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey
pub = Ed25519PublicKey.from_public_bytes(bytes.fromhex(
    "cb7df1d20f5eff1c0965fe0ab38e10c8d4720fb9afbbebd2c19cf550e4e5f375"
))
pub.verify(
    base64.b64decode(open("SHA256SUMS.sig").read().strip()),
    open("SHA256SUMS", "rb").read(),
)
print("OK: Ed25519 signature valid")
PY
```

---

## Сообщить об уязвимости / Responsible Disclosure

Если вы обнаружили проблему безопасности в Pragmenta CLI, демоне или протоколе Remote Control:

- **Не публикуйте** детали уязвимости в открытых issues до выхода исправления.
- Отправьте описание, шаги воспроизведения и затронутую версию (`pragmenta version --json`) на **security@pragmenta.ai**.
- Мы подтверждаем получение отчёта в течение 24 часов и координируем выпуск подписанного исправления.

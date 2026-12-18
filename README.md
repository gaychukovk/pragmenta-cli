<div align="center">

<img src="https://pragmenta.ai/assets/pragmenta-wordmark.svg" alt="Pragmenta" height="34" />

# Pragmenta CLI (`prg`)

**Терминальный AI-агент, фоновый демон и Remote Control с iPhone и Web.**  
*Cross-platform terminal agent & encrypted Remote Control daemon for Pragmenta.*

[![Release](https://img.shields.io/badge/release-v1.3.1-026efd?style=flat-square)](https://pragmenta.ai/dl/cli/manifest.json)
[![Platforms](https://img.shields.io/badge/platforms-Linux%20%7C%20macOS%20%7C%20Windows-009dfd?style=flat-square)](#установка--installation)
[![Auth](https://img.shields.io/badge/auth-RFC%209449%20DPoP%20P--256-16a34a?style=flat-square)](SECURITY.md)
[![Signing](https://img.shields.io/badge/releases-Ed25519%20signed-0ea5e9?style=flat-square)](SECURITY.md)

[Сайт](https://pragmenta.ai) · [Документация](https://pragmenta.ai/docs) · [Безопасность](SECURITY.md) · [Manifest](https://pragmenta.ai/dl/cli/manifest.json)

<br />

<img src="https://pragmenta.ai/docs/img/cli-tui.webp" alt="Pragmenta CLI (prg) interactive terminal with diff and live approval" width="840" />

</div>

---

## Что это

**Pragmenta CLI (`prg`)**: один статический бинарник без внешних зависимостей (Go, `CGO_ENABLED=0`) для Linux, macOS и Windows (`amd64` / `arm64`). Работает из России без VPN, через VPN и с зарубежных серверов.

Он решает две задачи:
1. **Интерактивный терминал (`prg`) и скриптовый режим (`prg -p`)**: поле ввода чата с автодополнением slash-команд, потоковый вывод, цветные diff-карточки, деревья workflow и подтверждение опасных команд прямо в консоли.
2. **Remote Control (`prg daemon`)**: исходящий TLS WebSocket туннель без единого открытого порта на вашей машине. Вы можете начать задачу на ноутбуке или VPS и продолжить её с iPhone или из браузера `https://pragmenta.ai/c/<threadId>` в реальном времени.

> **English summary:** Single static binary for Linux, macOS, and Windows (`amd64` / `arm64`) providing an interactive TUI, scriptable `-p` headless mode, and an outbound-only WSS Remote Control daemon bound to your machine with P-256 ES256 DPoP (RFC 9449) and Ed25519-signed self-updates.

---

## Установка / Installation

### Linux & macOS

```sh
curl -fsSL https://pragmenta.ai/install.sh | sh
```

### Windows (PowerShell)

```powershell
irm https://pragmenta.ai/install.ps1 | iex
```

### Homebrew (macOS & Linux)

```sh
brew tap gaychukovk/pragmenta-cli https://github.com/gaychukovk/pragmenta-cli
brew install pragmenta
```

После установки основная команда: `prg` (алиас `pragmenta` создаётся автоматически). Привяжите устройство по ссылке, коду `PRAG-XXXX` или QR-коду:

```sh
prg login
prg
```

---

## Ключевые возможности

- **Один бинарник, 0 зависимостей**: запускается на голом Debian/Ubuntu/Alpine VPS, macOS Apple Silicon/Intel и Windows 10/11 без Node.js, Python и Docker.
- **Трёхсторонняя живая синхронизация (`CLI <-> Web <-> iOS`)**: модель, режим размышлений (`fast`/`high`/`max`), права доступа (`read`/`workspace`/`full`), рабочая папка, новые чаты, сообщения и вложения (`[Image: ...]` / `[File: ...]` со ссылками) синхронизируются в обе стороны в реальном времени.
- **Очередь сообщений и «Отправить сейчас»**: пока агент работает, новые сообщения встают в очередь по `Enter`, уходят сами после завершения хода или отправляются немедленно в текущую работу по `Tab`, `Ctrl+Y`, `/now` или из меню `/queue` (`↑` возвращает черновик из очереди).
- **Устойчивый туннель и офлайн-защита**: двусторонний heartbeat каждые 15 секунд, TLS-level Happy Eyeballs по RU/EU-краям, кэш идемпотентности `callId` и автоматическая блокировка отправки на Web/iOS, если привязанное устройство ушло в офлайн.
- **Нативные системные службы**: `systemd` (system/user) на Linux, `launchd` на macOS, Windows Service SCM на Windows. Закрытие терминала (`Ctrl+C` / `Cmd+Q`) не разрывает связь.
- **Криптографическое самообновление**: мгновенное уведомление о новой версии прямо в терминале (из `/cli/bootstrap` + перепроверка каждые 10 минут); `prg update` / `/update` проверяет Ed25519 подпись `SHA256SUMS.sig` и SHA-256 бинарника перед атомарной заменой и перезапуском демона.

---

## Безопасность и модель прав

| Механизм | Реализация |
|---|---|
| Привязка к устройству | RFC 9449 **DPoP** на ключе ECDSA **P-256** (`ES256`, raw 64-byte `r\|\|s`), `jkt` (RFC 7638) + `ath` SHA-256 |
| Сетевая поверхность | **0 открытых портов**: только исходящий `wss://pragmenta.ai/...` по TLS |
| Режим `read` | Только чтение файлов и просмотр папок (запись, `mkdir` и `pty_exec` заблокированы на хосте; если заданы `allowedRoots`, просмотр ограничен ими, иначе доступна вся ФС пользователя ОС) |
| Режим `workspace` | Чтение, правки, команды и браузер папок строго внутри папки запуска / `allowedRoots` (каноническая проверка `EvalSymlinks`, защита от выхода через `..` и симлинки) |
| Режим `full` | Полный доступ ко всей файловой системе и службам от имени пользователя ОС (на VPS от `root` весь сервер, на Mac вся домашняя папка) с резервными копиями `.bak` и журналом аудита |
| Редактирование логов | Автоматическое маскирование токенов (`sk-`, `ghp_`, `Bearer`, `PragDevice`, `PRIVATE KEY`) |
| Подпись релизов | **Ed25519** подпись `SHA256SUMS.sig`, проверяемая при каждом `prg update` |

Подробная инструкция по ручной проверке бинарников и политике раскрытия уязвимостей приведена в [SECURITY.md](SECURITY.md).

---

## Команды

| Команда | Назначение |
|---|---|
| `prg` | Интерактивный Bubble Tea TUI в текущем каталоге с автоподключением туннеля |
| `prg --resume [поиск]` (`-r`) | Интерактивный список предыдущих чатов с живым поиском и выбором стрелками |
| `prg login [--name ...] [--mode read\|workspace\|full]` | Привязка устройства через QR-код / `PRAG-XXXX` и установка демона |
| `prg -p "<запрос>" [--json] [--model ...] [--thread <id>]` | Неинтерактивный режим для скриптов и CI (чистый текст или NDJSON) |
| `prg remote` | Статус Remote Control, QR-код и прямая ссылка `https://pragmenta.ai/c/<id>` |
| `prg usage [--json]` | Шкалы 5-часовой и недельной квоты аккаунта со временем сброса по МСК |
| `prg daemon install\|uninstall\|start\|stop\|status\|logs\|run` | Управление фоновой службой (`systemd` / `launchd` / Windows Service) |
| `prg status [--json]` | Состояние авторизации, демона, туннеля и квоты аккаунта |
| `prg doctor [--json]` | Диагностика сети, TLS/WSS, DPoP ключа, PTY, git, RAM/диска и графики терминала |
| `prg logs [-n 60]` | Показать последние строки диагностических журналов `cli.log` и `daemon.log` |
| `prg update [--check]` | Самообновление с проверкой Ed25519 подписи и SHA-256 |
| `prg version [--json]` | Информация о сборке и ID ключа подписи |
| `prg logout` | Остановка демона и удаление локальных ключей и токена |
| `prg uninstall --yes` | Полное удаление службы, конфигурации и бинарника |

### Slash-команды и клавиши внутри TUI

- Интерактивные списки со стрелками (`Esc`/`Backspace` или `← Назад`): `/model` · `/effort` (`fast`/`high`/`max`) · `/mode` (`read`/`workspace`/`full`) · `/resume` (`/chats`) · `/folder` · `/queue`
- Остальные команды: `/now [текст]` · `/usage` (`/limits`) · `/remote` · `/workflow` · `/update` · `/cloud` · `/clear` · `/disconnect` · `/help` · `/exit`
- Удобства ввода: авторасширение поля (1..4 строки), автосворачивание больших вставок `[Pasted text #1 +N lines]`, бейджи вложений `[Image: ...]` и `[File: ...]` со ссылками, очередь сообщений во время работы (`Enter` в очередь, `Tab`/`Ctrl+Y`/`/now` отправить сейчас, `↑` вернуть из очереди, `Ctrl+X` убрать), `@файл`, `Shift+Tab` (права), `Ctrl+T` (`workflow`), `Ctrl+O` (детали), возврат черновика после `Ctrl+C` и автоматическое уведомление о новых версиях (`PRAGMENTA_NO_UPDATE_CHECK=1` для отключения).

---

## Архитектура

```text
  iPhone / Web (https://pragmenta.ai/c/<threadId>)
                       │
                       ▼  HTTPS / SSE
              Pragmenta Cloud API
                       ▲
                       │  Outbound TLS WSS (0 open ports)
                       │  Auth: PragDevice + RFC 9449 ES256 DPoP
                       │
      ┌────────────────┴────────────────┐
      │   prg daemon (background)       │  ◄── local Unix socket / loopback IPC
      │   • Heartbeat 15s + idempotency │                  │
      │   • Local read/workspace guard  │         prg TUI / -p CLI
      │   • PTY / fs_* / grep / glob    │
      └─────────────────────────────────┘
```

---

## Лицензия / Binary Distribution Notice

Этот репозиторий предназначен для публичного распространения подписанных бинарных релизов, установщиков (`install.sh`, `install.ps1`) и Homebrew-формулы (`Formula/pragmenta.rb`) для **Pragmenta CLI**.

Pragmenta CLI распространяется как проприетарное ПО с закрытым исходным кодом (All Rights Reserved, © Pragmenta). Использование бинарных файлов регулируется условиями использования на [https://pragmenta.ai](https://pragmenta.ai). Документация и справочник API доступны на [https://pragmenta.ai/docs](https://pragmenta.ai/docs).

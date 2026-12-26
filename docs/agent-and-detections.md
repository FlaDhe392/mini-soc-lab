# Настройка агента, интеграции и детектов

Эта инструкция предполагает, что Wazuh stack уже запущен, dashboard доступен по `https://127.0.0.1:8443`, а команды выполняются в Ubuntu VM.

## 1. Установить и подключить Wazuh agent

1. В dashboard открой **Deploy new agent**.
2. Выбери **Linux → DEB amd64**.
3. В качестве адреса manager выбери предложенный dashboard адрес, который доступен из Ubuntu VM. Агент и manager находятся на одной VM; Windows адрес `127.0.0.1` здесь не означает Ubuntu loopback.
4. Сгенерируй краткоживущий enrollment token и задай агенту имя `soc-lab-agent`.
5. Выполни команды установки, сгенерированные dashboard, в терминале Ubuntu от пользователя с `sudo`.
6. Проверь `sudo systemctl status wazuh-agent --no-pager` и статус агента в dashboard.


## 2. Настроить сбор учебных журналов

Из корня проекта в Ubuntu выполни:

```bash
bash scripts/configure-agent-logs.sh
```

Скрипт настраивает чтение `/var/log/mini-soc-lab/ssh-failures.log` и `/var/log/mini-soc-lab/sudo-review.log`. Он не должен очищать существующие учебные записи при повторном запуске.

## 3. Создать интеграцию и правила

В Ruleset Management выбери пространство **Draft**.

1. Создай integration `mini-soc-auth` с категорией **System Activity**.
2. В **Detection → Rules → Actions → Create** выбери **YAML Editor** и integration `mini-soc-auth`.
3. Создай правило, вставив содержимое `detections/ssh-authentication-failure.yml`.
4. Аналогично создай правило из `detections/sudo-sensitive-file-access.yml`.

Правило SSH отмечает отдельную неудачную аутентификацию. Оно не считает порог или число событий самостоятельно; несколько попыток аналитик связывает по времени и источнику.

## 4. Продвинуть правила в Custom

В **Ruleset Management → Overview** используй **Space actions → Promote**:

1. В Draft продвинь изменения в Test.
2. Проверь, что нужная integration и оба правила появились в Test.
3. В Test снова выбери **Space actions → Promote**, чтобы перенести изменения в Custom.

Продвижение переносит все ожидающие изменения текущего пространства, поэтому перед подтверждением проверь список.

## 5. Создать detectors

В **Ruleset Management → Detection → Detectors → Create detector** создай два отдельных detector:

| Поле | SSH detector | Sudo detector |
| --- | --- | --- |
| Name | `SOC Lab SSH Authentication Failures` | `SOC Lab Sudo Sensitive File Access` |
| Data source | `wazuh-events-v5-system-activity` | `wazuh-events-v5-system-activity` |
| Space | `Custom` | `Custom` |
| Integration | `mini-soc-auth` | `mini-soc-auth` |
| Schedule | Every 1 minute | Every 1 minute |
| Active rule | `SOC Lab - SSH Authentication Failure` | `SOC Lab - Sudo Sensitive File Access` |

После создания убедись, что оба detector активны и каждый использует только предназначенное ему правило.

## 6. Повторить сценарий и найти событие

В Ubuntu из корня проекта запускай по одному сценарию:

```bash
bash scripts/replay-scenario.sh ssh-failures
bash scripts/replay-scenario.sh sudo-review
```

В Wazuh открой **Threat Hunting → Findings**, выбери период, включающий событие, и обнови результаты. Для поиска события по исходному журналу используй DQL:

```text
wazuh.protocol.location: "/var/log/mini-soc-lab/ssh-failures.log"
```

или:

```text
wazuh.protocol.location: "/var/log/mini-soc-lab/sudo-review.log"
```

Раскрой документ и проверь `event.original`, `event.action`, `process.command_line`, `user.name` и `wazuh.rule.title`. Поле `event.original` можно читать в деталях события, но оно не индексируется для поиска.


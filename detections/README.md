# Правила обнаружения

В Wazuh 5 пользовательские детекты задаются в Sigma YAML и управляются через Ruleset Management. Detector запускает выбранные правила по данным integration и создаёт Findings при совпадении.

## Реализованные правила

| Файл | Заголовок | Что совпадает | Ограничение |
| --- | --- | --- | --- |
| [ssh-authentication-failure.yml](ssh-authentication-failure.yml) | `SOC Lab - SSH Authentication Failure` | Отдельное событие `event.action: authentication-failure` из `system-auth` | Не считает порог; серию аналитик связывает по времени и `source.ip` |
| [sudo-sensitive-file-access.yml](sudo-sensitive-file-access.yml) | `SOC Lab - Sudo Sensitive File Access` | `event.action: sudo` и точное значение `process.command_line: /usr/bin/cat /etc/shadow` | Ловит именно команду из fixture, а не все варианты чтения защищённых файлов |

Обе записи относятся к категории `system-activity` и используются в integration `mini-soc-auth`. Правила проверены в пространстве Custom через отдельные Wazuh detectors.

## Важные поля

- SSH: `event.action`, `wazuh.integration.name`; дополнительные поля для ручной корреляции — `source.ip` и `user.name`.
- Sudo: `event.action`, `process.command_line`; для контекста — `user.name` и `process.working_directory`.
- Исходная запись хранится в `event.original`, но это поле не индексируется для поиска. Ищи по индексируемым полям, например `wazuh.protocol.location`, затем открывай детали документа.

## Ложные срабатывания и границы

- Ошибка SSH может быть опечаткой пользователя; несколько отказов сами по себе не доказывают атаку.
- Чтение `/etc/shadow` администратором может быть разрешённой работой; проверь заявку и контекст.
- Эти fixtures синтетические и не исполняют команд из sudo-записи.

Для настройки integration, продвижения правил и создания detectors см. [настройку агента и детектов](../docs/agent-and-detections.md).

## Официальная документация

- [Custom detection rules and Sigma](https://documentation.wazuh.com/current/user-manual/ruleset/rules/custom.html)
- [Detectors](https://documentation.wazuh.com/current/user-manual/data-analysis/detectors.html)
- [Collecting logs from a file](https://documentation.wazuh.com/current/user-manual/capabilities/log-data-collection/configuring-log-collection/monitoring-log-files.html)

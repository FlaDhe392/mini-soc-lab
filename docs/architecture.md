# Архитектура Mini SOC Lab

## Поток событий

```mermaid
flowchart LR
    Host[Windows host] -->|VirtualBox NAT, localhost:8443| UI[Wazuh Dashboard]
    VM[Ubuntu Server VM] --> Agent[Wazuh agent]
    VM --> Stack[Docker Compose: Wazuh manager, indexer, dashboard]
    Fixtures[Синтетические sample-logs] --> Replay[replay-scenario.sh]
    Replay --> Files[/var/log/mini-soc-lab/]
    Files --> Agent
    Agent --> Stack
    Stack --> Detectors[Wazuh detectors]
    Detectors --> Findings[Threat Hunting Findings]
```

Wazuh agent работает в Ubuntu VM. Он читает два файла из `/var/log/mini-soc-lab/` и передаёт события локальному Wazuh manager. Wazuh нормализует их; detectors применяют Sigma-правила интеграции `mini-soc-auth` и создают Findings.

VirtualBox NAT перенаправляет с хоста только `127.0.0.1:8443` на гостевой порт `443` панели. Для связи агента с manager отдельное правило NAT не требуется: оба компонента работают на одной VM. Не открывай порты Wazuh наружу.

## Компоненты

| Компонент | Назначение |
| --- | --- |
| Windows и VirtualBox | Локальный хост и виртуальная машина |
| Ubuntu Server 26.04 LTS | Docker host и место работы Wazuh agent |
| Wazuh Docker stack `v5.0.0` | Manager, indexer и dashboard |
| `sample-logs/` | Синтетические auth-события |
| Wazuh agent | Читает учебные журналы и передаёт события manager |
| Sigma rules и detectors | Отмечают события и создают Findings |

## Ресурсы VM

- 4 виртуальных CPU;
- 8 GB RAM;
- динамический диск 80 GB.

Это целевые значения для данного стенда. Учитывай также память и свободное место на хосте.

## Локальные данные

Скрипт `setup-wazuh.sh` загружает официальный `wazuh/wazuh-docker` с tag `v5.0.0` в `.lab-runtime/`. Там же остаются локальные сертификаты, контейнерные данные и сгенерированные учётные данные. Эти файлы не входят в репозиторий.

## Границы MVP

- Все строки в `sample-logs/` синтетические; команды из них не исполняются.
- Стенд не принимает реальные события из Windows и не подключается к внешним источникам логов.
- Kali VM и инструменты для генерации атак не нужны.
- Репозиторий содержит исходные учебные материалы и скрипты, но не образ VM и не данные контейнеров.

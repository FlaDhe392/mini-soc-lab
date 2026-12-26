# Подготовка Ubuntu VM и установка Docker

Делай шаги по порядку. Параметры VM задаются в окнах VirtualBox, команды — в терминале Ubuntu.

## 1. Создать виртуальную машину

В мастере VirtualBox укажи:

- **Имя VM:** `SOC_Lab_Ubuntu`.
- **ISO:** актуальный Ubuntu Server 26.04 LTS с [официальной страницы загрузки Ubuntu](https://ubuntu.com/download/server).
- **Тип ОС:** Linux → Ubuntu. Если в списке нет Ubuntu 26.04, выбери `Ubuntu 24.04 LTS (64-bit)`: это только профиль VirtualBox, установленную систему определяет ISO.
- **Unattended Installation:** отключи, если VirtualBox предлагает автоматическую установку.
- **Память:** 8192 MB; **CPU:** 4.
- **Диск:** 80 GB, динамический (не выделять всё место сразу).
- **Сеть:** NAT.

## 2. Добавить локальное правило NAT

До первого запуска открой **Settings → Network → Adapter 1 → Attached to: NAT → Advanced → Port Forwarding** и добавь:

| Поле | Значение |
| --- | --- |
| Name | `wazuh-dashboard` |
| Protocol | TCP |
| Host IP | `127.0.0.1` |
| Host Port | `8443` |
| Guest IP | оставить пустым |
| Guest Port | `443` |

Это правило открывает dashboard только на локальном хосте. Не добавляй NAT-правила для других портов Wazuh.

## 3. Установить Ubuntu Server

1. Выбери язык и клавиатуру.
2. Оставь сеть на DHCP, если VirtualBox уже выдал VM адрес.
3. Выбери обычную установку Ubuntu Server.
4. Для хранения выбери виртуальный диск VM на 80 GB. Убедись, что это диск VirtualBox, а не физический диск Windows.
5. Создай обычного пользователя с правом `sudo`. Используй собственный локальный пароль и не записывай его в файлы проекта.
6. Ubuntu Pro можно пропустить. Устанавливать SSH Server для этой лаборатории не требуется.
7. Заверши установку и перезагрузи VM. Если установщик попросит убрать ISO, выбери **Devices → Optical Drives → Remove disk from virtual drive**.

После перезагрузки войди под созданным пользователем.

## 4. Установить Git, curl и Docker

Выполни команды по очереди:

```bash
sudo apt update
sudo apt install -y git curl ca-certificates
```

Добавь официальный apt-репозиторий Docker для Ubuntu 26.04 (`resolute`):

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<'EOF'
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: resolute
Components: stable
Architectures: amd64
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

Проверь установку:

```bash
sudo systemctl enable --now docker
sudo systemctl status docker --no-pager
sudo docker run hello-world
sudo docker compose version
```

Для этой лаборатории запускай Docker-команды с `sudo`. Добавлять пользователя в группу `docker` не нужно.

## 5. Получить проект и запустить Wazuh

После установки Git проще всего клонировать проект прямо в Ubuntu VM:

```bash
git clone https://github.com/FlaDhe392/mini-soc-lab.git
cd mini-soc-lab
```

Если скачал ZIP на Windows, распакуй его и перенеси каталог в Ubuntu через настроенную VirtualBox Shared Folder. Не клонируй и не распаковывай проект внутрь `.lab-runtime/`.

Из корня проекта в Ubuntu VM запусти Wazuh:

```bash
bash scripts/setup-wazuh.sh
bash scripts/start-lab.sh
bash scripts/status-lab.sh
```

Первый запуск скачивает Wazuh Docker stack `v5.0.0`, образы, сертификаты и генерирует локальные учётные данные. Это может занять несколько минут. Открой dashboard с Windows по адресу:

```text
https://127.0.0.1:8443
```

Браузер может предупредить о локальном сертификате. Учётные данные хранятся на VM в `.lab-runtime/wazuh-docker/single-node/config/credentials/indexer.env`. Файл не добавляй в Git, не отправляй и не показывай на скриншотах.

Для настройки агента и детектов продолжи по [отдельной инструкции](agent-and-detections.md).

## Остановка и диагностика

Из корня проекта:

```bash
bash scripts/status-lab.sh
bash scripts/stop-lab.sh
```

Обычная остановка сохраняет данные контейнеров. Если контейнеры не становятся `healthy`, сначала проверь свободное место внутри VM и доступ в Интернет. Для локального просмотра журналов контейнеров используй `sudo docker compose logs` из `.lab-runtime/wazuh-docker/single-node`; не публикуй вывод, если в нём есть чувствительные значения.

Скрипт `setup-wazuh.sh` выставляет `vm.max_map_count=262144`, требуемое Wazuh Indexer.

## Официальные инструкции

- [Ubuntu Server downloads](https://ubuntu.com/download/server)
- [Wazuh Docker deployment](https://documentation.wazuh.com/current/deployment-options/docker/wazuh-container.html)
- [Docker Engine: Install on Ubuntu](https://docs.docker.com/engine/install/ubuntu/)

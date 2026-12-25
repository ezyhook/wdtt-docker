# WDTT server (docker)

    cp .env.example .env      # при желании заполнить VK_HASH, пароль и т.п.
    docker compose up -d --build
    docker compose logs | head  # здесь будет готовая ссылка wdtt://

Открыть на сервере входящий UDP 56000. Данные (ключи, пароли) в ./data.

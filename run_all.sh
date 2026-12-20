#!/bin/bash

echo "🚀 Subindo o Web-Server em segundo plano na porta 8080..."
# Derruba se já tiver algum rodando, para garantir que comece limpo
docker compose down
# Sobe o web-server (definido no docker-compose.yml) em segundo plano (-d)
docker compose up -d

echo "📱 Iniciando a compilação para o celular conectado via USB..."
echo "OBS: O sistema de Hot Reload Automático foi ativado! Basta salvar o arquivo (Ctrl+S) no seu editor e a mágica acontece."
docker compose run --rm mobile bash -c "adb devices && python3 /app/watcher.py & flutter run"

echo "🛑 Encerrando também a versão Web..."
docker compose down

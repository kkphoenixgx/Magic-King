#!/bin/bash

echo "🧹 Iniciando a limpeza do ambiente Docker e Flutter..."
echo "--------------------------------------------------------"

# 1. Limpar a pasta de build do Flutter (pode ocupar vários GBs com o tempo)
echo "📦 Limpando cache de build do Flutter..."
docker compose run --rm --entrypoint bash flutter_dev -c "flutter clean"

# 2. Derrubar o container do projeto e remover redes/volumes atrelados a ele
echo "🛑 Derrubando containers do projeto..."
docker compose down -v --remove-orphans

# 3. Remover todos os containers parados (resíduos de testes)
echo "🗑️  Removendo todos os containers parados do sistema..."
docker container prune -f

# 4. Remover imagens 'penduradas' (sem nome/tag, lixos de build)
echo "🗑️  Removendo lixos de build (dangling images)..."
docker image prune -f

echo "--------------------------------------------------------"
echo "✅ Limpeza concluída!"
echo "🚀 OBS: A imagem principal do Flutter (1.5GB) FOI MANTIDA de propósito."
echo "   Isso garante que da próxima vez que você for codar, ele não vai demorar"
echo "   10 minutos baixando tudo de novo. Subir o ambiente será instantâneo!"

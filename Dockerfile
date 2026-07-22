# Usa uma imagem oficial e otimizada do Flutter
FROM ghcr.io/cirruslabs/flutter:stable

# Define a pasta onde seu código vai ficar dentro do container
WORKDIR /app

# (Opcional) Aceita as licenças do SDK do Android se o Flutter reclamar
RUN yes | flutter doctor --android-licenses || true

# Previne o aviso de "dubious ownership" do Git causado por mapeamento de volumes (host vs container)
RUN git config --global --add safe.directory /app

# Ativa o suporte web para você testar no navegador (já que é o jeito mais fácil via Docker)
RUN flutter config --enable-web

# Abre a porta 8080 para o host conseguir acessar o preview do web-server
EXPOSE 8080

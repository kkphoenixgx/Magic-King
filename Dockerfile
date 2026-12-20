# Usa a imagem oficial e otimizada do Flutter (já inclui Dart e Android SDK)
FROM ghcr.io/cirruslabs/flutter:stable

# Define a pasta onde o código do projeto será montado
WORKDIR /app

# Aceita as licenças do SDK do Android
RUN yes | flutter doctor --android-licenses || true

# Previne o aviso de "dubious ownership" do Git entre host e container
RUN git config --global --add safe.directory /app

# Ativa o suporte web caso queira testar no navegador
RUN flutter config --enable-web

# Garante que o adb esteja acessível no PATH para conectar ao emulador
ENV PATH="/opt/android-sdk-linux/platform-tools:${PATH}"

EXPOSE 8080

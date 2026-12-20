import os
import time
import subprocess

WATCH_DIR_LIB = '/app/lib'
WATCH_DIR_ASSETS = '/app/assets'
PUBSPEC_PATH = '/app/pubspec.yaml'

def get_latest_mtime(path, extensions=None):
    if not os.path.exists(path):
        return 0
    if os.path.isfile(path):
        return os.path.getmtime(path)
        
    latest = 0
    for root, _, files in os.walk(path):
        for file in files:
            if extensions is None or any(file.endswith(ext) for ext in extensions):
                try:
                    mtime = os.path.getmtime(os.path.join(root, file))
                    if mtime > latest:
                        latest = mtime
                except Exception:
                    pass
    return latest

print("👀 [Magia do Watcher] Vigiando código (.dart), assets e pubspec.yaml...")

last_mtime_lib = get_latest_mtime(WATCH_DIR_LIB, ['.dart'])
last_mtime_assets = max(get_latest_mtime(WATCH_DIR_ASSETS), get_latest_mtime(PUBSPEC_PATH))

while True:
    time.sleep(1)
    
    current_mtime_lib = get_latest_mtime(WATCH_DIR_LIB, ['.dart'])
    current_mtime_assets = max(get_latest_mtime(WATCH_DIR_ASSETS), get_latest_mtime(PUBSPEC_PATH))
    
    # Se mudar uma imagem ou o pubspec, fazemos COLD RESTART (SIGKILL)
    if current_mtime_assets > last_mtime_assets:
        print("\n🚀 [Magia do Cold Restart] Assets ou pubspec.yaml alterados! Reiniciando a aplicação inteira (Cold Start)...")
        subprocess.run(['pkill', '-SIGKILL', '-f', 'flutter_tools.snapshot'])
        last_mtime_assets = current_mtime_assets
        # Também atualiza o lib para não disparar dois reload seguidos
        last_mtime_lib = current_mtime_lib 
        
    # Se mudar apenas o código Dart, fazemos HOT RELOAD rápido (SIGUSR1)
    elif current_mtime_lib > last_mtime_lib:
        print("\n🔄 [Magia do Hot Reload] Código salvo! Disparando atualização...")
        subprocess.run(['pkill', '-SIGUSR1', '-f', 'flutter_tools.snapshot'])
        last_mtime_lib = current_mtime_lib

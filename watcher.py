import os
import time
import subprocess

WATCH_DIR = '/app/lib'

def get_latest_mtime(path):
    latest = 0
    for root, _, files in os.walk(path):
        for file in files:
            if file.endswith('.dart'):
                try:
                    mtime = os.path.getmtime(os.path.join(root, file))
                    if mtime > latest:
                        latest = mtime
                except Exception:
                    pass
    return latest

print(f"👀 [Magia do Hot Reload] Vigiando a pasta {WATCH_DIR}...")
last_mtime = get_latest_mtime(WATCH_DIR)

while True:
    time.sleep(1)
    current_mtime = get_latest_mtime(WATCH_DIR)
    if current_mtime > last_mtime:
        print("\n🔄 [Magia do Hot Reload] Código salvo! Disparando atualização...")
        # O sinal SIGUSR1 diz para o Flutter dar um Hot Reload automático!
        subprocess.run(['pkill', '-SIGUSR1', '-f', 'flutter_tools.snapshot'])
        last_mtime = current_mtime

#!/usr/bin/env python3
import subprocess
import tkinter as tk

ADB = "/opt/android-sdk/platform-tools/adb"
SERIAL = "emulator-5554"
# Modos: "auto" (obedece o app) -> "landscape" (1) -> "portrait" (0)
rotation_mode = "auto"
rotate_label = None

BG = "#1e1e1e"
BTN_BG = "#2b2b2b"
BTN_HOVER = "#3d3d3d"
FG = "#e6e6e6"


def run_adb(*args):
    subprocess.Popen(
        [ADB, "-s", SERIAL, *args],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def toggle_rotation():
    global rotation_mode
    if rotation_mode == "auto":
        rotation_mode = "landscape"
        label = "Paisagem"
        cmd = (
            f"{ADB} -s {SERIAL} shell wm fixed-to-user-rotation enabled && "
            f"{ADB} -s {SERIAL} shell wm user-rotation lock 1"
        )
    elif rotation_mode == "landscape":
        rotation_mode = "portrait"
        label = "Retrato"
        cmd = (
            f"{ADB} -s {SERIAL} shell wm fixed-to-user-rotation enabled && "
            f"{ADB} -s {SERIAL} shell wm user-rotation lock 0"
        )
    else:
        rotation_mode = "auto"
        label = "Auto"
        cmd = (
            f"{ADB} -s {SERIAL} shell wm set-ignore-orientation-request false && "
            f"{ADB} -s {SERIAL} shell wm fixed-to-user-rotation disabled && "
            f"{ADB} -s {SERIAL} shell wm user-rotation free && "
            f"{ADB} -s {SERIAL} shell settings put system accelerometer_rotation 1"
        )

    if rotate_label is not None:
        rotate_label.config(text=label)
    subprocess.Popen(["bash", "-c", cmd])


def draw_power(c):
    c.create_arc(7, 6, 21, 20, start=130, extent=280, style=tk.ARC, outline=FG, width=2)
    c.create_line(14, 4, 14, 12, fill=FG, width=2)


def draw_vol_up(c):
    c.create_polygon(4, 10, 9, 10, 14, 6, 14, 20, 9, 16, 4, 16, fill=FG, outline=FG)
    c.create_line(18, 13, 24, 13, fill=FG, width=2)
    c.create_line(21, 10, 21, 16, fill=FG, width=2)


def draw_vol_down(c):
    c.create_polygon(4, 10, 9, 10, 14, 6, 14, 20, 9, 16, 4, 16, fill=FG, outline=FG)
    c.create_line(18, 13, 24, 13, fill=FG, width=2)


def draw_rotate(c):
    c.create_arc(6, 6, 22, 22, start=30, extent=270, style=tk.ARC, outline=FG, width=2)
    c.create_polygon(19, 4, 23, 10, 16, 10, fill=FG, outline=FG)


def draw_back(c):
    c.create_polygon(19, 6, 8, 13, 19, 20, fill="", outline=FG, width=2)


def draw_home(c):
    c.create_oval(7, 6, 21, 20, outline=FG, width=2)


def draw_recents(c):
    c.create_rectangle(7, 6, 21, 20, outline=FG, width=2)


root = tk.Tk()
root.title("Controles")
root.configure(bg=BG)
root.resizable(False, False)
root.geometry("+520+80")

buttons = [
    (draw_power, "Power", lambda: run_adb("shell", "input", "keyevent", "26")),
    (draw_vol_up, "Vol +", lambda: run_adb("shell", "input", "keyevent", "24")),
    (draw_vol_down, "Vol -", lambda: run_adb("shell", "input", "keyevent", "25")),
    (draw_rotate, "Girar", toggle_rotation),
    (draw_back, "Voltar", lambda: run_adb("shell", "input", "keyevent", "4")),
    (draw_home, "Home", lambda: run_adb("shell", "input", "keyevent", "3")),
    (draw_recents, "Recentes", lambda: run_adb("shell", "input", "keyevent", "187")),
]

for draw_fn, label, cmd in buttons:
    frame = tk.Frame(root, bg=BTN_BG, cursor="hand2")
    frame.pack(padx=6, pady=4, fill=tk.X)

    canvas = tk.Canvas(frame, width=28, height=24, bg=BTN_BG, highlightthickness=0)
    canvas.pack(pady=(5, 0))
    draw_fn(canvas)

    lbl = tk.Label(frame, text=label, bg=BTN_BG, fg=FG, font=("Sans", 8))
    lbl.pack(padx=8, pady=(0, 5))
    if cmd is toggle_rotation:
        rotate_label = lbl

    def bind_all(w, f=frame, c=canvas, l=lbl, action=cmd):
        w.bind("<Button-1>", lambda _e: action())
        w.bind("<Enter>", lambda _e: (f.config(bg=BTN_HOVER), c.config(bg=BTN_HOVER), l.config(bg=BTN_HOVER)))
        w.bind("<Leave>", lambda _e: (f.config(bg=BTN_BG), c.config(bg=BTN_BG), l.config(bg=BTN_BG)))

    for widget in (frame, canvas, lbl):
        bind_all(widget)

root.mainloop()

"""
PC1/PC2 채널 전환 UI. 백그라운드 실행 + 트레이 아이콘.
전역 단축키: Ctrl+Shift+1 = PC1, Ctrl+Shift+2 = PC2
"""
import os
import subprocess
import sys
import threading

try:
    import tkinter as tk
    from tkinter import font as tkfont
except ImportError:
    print("tkinter is required.")
    sys.exit(1)

SCRIPT_DIR = (
    os.path.dirname(sys.executable)
    if getattr(sys, "frozen", False)
    else os.path.dirname(os.path.abspath(__file__))
)


def get_icon_path():
    """Path to icon.ico (exe bundle or script folder)."""
    if getattr(sys, "frozen", False) and hasattr(sys, "_MEIPASS"):
        return os.path.join(sys._MEIPASS, "icon.ico")
    return os.path.join(SCRIPT_DIR, "icon.ico")


def find_bat_dir():
    candidates = [SCRIPT_DIR]
    if getattr(sys, "frozen", False):
        parent = os.path.dirname(SCRIPT_DIR)
        if parent and parent != SCRIPT_DIR:
            candidates.append(parent)
    candidates.append(os.getcwd())
    for folder in candidates:
        if folder and os.path.isfile(os.path.join(folder, "goto_channel0_bolt.bat")):
            return folder
    return None


def run_bat(name: str) -> None:
    try:
        from tkinter import messagebox
    except ImportError:
        messagebox = None
    base = find_bat_dir()
    if not base:
        if messagebox:
            messagebox.showerror(
                "KVM",
                "Batch files not found. Put exe in same folder as goto_channel0_bolt.bat.",
            )
        return
    path = os.path.join(base, name)
    if not os.path.isfile(path):
        return
    subprocess.Popen(
        [path],
        cwd=base,
        creationflags=subprocess.CREATE_NO_WINDOW if sys.platform == "win32" else 0,
        shell=True,
    )


def build_ui(root: tk.Tk) -> None:
    root.title("KVM")
    root.resizable(False, False)
    root.attributes("-topmost", True)
    icon_path = get_icon_path()
    if os.path.isfile(icon_path) and sys.platform == "win32":
        try:
            root.iconbitmap(icon_path)
        except Exception:
            pass
    bg = "#f8f9fa"
    root.configure(bg=bg)

    f = tk.Frame(root, padx=12, pady=10, bg=bg, highlightbackground="#dee2e6", highlightthickness=1)
    f.pack(fill="both", expand=True)

    btn_font = tkfont.Font(family="Segoe UI", size=11)
    btn_style = dict(
        font=btn_font,
        cursor="hand2",
        relief="flat",
        bd=0,
        padx=16,
        pady=6,
        activeforeground="#1a1a1a",
    )

    tk.Button(
        f,
        text="PC1",
        bg="#e9ecef",
        fg="#495057",
        activebackground="#dee2e6",
        **btn_style,
        command=lambda: run_bat("goto_channel0_bolt.bat"),
    ).pack(side="left", padx=(0, 8))

    tk.Button(
        f,
        text="PC2",
        bg="#e9ecef",
        fg="#495057",
        activebackground="#dee2e6",
        **btn_style,
        command=lambda: run_bat("goto_channel1_bolt.bat"),
    ).pack(side="left")

    root.update_idletasks()
    w = root.winfo_reqwidth()
    h = root.winfo_reqheight()
    sw = root.winfo_screenwidth()
    root.geometry(f"+{(sw - w) // 2}+10")
    root.minsize(w, h)


def main() -> None:
    root = tk.Tk()
    build_ui(root)
    root.withdraw()

    try:
        import keyboard
    except ImportError:
        keyboard = None
    try:
        import pystray
        from PIL import Image
    except ImportError:
        pystray = None
        Image = None

    icon_obj = None

    def on_show_window(icon_item=None):
        root.after(0, root.deiconify)

    def on_exit(icon_item=None):
        root.after(0, root.quit)
        if icon_obj:
            root.after(100, icon_obj.stop)

    if keyboard:
        keyboard.add_hotkey("ctrl+shift+1", lambda: run_bat("goto_channel0_bolt.bat"))
        keyboard.add_hotkey("ctrl+shift+2", lambda: run_bat("goto_channel1_bolt.bat"))

    if pystray and Image:
        icon_path = get_icon_path()
        if os.path.isfile(icon_path):
            try:
                img = Image.open(icon_path).resize((64, 64), getattr(Image, "Resampling", Image).LANCZOS)
                if img.mode != "RGBA":
                    img = img.convert("RGBA")
            except Exception:
                img = Image.new("RGB", (64, 64), color=(70, 130, 180))
        else:
            img = Image.new("RGB", (64, 64), color=(70, 130, 180))
        menu = pystray.Menu(
            pystray.MenuItem("Show window", on_show_window, default=True),
            pystray.MenuItem("Exit", on_exit),
        )
        icon_obj = pystray.Icon("kvm", img, "KVM (Ctrl+Shift+1 / Ctrl+Shift+2)", menu)

        def run_icon():
            icon_obj.run()

        t = threading.Thread(target=run_icon, daemon=True)
        t.start()
    else:
        root.deiconify()

    root.protocol("WM_DELETE_WINDOW", root.withdraw)
    root.mainloop()

    if icon_obj:
        try:
            icon_obj.stop()
        except Exception:
            pass


if __name__ == "__main__":
    main()

"""Atalho do Battle Horus no Windows. Usa apenas o AVD dedicado."""
import ctypes
import os
from pathlib import Path
import subprocess as sp
import time
import traceback

base = Path(os.environ["LOCALAPPDATA"]) / "BattleHorusSDK"
sdk = base / "sdk"
adb = sdk / "platform-tools/adb.exe"
avd = "BattleHorus33"
port = 5582
serial = f"emulator-{port}"
app = "com.horus24.battlehorus"
apk = base / "BattleHorus-x86_64.apk"
os.environ.update(ANDROID_HOME=str(sdk), ANDROID_SDK_ROOT=str(sdk),
                  ANDROID_AVD_HOME=str(base / "avd"))


def bridge(*args, timeout=20):
    result = sp.run([adb, "-s", serial, *args], stdout=sp.PIPE, stderr=sp.STDOUT,
                    timeout=timeout, creationflags=sp.CREATE_NO_WINDOW)
    return result.stdout.decode("utf-8", "replace").strip()


def launch():
    with (base / "emulador.log").open("a", encoding="utf8") as log:
        process = None
        if bridge("get-state").splitlines()[-1:] != ["device"] and avd not in bridge("emu", "avd", "name").splitlines():
            process = sp.Popen([sdk / "emulator/emulator.exe", "-avd", avd,
                                "-port", str(port), "-gpu", "host", "-feature", "-Vulkan", "-no-boot-anim",
                                "-no-metrics", "-no-audio"],
                               cwd=base, stdout=log, stderr=log,
                               creationflags=sp.CREATE_NO_WINDOW)
        for i in range(180):
            time.sleep(2)
            if bridge("shell", "getprop", "sys.boot_completed") == "1":
                break
            if process and process.poll() not in (None, 0):
                raise RuntimeError("Falha ao iniciar o Android Emulator.")
        else:
            raise TimeoutError("O Android não terminou de iniciar. Tente abrir o atalho novamente.")
        if avd not in bridge("emu", "avd", "name").splitlines():
            raise RuntimeError("Porta do emulador ocupada por outro dispositivo.")
        if not bridge("shell", "pm", "path", app).startswith("package:"):
            result = bridge("install", "-r", str(apk), timeout=150)
            print(result, file=log, flush=True)
            if "Success" not in result:
                raise RuntimeError(result)
        result = bridge("shell", "am", "start", "-W", "-a", "android.intent.action.MAIN",
                        "-c", "android.intent.category.LAUNCHER", "-p", app, timeout=60)
        print(result, file=log, flush=True)
        if "Status: ok" not in result:
            raise RuntimeError(result)


if __name__ == "__main__":
    try:
        launch()
    except Exception as exc:
        with (base / "emulador.log").open("a", encoding="utf8") as f:
            traceback.print_exc(file=f)
        ctypes.windll.user32.MessageBoxW(0, str(exc), "Battle Horus", 16)

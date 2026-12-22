"""iPad の画面コントローラー（index.html）からの入力を、この PC のキーボード・マウス・ゲームパッドの入力に変える。

    pip install aiohttp pynput vgamepad   # Windows
    pip install aiohttp pynput evdev      # Linux
    python server.py

起動すると表示される URL を、同じ Wi-Fi につないだ iPad の Safari で開く。

- ボタン S D F J K L、親指のバー V N → キーボードのキー
- スライダー → ゲームパッドの左スティックの横（Windows は Xbox コントローラー、Linux はジョイスティックとして見える）
- つまみのクリック（設定でオンにしたとき）→ マウスの左ボタン
"""
import asyncio
import json
import pathlib
import socket
import sys

from aiohttp import web, WSMsgType
from pynput.keyboard import Controller as KeyboardController
from pynput.mouse import Button, Controller as MouseController

PORT = 8765
HERE = pathlib.Path(__file__).parent
ALLOWED_KEYS = set("SDFJKLVN")

keyboard = KeyboardController()
mouse = MouseController()


class Slider:
    """スライダーの位置（-1 〜 1）をゲームパッドの左スティックの横に出す。"""

    def __init__(self):
        self.backend = None
        self.pad = None
        if sys.platform == "win32":
            try:
                import vgamepad
                self.pad = vgamepad.VX360Gamepad()
                self.backend = "xbox"
            except Exception as e:  # ViGEmBus が入っていないなど
                print(f"[注意] 仮想ゲームパッドを作れませんでした（{e}）。スライダーは使えません。")
        elif sys.platform.startswith("linux"):
            try:
                from evdev import UInput, AbsInfo, ecodes as ec
                self._ec = ec
                caps = {
                    ec.EV_KEY: [ec.BTN_SOUTH, ec.BTN_EAST],
                    ec.EV_ABS: [(ec.ABS_X, AbsInfo(0, -32768, 32767, 0, 0, 0)),
                                (ec.ABS_Y, AbsInfo(0, -32768, 32767, 0, 0, 0))],
                }
                self.pad = UInput(caps, name="Lunar Trails iPad Slider")
                self.backend = "uinput"
            except Exception as e:  # /dev/uinput に書けないなど
                print(f"[注意] 仮想ジョイスティックを作れませんでした（{e}）。スライダーは使えません。")
        else:
            print("[注意] この OS ではスライダーは使えません（キーは使えます）。")

    def set(self, x: float):
        x = max(-1.0, min(1.0, x))
        if self.backend == "xbox":
            # Unity は Xbox のスティックに丸いデッドゾーン（0.125〜0.925）をかけるので、
            # ゲーム側で x がそのまま読めるよう逆にかけておく
            mag = abs(x)
            raw = 0.0 if mag == 0 else 0.125 + mag * (0.925 - 0.125)
            self.pad.left_joystick_float(x_value_float=raw if x >= 0 else -raw, y_value_float=0.0)
            self.pad.update()
        elif self.backend == "uinput":
            ec = self._ec
            self.pad.write(ec.EV_ABS, ec.ABS_X, int(x * 32767))
            self.pad.syn()


slider = Slider()
pressed = set()


def release_all():
    for k in list(pressed):
        keyboard.release(k.lower())
    pressed.clear()
    mouse.release(Button.left)


async def index(_request):
    return web.FileResponse(HERE / "index.html")


async def ws_handler(request):
    ws = web.WebSocketResponse(heartbeat=5)
    await ws.prepare(request)
    print(f"iPad がつながりました（{request.remote}）")
    try:
        async for msg in ws:
            if msg.type != WSMsgType.TEXT:
                continue
            m = json.loads(msg.data)
            if "k" in m and m["k"] in ALLOWED_KEYS:
                k = m["k"]
                if m.get("d"):
                    keyboard.press(k.lower()); pressed.add(k)
                else:
                    keyboard.release(k.lower()); pressed.discard(k)
            elif "x" in m:
                slider.set(float(m["x"]))
            elif "m" in m:
                (mouse.press if m["m"] else mouse.release)(Button.left)
    finally:
        release_all()   # 途中で切れても押しっぱなしにしない
        print("iPad との接続が切れました")
    return ws


def local_ip():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("10.255.255.255", 1))
        return s.getsockname()[0]
    except OSError:
        return "127.0.0.1"
    finally:
        s.close()


def main():
    app = web.Application()
    app.router.add_get("/", index)
    app.router.add_get("/ws", ws_handler)
    print(f"iPad の Safari でこれを開く： http://{local_ip()}:{PORT}/")
    print(f"スライダー：{slider.backend or '使えない'}　終わるときは Ctrl+C")
    web.run_app(app, host="0.0.0.0", port=PORT, print=None)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Proves the whole way of a push message on an Android emulator.

A customer allows messages on the page of an order. The app is closed, the
warehouse ships the order, and a tap on the message opens that order.

    python3 app/tool/push_check.py [device-id]

Needs a backend on this computer with FCM_SERVICE_ACCOUNT and the demo
accounts, and a debug build with google-services.json for 10.0.2.2:8080.
"""

import json
import re
import subprocess
import sys
import time
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

APP = "com.inventorymgmt.inventory_app"
API = "http://localhost:8080/api"
HERE = Path(__file__).resolve().parent.parent
APK = HERE / "build/app/outputs/flutter-apk/app-debug.apk"
PICTURES = HERE / "build/push-check"
DEVICE = sys.argv[1] if len(sys.argv) > 1 else "emulator-5554"
TITLE = "Your order is on its way"


def adb(*command, check=True):
    result = subprocess.run(["adb", "-s", DEVICE, *command], capture_output=True, timeout=180)
    if check and result.returncode != 0:
        raise SystemExit(f"adb {command[0]} failed: {result.stderr.decode(errors='replace')}")
    return result.stdout


def shell(command, check=True):
    return adb("shell", command, check=check).decode(errors="replace")


def call(method, path, token=None, body=None):
    request = urllib.request.Request(API + path, method=method)
    request.add_header("Content-Type", "application/json")
    if token:
        request.add_header("Authorization", f"Bearer {token}")
    data = None if body is None else json.dumps(body).encode()
    with urllib.request.urlopen(request, data, timeout=20) as answer:
        text = answer.read()
        return json.loads(text) if text else None


def login(name):
    return call("POST", "/auth/login", body={"username": name, "password": name})["accessToken"]


def nodes():
    """What is on the screen; empty while it moves."""
    shell("uiautomator dump /sdcard/ui.xml", check=False)
    text = shell("cat /sdcard/ui.xml; rm -f /sdcard/ui.xml", check=False)
    try:
        return list(ET.fromstring(text[text.index("<?xml"):].encode()).iter("node"))
    except (ValueError, ET.ParseError):
        return []


def says(node):
    return " ".join(node.get(name, "") for name in ("text", "content-desc", "hint"))


def press(node):
    left, top, right, bottom = map(int, re.findall(r"\d+", node.get("bounds")))
    shell(f"input tap {(left + right) // 2} {(top + bottom) // 2}")


def find(matches, what, seconds=60):
    """Waits for a part of the screen. Another program that hangs is waited for."""
    end = time.time() + seconds
    screen = []
    while time.time() < end:
        screen = nodes()
        for node in screen:
            if node.get("resource-id", "").endswith("aerr_wait"):
                press(node)
        for node in screen:
            if matches(node):
                return node
        time.sleep(1)
    picture("failed")
    raise SystemExit(f"Not on the screen: {what}. There is: {[says(n) for n in screen if says(n).strip()]}")


def with_text(text, seconds=60):
    return find(lambda node: text in says(node), text, seconds)


def picture(name):
    PICTURES.mkdir(parents=True, exist_ok=True)
    (PICTURES / f"{name}.png").write_bytes(adb("exec-out", "screencap", "-p", check=False))


def start_app():
    shell(f"am start -W -n {APP}/.MainActivity")


def sign_in(name):
    for number in range(2):
        find(lambda n: n.get("class") == "android.widget.EditText", "the login form")
        fields = [n for n in nodes() if n.get("class") == "android.widget.EditText"]
        press(fields[number])
        time.sleep(1)
        shell(f"input text {name}")
    shell("input keyevent KEYCODE_BACK")  # closes the keyboard
    time.sleep(1)
    press(find(lambda n: n.get("class") == "android.widget.Button" and "Sign in" in says(n), "the button Sign in"))


def closed():
    """Leaves the app and ends it as Android does. A forced stop would also stop messages."""
    shell("input keyevent KEYCODE_HOME")
    for _ in range(20):
        time.sleep(1)
        shell(f"am kill {APP}")
        if not shell(f"pidof {APP}", check=False).strip():
            return
    raise SystemExit("The app could not be closed")


def main():
    customer = login("customer")
    product = call("GET", "/products", customer)["content"][0]["id"]
    order = call("POST", "/orders", customer, {
        "customerId": "ignored",
        "items": [{"productId": product, "quantity": 1}],
        "shippingAddress": {"street": "Tahrir 1", "city": "Cairo", "country": "EG"},
    })["id"]
    call("POST", f"/orders/{order}/payment", customer)

    adb("uninstall", APP, check=False)
    adb("install", str(APK))
    start_app()
    sign_in("customer")
    press(find(lambda n: "Orders" in says(n) and n.get("clickable") == "true", "the tab Orders"))
    press(find(lambda n: "Paid" in says(n) and n.get("clickable") == "true", "the paid order"))
    press(with_text("Turn on"))
    press(find(lambda n: n.get("resource-id", "").endswith("permission_allow_button"), "Android's question"))
    picture("1-order")
    # The app asks Google for an address and sends it to the backend.
    time.sleep(20)
    closed()

    call("POST", f"/orders/{order}/ship", login("warehouse"))
    print("Shipped while the app is closed. Waiting for the message.", flush=True)
    end = time.time() + 120
    while TITLE not in shell("dumpsys notification --noredact"):
        if time.time() > end:
            picture("failed")
            raise SystemExit("No message arrived within two minutes")
        time.sleep(2)
    channel = shell("dumpsys notification --noredact")
    assert "order_updates" in channel, "The channel is missing"

    shell("cmd statusbar expand-notifications")
    message = with_text(TITLE)
    picture("2-message")
    press(message)
    with_text(order)
    with_text("Shipped")
    picture("3-opened")
    print("The tap opened the shipped order.")


if __name__ == "__main__":
    main()

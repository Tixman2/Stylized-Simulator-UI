#!/usr/bin/env python3
"""Génère refs/ à partir du labo (lab/index.html) avec un navigateur sans écran.

Prérequis : pip install playwright pillow && playwright install chromium
"""
import base64
import io
import json
from pathlib import Path

from PIL import Image, ImageDraw
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parent.parent
STRIPS = {
    "jelly": [0, 0.05, 0.1, 0.15, 0.2, 0.3, 0.45, 0.65],
    "pop": [0, 0.05, 0.1, 0.18, 0.27, 0.36, 0.5, 0.7],
    "gleam": [0.2, 0.3, 0.4, 0.45, 0.55, 0.6, 0.7, 0.8],
    "shine": [0.2, 0.3, 0.4, 0.45, 0.55, 0.6, 0.7, 0.8],
}


def main():
    out = ROOT / "refs"
    out.mkdir(exist_ok=True)
    errors = []
    with sync_playwright() as play:
        browser = play.chromium.launch()
        page = browser.new_page()
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.goto((ROOT / "lab" / "index.html").as_uri())
        page.wait_for_function("window.lab !== undefined")
        for name, times in STRIPS.items():
            frames = []
            for time in times:
                url = page.evaluate("([n, t]) => window.lab.still(n, t)", [name, time])
                frame = Image.open(io.BytesIO(base64.b64decode(url.split(",", 1)[1]))).convert("RGB")
                ImageDraw.Draw(frame).text((10, 8), f"{name}  t = {time:.2f} s", fill="white")
                frames.append(frame)
            width, height = frames[0].size
            sheet = Image.new("RGB", (width * 4, height * 2), "black")
            for index, frame in enumerate(frames):
                sheet.paste(frame, (index % 4 * width, index // 4 * height))
            sheet.save(out / f"{name}.png", optimize=True)
        data = {
            "source": "Simulation de lab/index.html, pas une capture de Roblox.",
            "parametres": page.evaluate("window.lab.params"),
            "courbes_clic_[t,x,y]": {n: page.evaluate("n => window.lab.curve(n)", n) for n in ("jelly", "pop")},
        }
        (out / "effets.json").write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n")
        page.set_viewport_size({"width": 390, "height": 844})
        page.reload()
        page.wait_for_timeout(500)
        box = page.locator("#stage").bounding_box()
        page.mouse.click(box["x"] + box["width"] * 150 / 720, box["y"] + box["height"] * 110 / 440)
        page.wait_for_timeout(150)
        page.screenshot(path="/tmp/lab_phone.png", full_page=True)
        browser.close()
    if errors:
        raise SystemExit("Erreurs dans le labo : " + "; ".join(errors))
    print("refs/ généré")


if __name__ == "__main__":
    main()

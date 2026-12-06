#!/usr/bin/env python3
"""Télécharge chez vous les images du modèle STUDUI, comme références visuelles.

    python3 tools/icones_locales.py chemin/vers/studui.rbxm [--liste]

Lit les numéros d'images dans VOTRE fichier .rbxm (rien du modèle n'est exécuté), demande les images
au service de vignettes de Roblox et les enregistre dans refs_locales/, à côté du fichier.
Bibliothèque standard seulement. Les images appartiennent à leur auteur : ne les publiez pas.
"""
import json
import re
import struct
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

API = "https://thumbnails.roblox.com/v1/assets"


def say(*parts):
    print(*parts, flush=True)
WIDE_NAMES = ["CYAN", "PURPLE", "YELLOW", "RED", "PINK", "WHITE", "RAINBOW", "GREEN"]  # ordre de lecture
LIMIT = 64 * 1024 * 1024


def lz4_block(data, size):
    out, i = bytearray(), 0

    def extend(length):
        nonlocal i
        if length == 15:
            while True:
                byte = data[i]
                i += 1
                length += byte
                if byte != 255:
                    break
        return length

    while i < len(data):
        token = data[i]
        i += 1
        length = extend(token >> 4)
        out += data[i:i + length]
        i += length
        if i >= len(data):
            break
        offset = data[i] | data[i + 1] << 8
        i += 2
        length = extend(token & 15) + 4
        if not 0 < offset <= len(out) or len(out) + length > size:
            raise ValueError("fichier .rbxm abîmé")
        start = len(out) - offset
        for k in range(length):
            out.append(out[start + k])
    if len(out) != size:
        raise ValueError("fichier .rbxm abîmé")
    return bytes(out)


def chunks(data):
    if data[:8] != b"<roblox!":
        raise ValueError("ce n'est pas un fichier .rbxm binaire")
    pos = 32
    while pos + 16 <= len(data):
        name = data[pos:pos + 4].rstrip(b"\0").decode()
        packed, size, _ = struct.unpack_from("<III", data, pos + 4)
        pos += 16
        if size > LIMIT:
            raise ValueError("bloc trop grand")
        raw = data[pos:pos + (packed or size)]
        pos += packed or size
        if not packed:
            yield name, raw
        elif raw[:4] == b"\x28\xb5\x2f\xfd":
            try:
                import zstandard
            except ImportError:
                raise SystemExit("Ce fichier demande : pip install zstandard")
            yield name, zstandard.ZstdDecompressor().decompress(raw, max_output_size=size)
        else:
            yield name, lz4_block(raw, size)


class Reader:
    def __init__(self, data):
        self.data, self.pos = data, 0

    def take(self, n):
        out = self.data[self.pos:self.pos + n]
        if len(out) != n:
            raise ValueError("bloc tronqué")
        self.pos += n
        return out

    def u32(self):
        return struct.unpack("<I", self.take(4))[0]

    def text(self):
        return self.take(self.u32()).decode("utf-8", "replace")

    def words(self, n):  # entiers entrelacés
        raw = self.take(n * 4)
        return [int.from_bytes(bytes(raw[i + k * n] for k in range(4)), "big") for i in range(n)]

    def ints(self, n):
        return [(v >> 1) ^ -(v & 1) for v in self.words(n)]

    def floats(self, n):
        return [struct.unpack("<f", struct.pack("<I", ((v >> 1) | (v << 31)) & 0xFFFFFFFF))[0]
                for v in self.words(n)]

    def refs(self, n):
        total, out = 0, []
        for value in self.ints(n):
            total += value
            out.append(total)
        return out


def load(path):
    classes, items = {}, {}
    for name, body in chunks(path.read_bytes()):
        r = Reader(body)
        if name == "INST":
            class_id, class_name = r.u32(), r.text()
            r.take(1)
            ids = r.refs(r.u32())
            classes[class_id] = ids
            for i in ids:
                items[i] = {"class": class_name, "children": []}
        elif name == "PROP":
            class_id, prop, kind = r.u32(), r.text(), r.take(1)[0]
            ids = classes[class_id]
            if prop in ("Name", "Image", "Texture") and kind == 1:
                values = [r.text() for _ in ids]
            elif prop == "Position" and kind == 7:
                x, y = r.floats(len(ids)), r.floats(len(ids))
                values = list(zip(x, y))
            else:
                continue
            for i, value in zip(ids, values):
                items[i][prop] = value
        elif name == "PRNT":
            r.take(1)
            n = r.u32()
            for child, parent in zip(r.refs(n), r.refs(n)):
                if parent >= 0:
                    items[parent]["children"].append(child)
    return items


def asset_id(text):
    found = re.search(r"(\d{6,})", text or "")
    return int(found.group(1)) if found else None


def catalogue(items):
    """Renvoie {nom de fichier: numéro d'image}."""
    def children(item):
        return [items[i] for i in item["children"]]

    def folder(name):
        for item in items.values():
            if item.get("Name") == name:
                return children(item)
        raise SystemExit(f"Structure inattendue : « {name} » introuvable. Est-ce bien STUDUI ?")

    found, wides = {}, []
    for button in folder("Button's"):
        if button["class"] != "ImageButton":
            continue
        decal = next((c for c in children(button) if c.get("Name") == "IconImage"), None)
        if decal:
            key = button["Name"].upper().replace("'", "")
            found[f"Icones_seules_{key}"] = asset_id(decal.get("Texture"))
            found[f"Icons_{key}"] = asset_id(button.get("Image"))
        elif button["Name"] == "ImageLabel":
            wides.append(button)
        else:
            found[f"Squares_{button['Name'].upper()}"] = asset_id(button.get("Image"))
    wides.sort(key=lambda b: (round(b["Position"][1], 2), b["Position"][0]))
    if len(wides) != len(WIDE_NAMES):
        raise SystemExit("Nombre de boutons larges inattendu : le modèle a changé.")
    for name, button in zip(WIDE_NAMES, wides):
        found[f"Wides_{name}"] = asset_id(button.get("Image"))
    for frame in folder("Frames"):
        if frame["class"] == "ImageLabel":
            found["Windows_" + frame["Name"].removesuffix("FRAME")] = asset_id(frame.get("Image"))
    return {name: number for name, number in found.items() if number}


def get(url):
    request = urllib.request.Request(url, headers={"User-Agent": "StudUI-refs"})
    with urllib.request.urlopen(request, timeout=20) as response:
        return response.read(LIMIT)


def image_urls(numbers):
    urls, waiting = {}, list(numbers)
    for attempt in range(5):
        pending = []
        for start in range(0, len(waiting), 30):
            query = urllib.parse.urlencode({
                "assetIds": ",".join(map(str, waiting[start:start + 30])),
                "size": "420x420", "format": "Png", "returnPolicy": "PlaceHolder",
            })
            for entry in json.loads(get(f"{API}?{query}"))["data"]:
                if entry.get("state") == "Completed":
                    urls[entry["targetId"]] = entry["imageUrl"]
                elif entry.get("state") == "Pending":
                    pending.append(entry["targetId"])
        if not pending:
            break
        waiting = pending
        time.sleep(1 + attempt)
    return urls


def locate():
    for folder in (Path.cwd(), Path(__file__).resolve().parent, Path.home() / "Downloads",
                   Path("/storage/emulated/0/Download")):
        if folder.is_dir():
            for path in sorted(folder.glob("*.rbxm")):
                if "studui" in path.name.lower():
                    return path
    raise SystemExit("Fichier .rbxm introuvable : donnez son chemin en argument.")


def main():
    arguments = [a for a in sys.argv[1:] if a != "--liste"]
    say("Démarrage. Recherche du fichier .rbxm...")
    model = Path(arguments[0]) if arguments else locate()
    say("Lecture de", model)
    found = catalogue(load(model))
    say(len(found), "images trouvées dans le fichier.")
    if "--liste" in sys.argv:
        print("\n".join(sorted(found)))
        print(len(found), "images")
        return
    out = model.resolve().parent / "refs_locales"
    out.mkdir(exist_ok=True)
    say("Demande des adresses à Roblox (jusqu'à une minute)...")
    try:
        urls = image_urls(set(found.values()))
    except (OSError, ValueError, KeyError) as error:
        raise SystemExit(f"Roblox ne répond pas comme prévu : {error!r}")
    say(len(urls), "adresses reçues. Téléchargement...")
    saved, failed = [], []
    for index, (name, number) in enumerate(sorted(found.items()), 1):
        say(f"{index}/{len(found)} {name}")
        url = urls.get(number, "")
        host = urllib.parse.urlparse(url).hostname or ""
        data = b""
        if url.startswith("https://") and host.endswith(".rbxcdn.com"):
            try:
                data = get(url)
            except OSError as error:
                say("  échec :", error)
        if data.startswith(b"\x89PNG"):
            (out / f"{name}.png").write_bytes(data)
            saved.append(name)
        else:
            failed.append(name)
    cards = "".join(f'<figure><img src="{n}.png" alt=""><figcaption>{n}</figcaption></figure>' for n in saved)
    (out / "catalogue.html").write_text(
        '<!DOCTYPE html><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
        "<style>body{background:#14122a;color:#fff;font:12px sans-serif;display:flex;flex-wrap:wrap;gap:8px}"
        "figure{margin:0;width:140px;text-align:center;word-break:break-all}img{width:100%}</style>" + cards,
        encoding="utf-8")
    say(f"TERMINÉ : {len(saved)} images enregistrées dans {out}")
    if failed:
        say("Non récupérées :", ", ".join(failed))


if __name__ == "__main__":
    main()

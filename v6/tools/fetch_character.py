"""Baixa o personagem provisório de artista, sem bibliotecas extras.
Execute a partir de qualquer pasta: python tools/fetch_character.py
"""
from pathlib import Path
from urllib.request import urlopen
from urllib.error import URLError
import json
import struct

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / "assets" / "character"
BASE = "https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/main/addons/kaykit_character_pack_adventures/Characters/gltf/"
DEST.mkdir(parents=True, exist_ok=True)
def get(name):
    with urlopen(BASE + name, timeout=90) as response:
        data = response.read()
    if not data:
        raise ValueError("Arquivo vazio: " + name)
    return data
def main():
    glb = get("Mage.glb")
    if glb[:4] != b"glTF" or len(glb) != struct.unpack_from("<I", glb, 8)[0]:
        raise ValueError("GLB inválido")
    size = struct.unpack_from("<I", glb, 12)[0]
    info = json.loads(glb[20:20+size])
    for entry in info.get("images", []) + info.get("buffers", []):
        name = entry.get("uri", "")
        if name and not name.startswith("data:"):
            if "/" in name or ".." in name:
                raise ValueError("Dependência com caminho inesperado: " + name)
            (DEST / name).write_bytes(get(name))
    (DEST / "Mage.glb").write_bytes(glb)
    print("Modelo importado. Abra o projeto no Godot.")
if __name__ == "__main__":
    main()

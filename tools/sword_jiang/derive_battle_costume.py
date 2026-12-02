"""Derive the original-art Jiang costume for the realtime battle camera."""

from hashlib import sha256
import json
from pathlib import Path
import struct


ROOT = Path(__file__).resolve().parents[2]
SOURCE = Path("assets/art/sword_jiang_legacy/study.glb")
REFERENCE = Path("assets/art/v2/jiang-yanqiu-v2.png")
OUTPUT = Path("assets/art/jiang_battle_costume/study.glb")
ROBE_BLUE = (0.20, 0.37, 0.72)
SEAM_BLUE = (0.41, 0.64, 0.89)
HAIR_BROWN = (0.50, 0.55, 0.62, 1.0)
FLOAT3 = struct.Struct("<3f")


def float_triplets(document, index):
    attribute = document["accessors"][index]
    view = document["bufferViews"][attribute["bufferView"]]
    if attribute["componentType"] != 5126 or attribute["type"] != "VEC3" or "sparse" in attribute:
        raise ValueError("Expected a dense VEC3 float accessor in the original garment")
    offset = view.get("byteOffset", 0) + attribute.get("byteOffset", 0)
    step = view.get("byteStride", FLOAT3.size)
    return range(offset, offset + attribute["count"] * step, step)


def tint_garment(document, binary):
    garment = next(mesh for mesh in document["meshes"] if mesh["name"] == "JiangGarmentMesh")
    updated = {}
    for primitive in garment["primitives"]:
        name = document["materials"][primitive["material"]]["name"]
        if name not in ("Jiang_Garment_ivory", "Jiang_Garment_ivory_light", "Jiang_Garment_ivory_shadow"):
            continue
        attributes = primitive["attributes"]
        count = 0
        for point_offset, color_offset in zip(float_triplets(document, attributes["POSITION"]),
                                             float_triplets(document, attributes["COLOR_0"]), strict=True):
            _, height, _ = FLOAT3.unpack_from(binary, point_offset)
            # The source's ivory body surface is separate from the pale sleeves.
            # The front panels share a surface with the sleeves and collar trim.
            amount = 1.0 if name == "Jiang_Garment_ivory" else min(1.0, max(0.0, (0.055 - height) / 0.048))
            if amount == 0:
                continue
            amount = amount * amount * (3.0 - 2.0 * amount)
            multiplier = SEAM_BLUE if name.endswith("_shadow") else ROBE_BLUE
            color = FLOAT3.unpack_from(binary, color_offset)
            FLOAT3.pack_into(binary, color_offset, *(value * (1.0 - amount + amount * tint)
                                                    for value, tint in zip(color, multiplier, strict=True)))
            count += 1
        updated[name] = count
    if len(updated) != 3 or not all(updated.values()):
        raise ValueError("The garment no longer matches the documented costume surfaces")
    return updated


def main():
    source = (ROOT / SOURCE).read_bytes()
    length, kind = struct.unpack_from("<I4s", source, 12)
    binary_length, bin_kind = struct.unpack_from("<I4s", source, 20 + length)
    binary = bytearray(source[28 + length:])
    if source[:8] != b"glTF\x02\x00\x00\x00" or kind != b"JSON" or bin_kind != b"BIN\x00" or len(binary) != binary_length:
        raise ValueError("Expected a two-chunk glTF 2.0 binary")
    document = json.loads(source[20:20 + length])
    changed = tint_garment(document, binary)
    for material in document["materials"]:
        if material["name"] in ("Jiang_Hair_hair", "Jiang_Hair_hair_light", "Jiang_Hair_hair_mid"):
            material["pbrMetallicRoughness"]["baseColorFactor"] = HAIR_BROWN
    payload = json.dumps(document, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    payload += b" " * (-len(payload) % 4)
    result = (struct.pack("<4sII", b"glTF", 2, 28 + len(payload) + len(binary))
              + struct.pack("<I4s", len(payload), b"JSON") + payload
              + struct.pack("<I4s", len(binary), b"BIN\x00") + binary)
    destination = ROOT / OUTPUT
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(result)
    receipt = {
        "asset_version": "1",
        "character_author": "Original Shu character and costume meshes by Codex",
        "motion_author": "CMU Graphics Lab, subject 02, 02_09",
        "motion_license": "assets/art/sword_jiang/CMU-DATA-LICENSE.txt",
        "source_model": {"path": str(SOURCE), "sha256": sha256(source).hexdigest()},
        "source_model_receipt": "assets/data/sword_jiang_legacy/study.json",
        "original_art": {"path": str(REFERENCE), "sha256": sha256((ROOT / REFERENCE).read_bytes()).hexdigest()},
        "rebuild": "python3 tools/sword_jiang/derive_battle_costume.py",
        "garment_vertex_colors": changed,
        "linear_multipliers": {"robe": ROBE_BLUE, "seams": SEAM_BLUE, "hair": HAIR_BROWN},
        "output": {"path": str(OUTPUT), "sha256": sha256(result).hexdigest()},
    }
    destination.with_name("source.json").write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

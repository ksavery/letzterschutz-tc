#!/usr/bin/env python3
"""Name LET's custom enemy, projectile, torch, and HUD weapon sprite blocks in
Data/GraphicMaps/LET.txt, AnimDefs.LET.txt, and Textures.LET.txt from OpLetztSDL.exe."""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def seq(n):
    return [f"{chr(65 + i)}0" for i in range(n)]


# (prefix, first sprite index, frame names, is_hud) — verified against OpLetztSDL.exe & VSWAP.LET
BLOCKS = [
    ("LROB", 436, seq(11), False),  # Gyropanzer / Robot: walk A-D, shoot E-G, dead H, die I-K
    ("LJEP", 447, seq(11), False),  # Armored Jeep: drive A-D, shoot E-G, dead H, die I-K
    ("LMEN", 458, seq(11), False),  # Phantom Menace: float A-D, shoot E, die F-K
    ("LNLG", 469, seq(5), True),    # Napalm Launcher HUD (_weaponscale[4] = 469)
    ("LCOB", 474, seq(5), True),    # Cobra Gun HUD (_weaponscale[5] = 474)
    ("LTKN", 479, seq(5), True),    # Throwing Knife HUD (_weaponscale[6] = 479)
    ("LFTR", 484, seq(4), False),   # Napalm Flame Trail (_s_ftrail1..4)
    ("LFHT", 488, seq(3), False),   # Napalm Explosion (_s_firehit1..3)
    ("LTRC", 496, seq(4), False),   # Animated Torch (statinfo[53], 4 frames)
    ("LGNT", 506, seq(8), False),   # Jungle Gnats: chase A-D, die/dormant E-H
]


def main():
    gm_path = ROOT / "Data" / "GraphicMaps" / "LET.txt"
    gm = gm_path.read_text()
    a = gm.index("Sprites")
    names = re.findall(r'"([A-Z0-9]{4}[A-Z][0-8])"', gm[a:])
    default = [f"L{i // 26:03d}{chr(65 + i % 26)}0" for i in range(len(names))]
    new = list(default)
    hud_names = set()
    for prefix, start, frames, is_hud in BLOCKS:
        for k, fr in enumerate(frames):
            new[start + k] = prefix + fr
            if is_hud:
                hud_names.add(prefix + fr)
    assert len(set(new)) == len(new), "duplicate sprite names"

    ren = {names[i]: new[i] for i in range(len(names)) if names[i] != new[i]}
    if ren:
        pat = re.compile(
            r'(?<![A-Z0-9])('
            + "|".join(re.escape(k) for k in sorted(ren, key=len, reverse=True))
            + r')(?![A-Z0-9])'
        )
        gm_path.write_text(gm[:a] + pat.sub(lambda m: ren[m.group(1)], gm[a:]))
        ad_path = ROOT / "AnimDefs.LET.txt"
        ad_txt = pat.sub(lambda m: ren[m.group(1)], ad_path.read_text())
    else:
        ad_path = ROOT / "AnimDefs.LET.txt"
        ad_txt = ad_path.read_text()

    # Ensure HUD weapon frames use Wolf3D HUD offset -128 -97
    out_lines = []
    for line in ad_txt.splitlines():
        m = re.match(r'^canvastexture\s+"([A-Z0-9]{6})"\s+64\s+64\s+translucent\s+offset\s+.*$', line)
        if m and m.group(1) in hud_names:
            out_lines.append(f'canvastexture "{m.group(1)}" 64 64 translucent offset -128 -97')
        else:
            out_lines.append(line)
    ad_path.write_text("\n".join(out_lines) + "\n")

    # Generate Textures.LET.txt declaring all 514 sprites in the Sprite namespace
    tex_lines = ["// Textures.LET: Sprite namespace declarations for all 514 VSWAP.LET sprites"]
    for nm in new:
        tex_lines.append(f'Sprite "{nm}", 64, 64 {{ }}')
    (ROOT / "Textures.LET.txt").write_text("\n".join(tex_lines) + "\n")
    print(f"renamed {len(ren)} sprite frames, wrote Textures.LET.txt ({len(new)} sprites)")


if __name__ == "__main__":
    main()

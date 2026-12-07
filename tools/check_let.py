#!/usr/bin/env python3
"""Parity verifier comparing Operation: Letzterschutz (LET) custom actors, weapons,
ammo caps, tile codes, and sounds against values extracted from OpLetztSDL.exe."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Custom & boss/stock enemies verified against OpLetztSDL.exe (_starthitpoints @ 0x438650,
# FirstSighting, T_Shoot, A_DeathScream, KillActor, SpawnBoss, SpawnFakeHitler, SpawnGnats)
ENEMIES = {
    "LetRobot": ("ClassicBoss", "LROB", [550, 650, 750, 850], 5000, 3, "let/robotsight", "let/bossfire", "let/robotdeath", "FirstAidKit"),
    "LetJeep": ("ClassicBoss", "LJEP", [550, 650, 750, 850], 5000, 3, "let/fakesight", "let/bossfire", "let/jeepdeath", "WolfClip"),
    "LetMenace": ("FakeHitler", "LMEN", [200, 300, 400, 500], 2000, 4, "", "let/flamethrower", "", None),
    "LetGnats": ("ClassicNazi", "LGNT", [5, 10, 15, 25], 0, 2, "", None, "", None),
    "LetGuard": ("Guard", None, [25, 25, 25, 25], None, None, "let/halt", "let/nazifire", "let/guarddeath", None),
    "LetOfficer": ("Officer", None, [50, 50, 50, 50], None, None, "let/spion", "let/nazifire", "let/neinsovas", None),
    "LetSS": ("BlackSS", None, [100, 100, 100, 100], None, None, "let/schutzad", "let/ssfire", "let/leben", "LetMachineGun"),
    "LetDog": ("Dog", None, [1, 1, 1, 1], None, None, "let/dogbark", "let/dogattack", "let/dogdeath", None),
    "LetMutant": ("Mutant", None, [45, 55, 55, 65], None, None, None, "let/nazifire", "let/mutantdeath", None),
    "LetHans": ("HansGrosse", None, [1700, 1900, 2100, 2400], None, None, "let/gutentag", "let/bossfire", "let/mutti", None),
    "LetSchabbs": ("DrSchabbs", None, [3400, 3800, 4200, 4800], None, None, "let/schabbssight", "let/schabbsthrow", "let/schabbsdeath", None),
    "LetFakeHitler": ("FakeHitler", None, [200, 300, 400, 500], None, None, "let/fakesight", "let/flamethrower", "let/fakedeath", None),
    "LetHitlerMech": ("HitlerMech", None, [3400, 3800, 4200, 4800], None, None, "let/hitlersight", "let/bossfire", "let/mechadeath", None),
    "LetHitler": ("Hitler", None, [3800, 4200, 4600, 5200], None, None, "let/hitlersight", "let/bossfire", "let/hitlerdeath", None),
    "LetGretel": ("GretelGrosse", None, [3400, 3800, 4200, 4800], None, None, "let/gretelsight", "let/nazifire", "let/greteldeath", None),
    "LetGiftmacher": ("Giftmacher", None, [3400, 3800, 4200, 4800], None, None, "let/giftsight", "let/missilefire", "let/giftdeath", None),
    "LetFettgesicht": ("Fettgesicht", None, [1700, 1900, 2100, 2400], None, None, "let/fatsight", "let/bossfire", "let/fatdeath", None),
}

# Custom weapons & ammo verified against OpLetztSDL.exe (GiveWeapon, GiveAmmo, GetBonus, DrawWeapon)
WEAPONS = {
    "LetNapalmLauncher": ("LetNapalmAmmo", 8, 5, "LETV0135"),
    "LetCobraGun": ("LetCobraAmmo", 8, 6, "LETV0136"),
    "LetThrowingKnife": ("LetKnifeAmmo", 4, 7, "LETV0137"),
}

AMMO = {
    "LetNapalmAmmo": (4, 50),
    "LetCobraAmmo": (4, 50),
    "LetKnifeAmmo": (4, 50),
}

TILES = {
    50: "LetMachineGun",
    51: "LetChaingun",
    71: "LetNapalmLauncher",
    72: "LetNapalmAmmo",
    73: "LetCobraGun",
    74: "LetCobraAmmo",
    75: "LetThrowingKnife",
    76: "LetTorch",
    300: "LetRobot",
    301: "LetJeep",
    302: "LetMenace",
    303: "LetGnats",
}


def parse_class(txt, cls):
    m = re.search(rf"class\s+{cls}\s*:\s*(\w+)\s*\{{(.*?)\n\}}", txt, re.S)
    return (m.group(1), m.group(2)) if m else (None, None)


def prop(body, name):
    m = re.search(rf"{name}\s+([^;]+);", body)
    return m.group(1).strip().strip('"') if m else None


def main():
    actors_zs = (ROOT / "Scripts" / "Custom" / "LetActors.zs").read_text()
    weapons_zs = (ROOT / "Scripts" / "Custom" / "LetWeapons.zs").read_text()
    tiles_txt = (ROOT / "Data" / "TileCodes" / "LET.txt").read_text()
    ext_zs = (ROOT / "Scripts" / "Letzterschutz" / "Extension.zs").read_text()
    problems = []

    for cls, (base, spr, hp, score, speed, sight, attack, death, drop) in ENEMIES.items():
        got_base, body = parse_class(actors_zs, cls)
        if not body:
            problems.append(f"{cls}: missing in LetActors.zs")
            continue
        if got_base != base:
            problems.append(f"{cls}: base {got_base!r} != {base!r}")
        if spr is not None and prop(body, r"ClassicBase\.BaseSprite") != spr:
            problems.append(f"{cls}: BaseSprite {prop(body, r'ClassicBase\.BaseSprite')!r} != {spr!r}")
        got_hp = [int(x) for x in (prop(body, r"ClassicBase\.SkillHealth") or "0,0,0,0").split(",")]
        if got_hp != hp:
            problems.append(f"{cls}: SkillHealth {got_hp} != {hp}")
        if score is not None and int(prop(body, r"ClassicBase\.ScoreAmount") or -1) != score:
            problems.append(f"{cls}: ScoreAmount mismatch")
        if speed is not None and int(prop(body, r"\bSpeed") or -1) != speed:
            problems.append(f"{cls}: Speed mismatch")
        if sight is not None and prop(body, "SeeSound") != sight:
            problems.append(f"{cls}: SeeSound {prop(body, 'SeeSound')!r} != {sight!r}")
        if attack is not None and prop(body, "AttackSound") != attack:
            problems.append(f"{cls}: AttackSound {prop(body, 'AttackSound')!r} != {attack!r}")
        if death is not None and prop(body, "DeathSound") != death:
            problems.append(f"{cls}: DeathSound {prop(body, 'DeathSound')!r} != {death!r}")
        if drop is not None and prop(body, "DropItem") != drop:
            problems.append(f"{cls}: DropItem {prop(body, 'DropItem')!r} != {drop!r}")

    if 'A_SpawnItemEx("LetHitler")' not in actors_zs:
        problems.append("LetHitlerMech: must spawn LetHitler in Death state")
    if "WakeHealth()" not in actors_zs or "LGNT H 150" not in actors_zs:
        problems.append("LetGnats: missing 150-tic dormant resurrection")

    for cls, (atype, give, slot, icon) in WEAPONS.items():
        _, body = parse_class(weapons_zs, cls)
        if not body:
            problems.append(f"{cls}: missing in LetWeapons.zs")
            continue
        if prop(body, r"Weapon\.AmmoType") != atype:
            problems.append(f"{cls}: AmmoType mismatch")
        if int(prop(body, r"Weapon\.AmmoGive") or -1) != give:
            problems.append(f"{cls}: AmmoGive mismatch")
        if int(prop(body, r"Weapon\.SlotNumber") or -1) != slot:
            problems.append(f"{cls}: SlotNumber mismatch")
        if prop(body, r"Inventory\.Icon") != icon:
            problems.append(f"{cls}: Icon {prop(body, r'Inventory\.Icon')!r} != {icon!r}")

    for cls, (amt, cap) in AMMO.items():
        _, body = parse_class(weapons_zs, cls)
        if not body:
            problems.append(f"{cls}: missing in LetWeapons.zs")
            continue
        if int(prop(body, r"Inventory\.Amount") or -1) != amt or int(prop(body, r"Inventory\.MaxAmount") or -1) != cap:
            problems.append(f"{cls}: Amount/MaxAmount mismatch")

    if "clip.MaxAmount = 250" not in weapons_zs:
        problems.append("LetRules: missing WolfClip MaxAmount = 250")
    if "dmg *= 5" not in weapons_zs:
        problems.append("LetCobraGun: missing 5x damage multiplier")
    if "+Weapon.NOALERT" not in weapons_zs:
        problems.append("LetThrowingKnife: missing +Weapon.NOALERT")
    if "return 0xA0, 0x1A" not in ext_zs:
        problems.append("Extension.zs: missing Ep 5/6 jungle ceiling/floor colors (0xA0/0x1A)")

    m1 = re.search(r"\b1\s*\{(.*?)\}", tiles_txt, re.S)
    tile_map = {int(k): v for k, v in re.findall(r'(\d+)\s*=\s*"([^"]+)"', m1.group(1))} if m1 else {}
    for num, want in TILES.items():
        if tile_map.get(num) != want:
            problems.append(f"TileCodes/LET.txt: tile {num} is {tile_map.get(num)!r}, expected {want!r}")

    for p in problems:
        print("MISMATCH:", p)
    print(f"check_let: {len(ENEMIES)} enemies, {len(WEAPONS)} weapons, {len(AMMO)} ammo, {len(TILES)} key tiles -> {len(problems)} mismatch(es)")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())

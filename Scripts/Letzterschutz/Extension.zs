// Operation: Letzterschutz (Majik Monkee, 2004 / Wolf4SDL) GameExtension hooks.
class LetzterschutzGame
{
	const EXT = "LET";
	const MAPBASE = 9000;
	const MAPS = 60;

	static clearscope bool IsGame(String ext) { return ext.MakeUpper() == "LET"; }

	static clearscope int SlotOf(ParsedMap pm)
	{
		if (!pm || !IsGame(pm.extension)) { return -1; }
		return pm.mapnum - MAPBASE - 1;
	}

	static clearscope ParsedMap CurrentMap()
	{
		MapHandler h = MapHandler.Get();
		if (!h) { return null; }
		return h.curmap ? h.curmap : h.queuedmap;
	}

	static clearscope bool Playing()
	{
		ParsedMap pm = CurrentMap();
		return pm && IsGame(pm.extension);
	}
}

class LetzterschutzExtension : GameExtension
{
	override bool Handles(String ext) { return LetzterschutzGame.IsGame(ext); }

	// The weapon cheats give the game's own weapons only, not the stock ones it swaps out
	override bool CheatWeapon(String game, Class<Weapon> cls) { return String.Format("%s", cls.GetClassName()).Left(3) ~== "Let"; }
	override void ListGames(in out Array<String> exts) { exts.Push(LetzterschutzGame.EXT); }
	override bool IsDefault() { return true; }
	override String DataSet(String ext) { return LetzterschutzGame.IsGame(ext) ? LetzterschutzGame.EXT : ""; }
	override String Title(String ext) { return LetzterschutzGame.IsGame(ext) ? "Operation: Letzterschutz" : ""; }
	override String HighScorePrefix(String game) { return LetzterschutzGame.IsGame(game) ? "let_highscore_" : ""; }
	override int GameType(String ext) { return 0; }
	override int MapNumber(String ext, int slot) { return LetzterschutzGame.IsGame(ext) ? LetzterschutzGame.MAPBASE + slot + 1 : -1; }
	override bool SkipIntro(String game) { return true; }
	override bool ReadThis(String game) { return false; } // OpLetztSDL.exe has no Read This (menu) and F1 does nothing
	override int Episode(String game) { return LetzterschutzGame.IsGame(game) ? 9 : -1; } // the TC's LEVEL episode; 0 is Wolf3D Episode 1

	// LETZTER.EXE's menus (DOSBox capture): Wolf3D's reds, exactly - backdrop 0x8a0000, windows
	// filled 0x590000, edged 0x710000 above and left (also the greyed-out entries) and
	// 0xd70000 below and right. The TC's own Wolf3D look is a near match; these are exact.
	override int FadeColor(String game) { return LetzterschutzGame.IsGame(game) ? 0x8A0000 : -1; }

	override bool, Color, Color, Color WindowColors(String game)
	{
		if (!LetzterschutzGame.IsGame(game)) { return false, 0, 0, 0; }
		return true, 0x590000, 0x710000, 0xD70000;
	}

	override String IntroGraphic(String game, String which)
	{
		switch (Name(which))
		{
			case 'title': return "LETV0087";
			case 'credits': return "LETV0089";
		}
		return "";
	}

	// LETZTER.EXE's MovePWalls stops at pwallstate > 0x180 (id's is > 256), so every pushwall
	// slides three tiles; level 1's west secret needs the third
	override int PushwallMoves(String game, int setting) { return LetzterschutzGame.IsGame(game) ? 3 : setting; }

	override int DoorSound(String game, PolyobjectHandle po, bool pushwall)
	{
		if (LetzterschutzGame.IsGame(game)) { return pushwall ? 12 : 11; }
		return -1;
	}

	// Exact ceiling/floor VGA palette indices from OpLetztSDL.exe (VGAClearScreen @ 0x412990):
	// Ep 1 (slots 0..9): 0x1D / 0x19; Ep 2..4 (10..39): 0x18 / 0x19;
	// Ep 5 (40..49): 0xA0 / 0x1A; Ep 6 (50..59): mapon 2..3 (slots 52..53) 0xA0 / 0x1A, else 0x18 / 0x19.
	override int, int, String, String, bool LevelFlats(String game, ParsedMap map)
	{
		if (!LetzterschutzGame.IsGame(game)) { return -1, -1, "", "", false; }
		int slot = LetzterschutzGame.SlotOf(map);
		int ep = slot / 10;
		int mapon = slot % 10;
		if (ep == 0) { return 0x1D, 0x19, "", "", false; }
		if (ep == 4 || (ep == 5 && (mapon == 2 || mapon == 3))) { return 0xA0, 0x1A, "", "", false; }
		return 0x18, 0x19, "", "", false;
	}

	// Map stock Wolf3D menu/intermission songs to extracted AUDIOT.LET IMF tracks.
	override String Music(String game, String song)
	{
		if (!LetzterschutzGame.IsGame(game) || !song.Length()) { return ""; }
		if (song.Left(6) ~== "LETMUS") { return ""; }
		if (song ~== "NAZI_NOR" || song ~== "WONDERIN") { return "LETMUS05"; }
		if (song ~== "ENDLEVEL") { return "LETMUS07"; }
		if (song ~== "ROSTER" || song ~== "URAHERO") { return "LETMUS14"; }
		return "";
	}

	override ParsedMap StartingMap(MapHandler handler)
	{
		CVar cv = CVar.FindCVar("letzterschutz_startmap");
		String target = cv ? cv.GetString() : "";
		if (!target.Length())
		{
			if (g_modgame.Length() && !LetzterschutzGame.IsGame(g_modgame)) { return null; }
			for (int m = 0; m < handler.parsedmaps.maps.Size(); m++)
			{
				ParsedMap pm = handler.parsedmaps.maps[m];
				if (LetzterschutzGame.IsGame(pm.extension) && pm.mapnum == LetzterschutzGame.MAPBASE + 1) { return pm; }
			}
			return null;
		}
		target.Substitute("_", " ");
		int slot = target.ToInt();
		bool isNum = (slot > 0 || target == "0");
		ParsedMap start;
		for (int m = 0; m < handler.parsedmaps.maps.Size(); m++)
		{
			ParsedMap pm = handler.parsedmaps.maps[m];
			if (!LetzterschutzGame.IsGame(pm.extension)) { continue; }
			if (isNum && pm.mapnum == LetzterschutzGame.MAPBASE + slot + 1) { start = pm; break; }
			if (!isNum && pm.mapname ~== target) { start = pm; break; }
		}
		if (cv) { cv.SetString(""); }
		return start;
	}

	// Exact 4-skill _starthitpoints extracted from OpLetztSDL.exe (VA 0x438650).
	override void SetupEnemy(String game, ClassicBase mo)
	{
		if (!LetzterschutzGame.IsGame(game) || !mo) { return; }
		// The TC scales health by these per-skill values in PostBeginPlay (setting Health
		// here directly would be rescaled); skills past four use the first slot.
		if (mo is "HansGrosse" || mo is "Fettgesicht")
		{
			static const int hp[] = { 1700, 1900, 2100, 2400 };
			mo.skillhealth0 = hp[0]; mo.skillhealth1 = hp[1]; mo.skillhealth2 = hp[2]; mo.skillhealth3 = hp[3];
		}
		else if (mo is "DrSchabbs" || mo is "HitlerMech" || mo is "GretelGrosse" || mo is "Giftmacher")
		{
			static const int hp[] = { 3400, 3800, 4200, 4800 };
			mo.skillhealth0 = hp[0]; mo.skillhealth1 = hp[1]; mo.skillhealth2 = hp[2]; mo.skillhealth3 = hp[3];
		}
		else if (mo is "Hitler")
		{
			static const int hp[] = { 3800, 4200, 4600, 5200 };
			mo.skillhealth0 = hp[0]; mo.skillhealth1 = hp[1]; mo.skillhealth2 = hp[2]; mo.skillhealth3 = hp[3];
		}
		else if (mo is "Mutant")
		{
			static const int hp[] = { 45, 55, 55, 65 };
			mo.skillhealth0 = hp[0]; mo.skillhealth1 = hp[1]; mo.skillhealth2 = hp[2]; mo.skillhealth3 = hp[3];
		}
		if (skill > 3) { mo.skillhealth0 = mo.skillhealth3; }
	}

	// LET's own status bar (VGAGRAPH 86-130, Wolf3D 1.4 layout; WolfModBase/StatusBar.zs).
	// LET's three added weapons have their own pictures after the faces: napalm
	// launcher 135, Cobra gun 136, throwing knife 137.
	override bool DrawStatusBar(String game, ClassicStatusBar sb, int points, int lives)
	{
		ParsedMap pm = MapHandler.GetCurrentMap();
		if (!pm || !LetzterschutzGame.IsGame(pm.extension)) { return false; }
		int f = LetzterschutzGame.SlotOf(pm) % 10;
		Weapon w = sb.CPlayer ? sb.CPlayer.ReadyWeapon : null;
		int pic = w is "LetNapalmLauncher" ? 135 : w is "LetCobraGun" ? 136 : w is "LetThrowingKnife" ? 137 : -1;
		return WolfModStatusBar.Draw(sb, "LETV", f == 9 ? 0 : f + 1, points, lives, weaponpic: pic); // DrawLevel: mapon 9 shows 0
	}
}

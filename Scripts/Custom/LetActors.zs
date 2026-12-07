// Operation: Letzterschutz (Majik Monkee, 2004 / Wolf4SDL) custom statics and enemies.
// Reverse-engineered from OpLetztSDL.exe (_statinfo @ 0x438370, _starthitpoints @ 0x438650,
// ScanInfoPlane @ 0x414e52, SpawnBoss, SpawnFakeHitler, SpawnGnats, FirstSighting,
// KillActor, A_DeathScream, T_Shoot, A_MechaSound, A_Dormant).

class LetSolidStatic : Actor { Default { Radius 24; Height 64; +SOLID; } }
class LetDecorStatic : Actor { Default { +NOINTERACTION; } }

// --- Custom Jungle & Base Statics (tiles 76..82 -> _statinfo[53..59], sprites 496..505) ---

// Tile 76: Tricob's 4-frame animated torch (sprites 496..499 -> LTRC A..D, solid)
class LetTorch : LetSolidStatic
{
	States
	{
		Spawn:
			LTRC ABCD 4 Bright;
			Loop;
	}
}

class LetStat77 : LetSolidStatic { States { Spawn: L019 G -1; Stop; } }
class LetStat78 : LetSolidStatic { States { Spawn: L019 H -1; Stop; } }
class LetStat79 : LetSolidStatic { States { Spawn: L019 I -1; Stop; } }
class LetStat80 : LetSolidStatic { States { Spawn: L019 J -1; Stop; } }
class LetStat81 : LetDecorStatic { States { Spawn: L019 K -1 Bright; Stop; } }
class LetStat82 : LetSolidStatic { States { Spawn: L019 L -1; Stop; } }

// --- Custom Projectiles ---

class LetFireball : FakeHitlerFireBall
{
	Default { SeeSound "let/flamethrower"; }
}

// --- Custom Enemies (tiles 300..303, OpLetztSDL.exe ScanInfoPlane) ---

// Tile 300 (obclass 21, robotobj): Gyropanzer / Robot
// HP 550/650/750/850, speed 3 (0x600), 5000 pts, drops FirstAidKit (PlaceItemType 4),
// sight snd 88 (digi47), step snd 70 (digi31), shoot snd 59 (digi10), death snd 89 (digi48).
class LetRobot : ClassicBoss
{
	Default
	{
		ClassicBase.BaseSprite "LROB";
		ClassicBase.SkillHealth 550, 650, 750, 850;
		ClassicBase.ScoreAmount 5000;
		Speed 3;
		SeeSound "let/robotsight";
		AttackSound "let/bossfire";
		PainSound "let/robotstep";
		DeathSound "let/robotdeath";
		DropItem "FirstAidKit";
		+AMBUSH;
	}
	States
	{
		Spawn:
			LROB A 0;
		Spawn.Stand:
			LROB A 5
			{
				if (bDormant || bDeafandBlind || GetAge() < 2 || GameHandler.CheckFizzle()) { return; }
				A_Look();
			}
			Loop;
		Chase:
			LROB A 0 A_StartSound("let/robotstep", CHAN_BODY);
			LROB AAAAA 1 A_NaziChase();
			LROB AA 1;
			LROB BBBB 1 A_NaziChase();
			LROB C 0 A_StartSound("let/robotstep", CHAN_BODY);
			LROB CCCCC 1 A_NaziChase();
			LROB CC 1;
			LROB DDDD 1 A_NaziChase();
			Loop;
		Missile:
			LROB E 15 A_FaceTarget();
			LROB F 5 Bright A_NaziShoot();
			LROB G 5 Bright A_NaziShoot();
			LROB F 5 Bright A_NaziShoot();
			LROB G 5 Bright A_NaziShoot();
			LROB F 5 Bright A_NaziShoot();
			LROB G 5 Bright A_NaziShoot();
			LROB E 5;
			Goto Chase;
		Death:
			LROB I 0 A_DeathDrop();
			LROB I 7 A_Scream();
			LROB J 7;
			LROB K 7;
			LROB H 1 A_WolfBossDeath();
			LROB H -1;
			Stop;
	}
}

// Tile 301 (obclass 22, jeepobj): Armored Jeep
// HP 550/650/750/850, speed 3 (0x5dc), 5000 pts, drops WolfClip (PlaceItemType 13),
// sight snd 62 (digi23), shoot snd 59 (digi10), death snd 87 (digi46).
class LetJeep : ClassicBoss
{
	Default
	{
		ClassicBase.BaseSprite "LJEP";
		ClassicBase.SkillHealth 550, 650, 750, 850;
		ClassicBase.ScoreAmount 5000;
		Speed 3;
		SeeSound "let/fakesight";
		AttackSound "let/bossfire";
		DeathSound "let/jeepdeath";
		DropItem "WolfClip";
		+AMBUSH;
	}
	States
	{
		Spawn:
			LJEP A 0;
		Spawn.Stand:
			LJEP A 5
			{
				if (bDormant || bDeafandBlind || GetAge() < 2 || GameHandler.CheckFizzle()) { return; }
				A_Look();
			}
			Loop;
		Chase:
			LJEP AAAAA 1 A_NaziChase();
			LJEP AA 1;
			LJEP BBBB 1 A_NaziChase();
			LJEP CCCCC 1 A_NaziChase();
			LJEP CC 1;
			LJEP DDDD 1 A_NaziChase();
			Loop;
		Missile:
			LJEP E 15 A_FaceTarget();
			LJEP F 5 Bright A_NaziShoot();
			LJEP G 5 Bright A_NaziShoot();
			LJEP F 5 Bright A_NaziShoot();
			LJEP G 5 Bright A_NaziShoot();
			LJEP F 5 Bright A_NaziShoot();
			LJEP G 5 Bright A_NaziShoot();
			LJEP E 5;
			Goto Chase;
		Death:
			LJEP I 0 A_DeathDrop();
			LJEP I 7 A_Scream();
			LJEP J 7;
			LJEP K 7;
			LJEP H 1 A_WolfBossDeath();
			LJEP H -1;
			Stop;
	}
}

// Tile 302 (obclass 23, menaceobj): Phantom Menace
// HP 200/300/400/500, speed 4, 2000 pts, silent sight/death, fires 8 fireballs (T_FakeFire).
class LetMenace : FakeHitler
{
	Default
	{
		ClassicBase.BaseSprite "LMEN";
		ClassicBase.SkillHealth 200, 300, 400, 500;
		ClassicBase.ScoreAmount 2000;
		Speed 4;
		SeeSound "";
		DeathSound "";
		AttackSound "let/flamethrower";
	}
	States
	{
		Spawn:
			LMEN A 0;
		Spawn.Stand:
			LMEN AAAAAA 4
			{
				if (bDormant || bDeafandBlind || GetAge() < 2 || GameHandler.CheckFizzle()) { return; }
				A_LookEx(0, 0, 0, 2048, 0, "See");
			}
			Loop;
		Chase:
			LMEN AAAAA 1 A_NaziChase(chance:4);
			LMEN A 1;
			LMEN BBBB 1 A_NaziChase(chance:4);
			LMEN CCCCC 1 A_NaziChase(chance:4);
			LMEN CC 1;
			LMEN DDDD 1 A_NaziChase(chance:4);
			Loop;
		Missile:
			LMEN E 4 A_FaceTarget();
		Attack:
			LMEN EEEEEEEE 4 A_SpawnProjectile("LetFireball", 30, 0, 0);
			Goto Chase;
		Death:
			LMEN F 5;
			LMEN G 5;
			LMEN HIJ 5;
		Dead:
			LMEN K -1;
			Stop;
	}
}

// Tile 303 (obclass 26, gnatobj): Jungle Gnats
// HP 5/10/15/25, speed 2 (0x320), 0 pts, not counted as kill, T_Ghosts melee swarm,
// lies dormant for 300 Wolf tics (150 Doom tics) and resurrects via A_Dormant.
class LetGnats : ClassicNazi
{
	Default
	{
		ClassicBase.BaseSprite "LGNT";
		ClassicBase.SkillHealth 5, 10, 15, 25;
		ClassicBase.ScoreAmount 0;
		Speed 2;
		PainChance 0;
		MeleeRange 48;
		MeleeDamage 2;
		SeeSound "";
		DeathSound "";
		-COUNTKILL;
		+NOGRAVITY;
		+FLOAT;
		+SPAWNFLOAT;
		+LOOKALLAROUND;
		+ClassicBase.OptionalRotations;
	}

	int WakeHealth()
	{
		if (skill <= 0) { return 5; }
		if (skill == 1) { return 10; }
		if (skill == 2) { return 15; }
		return 25;
	}

	States
	{
		Spawn:
			LGNT A 0;
		Spawn.Stand:
			LGNT A 5
			{
				if (bDormant || bDeafandBlind || GetAge() < 2 || GameHandler.CheckFizzle()) { return; }
				A_Look();
			}
			Loop;
		Chase:
			LGNT AAAAA 1 A_NaziChase();
			LGNT BBBBB 1 A_NaziChase();
			LGNT CCCCC 1 A_NaziChase();
			LGNT DDDDD 1 A_NaziChase();
			Loop;
		Melee:
			LGNT A 5 A_CustomMeleeAttack(Random[LetGnat](1, 6), "", "", "Melee");
			Goto Chase;
		Death:
			LGNT E 5 A_NoBlocking();
			LGNT FG 5;
			LGNT H 150;
		Wake:
			LGNT H 5
			{
				if (!target || Distance2D(target) > 48.0)
				{
					A_SetSolid();
					bShootable = true;
					bCorpse = false;
					Health = WakeHealth();
					SetStateLabel("Chase");
				}
			}
			Loop;
	}
}

// --- Per-game stock-type enemy subclasses (OpLetztSDL.exe _starthitpoints + let/* sounds) ---

class LetGuard : Guard
{
	Default
	{
		ClassicBase.SkillHealth 25, 25, 25, 25;
		SeeSound "let/halt";
		AttackSound "let/nazifire";
		DeathSound "let/guarddeath";
	}
}

class LetOfficer : Officer
{
	Default
	{
		ClassicBase.SkillHealth 50, 50, 50, 50;
		SeeSound "let/spion";
		AttackSound "let/nazifire";
		DeathSound "let/neinsovas";
	}
}

class LetSS : SS // LET draws its SS at the stock WBLU positions; BlackSS uses the Lost Episodes WBLA art
{
	Default
	{
		ClassicBase.SkillHealth 100, 100, 100, 100;
		SeeSound "let/schutzad";
		AttackSound "let/ssfire";
		DeathSound "let/leben";
		DropItem "LetMachineGun";
	}
}

class LetDog : Dog
{
	Default
	{
		ClassicBase.SkillHealth 1, 1, 1, 1;
		SeeSound "let/dogbark";
		AttackSound "let/dogattack";
		DeathSound "let/dogdeath";
	}
}

class LetMutant : Mutant
{
	Default
	{
		ClassicBase.SkillHealth 45, 55, 55, 65;
		AttackSound "let/nazifire";
		DeathSound "let/mutantdeath";
	}
}

class LetHans : HansGrosse
{
	Default
	{
		ClassicBase.SkillHealth 1700, 1900, 2100, 2400;
		SeeSound "let/gutentag";
		AttackSound "let/bossfire";
		DeathSound "let/mutti";
	}
}

class LetSchabbs : DrSchabbs
{
	Default
	{
		ClassicBase.SkillHealth 3400, 3800, 4200, 4800;
		SeeSound "let/schabbssight";
		AttackSound "let/schabbsthrow";
		DeathSound "let/schabbsdeath";
	}
}

class LetFakeHitler : FakeHitler
{
	Default
	{
		ClassicBase.SkillHealth 200, 300, 400, 500;
		SeeSound "let/fakesight";
		AttackSound "let/flamethrower";
		DeathSound "let/fakedeath";
	}
	States
	{
		Missile:
			WHGT E 4 A_FaceTarget();
		Attack:
			WHGT EEEEEEEE 4 A_SpawnProjectile("LetFireball", 30, 0, 0);
			Goto Chase;
	}
}

class LetHitler : Hitler
{
	Default
	{
		ClassicBase.SkillHealth 3800, 4200, 4600, 5200;
		SeeSound "let/hitlersight";
		AttackSound "let/bossfire";
		DeathSound "let/hitlerdeath";
	}
}

class LetHitlerMech : HitlerMech
{
	Default
	{
		ClassicBase.SkillHealth 3400, 3800, 4200, 4800;
		SeeSound "let/hitlersight";
		AttackSound "let/bossfire";
		PainSound "let/mechastep";
		DeathSound "let/mechadeath";
	}
	States
	{
		Death:
			"####" H 5 A_Scream();
			"####" IJ 5;
			"####" K 0 A_SpawnItemEx("LetHitler");
			"####" K 1 A_WolfBossDeath();
			"####" K -1;
			Stop;
	}
}

class LetGretel : GretelGrosse
{
	Default
	{
		ClassicBase.SkillHealth 3400, 3800, 4200, 4800;
		SeeSound "let/gretelsight";
		AttackSound "let/nazifire";
		DeathSound "let/greteldeath";
	}
}

class LetGiftmacher : Giftmacher
{
	Default
	{
		ClassicBase.SkillHealth 3400, 3800, 4200, 4800;
		SeeSound "let/giftsight";
		AttackSound "let/missilefire";
		DeathSound "let/giftdeath";
	}
}

class LetFettgesicht : Fettgesicht
{
	Default
	{
		ClassicBase.SkillHealth 1700, 1900, 2100, 2400;
		SeeSound "let/fatsight";
		AttackSound "let/bossfire";
		DeathSound "let/fatdeath";
	}
}

// OpLetztSDL.exe Thrust: standing on plane-1 99 (EXITTILE) calls VictoryTile, the end of
// the episode (La Cucaracha, Schwarzritter)
class LetExitTile : Actor
{
	Default { +NOINTERACTION; +NOBLOCKMAP; }
	override void Tick()
	{
		Super.Tick();
		let p = players[consoleplayer].mo;
		if (!p || p.health <= 0) { return; }
		Vector2 a = ParsedMap.CoordsToGrid(p.pos.xy), b = ParsedMap.CoordsToGrid(pos.xy);
		if (int(a.x) == int(b.x) && int(a.y) == int(b.y)) { level.ExitLevel(0, false); Destroy(); }
	}
	States { Spawn: TNT1 A -1; Stop; }
}

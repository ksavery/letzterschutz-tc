// Operation: Letzterschutz (Majik Monkee, 2004 / Wolf4SDL) custom weapons, ammo, and player rules.
// Ground truth from OpLetztSDL.exe (_weaponscale @ 0x43a1f4, _attackinfo @ 0x43a0b0,
// GiveWeapon, GiveAmmo, GetBonus, GunAttack, NapalmShoot, KnifeThrow, T_BJProjectile, A_Explosion).

// --- Custom Ammo (GiveAmmo: type 1 bullets cap 250; types 2/3/4 cap 50) ---

class LetNapalmAmmo : Ammo
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 4;
		Inventory.MaxAmount 50;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 50;
		Inventory.Icon "L018Y0";
		Inventory.PickupSound "let/getammo";
		Inventory.PickupMessage "Picked up a napalm canister.";
	}
	States
	{
		Spawn:
			L018 Y -1;
			Stop;
	}
}

class LetCobraAmmo : Ammo
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 4;
		Inventory.MaxAmount 50;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 50;
		Inventory.Icon "L019A0";
		Inventory.PickupSound "let/getammo";
		Inventory.PickupMessage "Picked up armor-piercing bullets.";
	}
	States
	{
		Spawn:
			L019 A -1;
			Stop;
	}
}

class LetKnifeAmmo : Ammo
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Amount 4;
		Inventory.MaxAmount 50;
		Ammo.BackpackAmount 0;
		Ammo.BackpackMaxAmount 50;
		Inventory.Icon "L019B0";
		Inventory.PickupSound "let/getammo";
		Inventory.PickupMessage "";
	}
}

// --- Player Projectiles (T_BJProjectile + A_Explosion + A_Smoke) ---

class LetNapalmFlameTrail : Actor
{
	Default
	{
		+NOINTERACTION;
		+NOGRAVITY;
	}
	States
	{
		Spawn:
			LFTR ABCD 2 Bright;
			Stop;
	}
}

// Napalm projectile (_s_nfire1..2 -> _s_firehit1..3):
// Speed 0x2000 (16 map units/35Hz tic), direct hit US_RndT()*3, splash A_Explosion
// radius 0x26000 (152 map units), max 200 damage to enemies, max 100 to player.
class LetNapalmProjectile : Actor
{
	Default
	{
		Radius 11;
		Height 8;
		Speed 16;
		DamageFunction (Random[LetNapalm](0, 255) * 3);
		DamageType "Fire";
		Projectile;
	}

	void A_LetExplosion()
	{
		A_StartSound("let/napalmhit", CHAN_AUTO);
		double maxR = 152.0; // 0x26000 = 2.375 tiles * 64 units
		let it = BlockThingsIterator.Create(self, maxR);
		while (it.Next())
		{
			Actor mo = it.Thing;
			if (!mo || mo == self || !mo.bShootable || mo.Health <= 0) { continue; }
			double dist = Distance2D(mo);
			if (dist >= maxR) { continue; }
			double falloff = 1.0 - (dist / maxR);
			int maxDmg = mo.player ? 100 : 200;
			int dmg = int(maxDmg * falloff);
			if (dmg > 0)
			{
				mo.DamageMobj(self, target, dmg, 'Fire');
			}
		}
	}

	States
	{
		Spawn:
			BAL3 A 3 Bright A_SpawnItemEx("LetNapalmFlameTrail", 0, 0, 0, 0, 0, 0, 0, SXF_NOCHECKPOSITION);
			BAL3 B 3 Bright A_SpawnItemEx("LetNapalmFlameTrail", 0, 0, 0, 0, 0, 0, 0, SXF_NOCHECKPOSITION);
			Loop;
		Death:
			LFHT A 3 Bright A_LetExplosion();
			LFHT BC 3 Bright;
			Stop;
	}
}

// Throwing Knife projectile (_s_knife1..4):
// Speed 0x2000 (16 map units/35Hz tic), damage int(US_RndT() * 1.5), silent.
class LetThrowingKnifeProjectile : Actor
{
	Default
	{
		Radius 11;
		Height 8;
		Speed 16;
		DamageFunction (int(Random[LetKnife](0, 255) * 1.5));
		Projectile;
	}
	States
	{
		Spawn:
			WB3P ABCD 3;
			Loop;
	}
}

// --- Secret Weapons (slots 5, 6, 7; authentic VGAGRAPH status bar icons LETV0135..0137) ---

// Weapon 4: Napalm Launcher (tile 71, _weaponscale[4]=469, gives 8 napalm, sound snd 90 -> digi49)
class LetNapalmLauncher : ClassicWeapon
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Icon "LETV0135";
		Tag "Napalm Launcher";
		Inventory.PickupSound "let/getgatling";
		Inventory.PickupMessage "Picked up the Napalm Launcher!";
		Weapon.AmmoType "LetNapalmAmmo";
		Weapon.AmmoGive 8;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 5;
		Weapon.SelectionOrder 2;
		+Weapon.EXPLOSIVE;
		+ClassicWeapon.NOREFIRE;
	}
	States
	{
		Spawn:
			L018 X -1;
			Stop;
		Ready:
			LNLG A 1 A_WeaponReady();
			Loop;
		Fire:
			LNLG B 3;
			LNLG C 3 Bright
			{
				A_StartSound("let/napalmfire", CHAN_WEAPON);
				A_FireProjectile("LetNapalmProjectile", 0, true, 0, -4);
				if (player && !(player.cheats & CF_NOTARGET)) { MapHandler.ActivateFloorCode(pos.xy, self); }
			}
			LNLG D 3;
			LNLG E 3;
			LNLG A 0 A_ReFire();
			Goto Ready;
	}
}

// Weapon 5: Cobra Anti-Tank Rifle (tile 73, _weaponscale[5]=474, gives 8 AP rounds,
// GunAttack: 5x Wolf3D gun damage, sound snd 91 -> digi50)
class LetCobraGun : ClassicWeapon
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Icon "LETV0136";
		Tag "Cobra Gun";
		Inventory.PickupSound "let/getmachine";
		Inventory.PickupMessage "Picked up the Cobra Anti-Tank Rifle!";
		AttackSound "let/cobrafire";
		Weapon.AmmoType "LetCobraAmmo";
		Weapon.AmmoGive 8;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 6;
		Weapon.SelectionOrder 1;
		+ClassicWeapon.NOREFIRE;
	}

	action void A_FireCobra(double spread = 0.0)
	{
		int dmg = 0;
		Actor tgt = AimTarget();
		if (tgt)
		{
			dmg = GameHandler.WolfRandom();
			if (ClassicBase(tgt) && !ClassicBase(tgt).bActive)
			{
				dmg <<= 1;
				if (player && !(player.cheats & CF_NOTARGET)) { tgt.SetStateLabel("See"); }
			}
			Vector2 offset = tgt.pos.xy - pos.xy;
			int dx = int(abs(offset.x));
			int dy = int(abs(offset.y));
			int dist = (dx > dy ? dx : dy) / 64;
			if (dist < 2) { dmg /= 4; }
			else if (dist < 4) { dmg /= 6; }
			else
			{
				if ((GameHandler.WolfRandom() / 12) < dist) { dmg = 0; }
				else { dmg /= 6; }
			}
			// OpLetztSDL.exe GunAttack @ 0x4113d7: if (gamestate.weapon == 5) damage *= 5;
			dmg *= 5;
		}
		A_StartSound("let/cobrafire", CHAN_WEAPON);
		A_FireBullets(spread, spread, 1, dmg, "WolfPuff", FBF_NORANDOM | FBF_USEAMMO);
		if (player && !(player.cheats & CF_NOTARGET)) { MapHandler.ActivateFloorCode(pos.xy, self); }
	}

	States
	{
		Spawn:
			L018 Z -1;
			Stop;
		Ready:
			LCOB A 1 A_WeaponReady();
			Loop;
		Fire:
			LCOB B 3;
			LCOB C 3 Bright A_FireCobra(1.0);
			LCOB D 3;
			LCOB E 3;
			LCOB A 0 A_ReFire();
			Goto Ready;
	}
}

// Weapon 6: Throwing Knife (tile 75, _weaponscale[6]=479, gives 4 knives, silent,
// _attackinfo[6]: 6/10/10/10 Wolf tics = 3/5/5/5 Doom tics, sound snd 92 -> digi51)
class LetThrowingKnife : ClassicWeapon
{
	Default
	{
		Radius 20;
		Height 64;
		Inventory.Icon "LETV0137";
		Tag "Throwing Knife";
		Inventory.PickupSound "let/getammo";
		Inventory.PickupMessage "Picked up Throwing Knives.";
		Weapon.AmmoType "LetKnifeAmmo";
		Weapon.AmmoGive 4;
		Weapon.AmmoUse 1;
		Weapon.SlotNumber 7;
		Weapon.SelectionOrder 5;
		+Weapon.NOALERT;
		+ClassicWeapon.NOREFIRE;
	}
	States
	{
		Spawn:
			L019 B -1;
			Stop;
		Ready:
			LTKN A 1 A_WeaponReady();
			Loop;
		Fire:
			LTKN B 3;
			LTKN C 5
			{
				A_StartSound("let/knifethrow", CHAN_WEAPON);
				A_FireProjectile("LetThrowingKnifeProjectile", 0, true, 0, -4);
			}
			LTKN D 5;
			LTKN E 5;
			LTKN A 0 A_ReFire();
			Goto Ready;
	}
}

// --- Per-game stock weapon overrides (authentic LET digitized/AdLib sounds) ---

class LetKnife : WolfKnife
{
	Default { AttackSound "let/knife"; Weapon.SlotNumber 1; }
}

class LetPistol : WolfPistol
{
	Default { AttackSound "let/pistol"; Weapon.SlotNumber 2; }
}

class LetMachineGun : WolfMachineGun
{
	Default { AttackSound "let/machinegun"; Inventory.PickupSound "let/getmachine"; Weapon.SlotNumber 3; }
}

class LetChaingun : WolfChaingun
{
	Default { AttackSound "let/gatling"; Inventory.PickupSound "let/getgatling"; Weapon.SlotNumber 4; }
}

// --- Player Rules (OpLetztSDL.exe GiveAmmo: max bullets = 250; swap starter weapons) ---

class LetRules : EventHandler
{
	override void PlayerEntered(PlayerEvent e)
	{
		if (!LetzterschutzGame.Playing()) { return; }
		let p = players[e.PlayerNumber].mo;
		if (!p) { return; }

		// OpLetztSDL.exe GiveAmmo(amount, 1) caps bullets at 250 (0xFA).
		let clip = p.FindInventory("WolfClip");
		if (clip && clip.MaxAmount < 250) { clip.MaxAmount = 250; }

		// Swap stock WolfKnife / WolfPistol to LET versions so starter weapons play let/* sounds.
		SwapWeapon(p, "WolfKnife", "LetKnife");
		int before = clip ? clip.Amount : 0;
		bool fresh = p.FindInventory("WolfPistol") != null;
		SwapWeapon(p, "WolfPistol", "LetPistol");
		if (fresh && clip) { clip.Amount = before; } // a new life starts with STARTAMMO 8; the swap adds none
	}

	private void SwapWeapon(Actor p, Class<Weapon> oldCls, Class<Weapon> newCls)
	{
		let oldW = p.FindInventory(oldCls);
		if (!oldW || p.FindInventory(newCls)) { return; }
		bool wasReady = p.player && p.player.ReadyWeapon == oldW;
		p.GiveInventory(newCls, 1);
		p.RemoveInventory(oldW);
		oldW.Destroy();
		if (wasReady && p.player)
		{
			let nw = Weapon(p.FindInventory(newCls));
			if (nw) { p.player.ReadyWeapon = nw; p.player.PendingWeapon = WP_NOCHANGE; }
		}
	}
}

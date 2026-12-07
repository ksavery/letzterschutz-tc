// Dynamic lighting & sector shading for Operation: Letzterschutz. The TC's own
// lamps are handled by WolfModLighting; the jungle torch is Letzterschutz's own.
class LetzterschutzLights : WolfModLighting
{
	override bool Active() { return LetzterschutzGame.Playing(); }
	override String ShadeCVarName() { return "letzterschutz_shadestrength"; }

	// Ceiling lamps with a floor pool drawn in (found by their sprite rows)
	override String PoolSprites() { return "BONCA0 LIT5A0 POT1A0"; }
	override String PoolDataSet() { return "LET"; }

	override bool IsEmitter(Actor mo) { return mo is "LetTorch"; }

	override void ApplyLight(Actor mo)
	{
		if (!GameExtension.LightsOn()) { Dark(mo); return; }
		Game.AttachLight(mo, 88, 0xFF9030, (0, 0, 48));
		Boost(mo, 60, 0xFF9030, 48);
	}
}

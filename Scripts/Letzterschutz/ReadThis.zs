// Operation: Letzterschutz has no Read This: OpLetztSDL.exe's main menu lists none and F1
// does nothing in game (checked under Wine). The menu item is hidden (Extension.ReadThis)
// and F1 opens nothing.
class LetHelpMenu : HelpMenu
{
	override void Init(Menu parent, OptionMenuDescriptor desc) { InitCommon(parent, desc); }
	override void Ticker() { Close(); }
	override void Drawer() {}
}

// ====================================================================
//  UTron.UTronCommander
//  Extends Botpack.Commander so DeathMatchPlus.Login strictly enforces
//  MaxCommanders (remediating SEC-01 unauthenticated armed noclip bypass).
// ====================================================================
class UTronCommander extends Commander
    config(UTronUser);

defaultproperties
{
    MenuName="UTronCommander"
}

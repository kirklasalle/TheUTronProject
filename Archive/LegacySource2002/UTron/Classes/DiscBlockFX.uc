// ====================================================================
//  Class:  UTron.DiscBlockFX
//  Parent: UnrealShare.SpriteLightning
//
//  <Enter a description here>
// ====================================================================

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia

class DiscBlockFX extends SpriteLightning;

simulated function Timer()
{
	local RingExplosion s;
	
	if (Level.NetMode!=NM_DedicatedServer) 
	{
		s = Spawn(class'RingExplosion');
		s.drawscale*=0.50;
		s.RemoteRole = ROLE_None;
	}
}

defaultproperties
{
      Damage=10.000000
      Radius=75.000000
      EffectSound1=Sound'UTronMedia1.Disc.DSCdeflect'
}

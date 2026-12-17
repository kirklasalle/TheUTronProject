// ====================================================================
//  Class:  UTron.btrail
//  Parent: Engine.Effects
//
//  <Enter a description here>
// ====================================================================

class btrail extends Effects;

simulated function Timer()
{
	local RingExplosion s;
	//local Effects s;

	if (Level.NetMode!=NM_DedicatedServer) 
	{
		s = Spawn(class'RingExplosion');
		//s = Spawn(class'WaterRing');
		s.drawscale*=0.05;
		s.RemoteRole = ROLE_None;
		//s = (lifespan/default.lifespan);
	}	
}

auto state Explode
{
     simulated function Tick( float DeltaTime )
     {
          ScaleGlow = (lifespan/default.lifespan);
     }




}

defaultproperties
{
      LifeSpan=0.100000
      Mesh=LodMesh'UTron.Sphere'
      bUnlit=True
      LightBrightness=255
      LightSaturation=255
      LightRadius=1
}

// ====================================================================
//  Class:  UTron.JaiLaiBall2
//  Parent: Botpack.UTFlakShell
//
//  <Enter a description here>
// ====================================================================

class JaiLaiBall2 extends Projectile;

simulated function PostBeginPlay()
{
	Super.PostBeginPlay();
	Velocity = Vector(Rotation) * Speed;
	Velocity.z += 200;
	SetPhysics(PHYS_Falling);
	if ( Level.bHighDetailMode  && !Level.bDropDetail )
		SetTimer(0.05,True);
	else
		SetTimer(0.25,True);
}

simulated function Timer()
{
	local RingExplosion s;

	if (Level.NetMode!=NM_DedicatedServer)
	{
		s = Spawn(class'RingExplosion');
		s.drawscale*=0.05;
		s.RemoteRole = ROLE_None;
	}
}


function Explode(vector HitLocation, vector HitNormal)
{
	local vector start;

	HurtRadius(damage, 150, 'FlakDeath', MomentumTransfer, HitLocation);
	start = Location + 10 * HitNormal;
 	Spawn( class 'ShockExplo',, '', Start);
	//Spawn( class 'ShockExplo',, '', Start);
	Destroy();
}

defaultproperties
{
      speed=1200.000000
      Damage=70.000000
      MomentumTransfer=75000
      bNetTemporary=False
      LifeSpan=6.000000
      Mesh=LodMesh'UTron.Sphere'
      AmbientGlow=100
      bUnlit=True
      LightBrightness=255
      LightSaturation=255
      LightRadius=5
}

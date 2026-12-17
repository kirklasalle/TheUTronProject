// ====================================================================
//  Class:  UTron.EMPfield
//  Parent: UnrealI.ForceFieldProj
//
//  <Enter a description here>
// ====================================================================

class EMPfield extends ForceFieldProj;

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

var() int Charge;


	function PostBeginPlay()
	{
		Super.PostBeginPlay();
		PlaySound(SpawnSound);
		SetCollision(True,True,True);
		PlayAnim('Grow',0.2); 
		if (Charge<10) Charge = 10;
	}

Auto State Activated
{
	function Touch(Actor Other)
	{
		if ( other.isa('projectile') || other.isa('EMPulse') )
		
		{
			
			Spawn(class'ParticleBurst',,, other.location);
			other.destroy();
			PlaySound(ImpactSound);	
		}
	}

	function ProcessTouch(Actor Other, Vector HitLocation)
	{
		if ( other.isa('projectile') || other.isa('EMPulse'))
		{
			
			Spawn(class'ParticleBurst',,, other.location);
			other.destroy();
			PlaySound(ImpactSound);	
		}
	}

Begin:
	FinishAnim();
	Sleep(Charge/10);
	TweenAnim('All',0.5);
	FinishAnim();
	Destroy();
}
//================================
/*
function int ArmorAbsorbDamage(int Damage, name DamageType)
{
	local weapon EMP;
	
        if( EMP != None )
        {
		if ( DamageType != 'None' )
			
			return 0;
	}
	return Damage;
}
*/
//======================================

defaultproperties
{
      Charge=10
      ImpactSound=Sound'UTronMedia1.SFX.SFXFeedback'
      DrawScale=2.500000
      MultiSkins(1)=FireTexture'UnrealShare.Belt_fx.Damage.Pulsehit'
      CollisionRadius=60.000000
      CollisionHeight=100.000000
}

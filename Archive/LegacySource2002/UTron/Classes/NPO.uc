// ====================================================================
//  Class:  UTron.NPO
//  Parent: UTron.UTronTournamentWeapon
//
//  This is a UTron Project uscript class created and 
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZep 
//  Some code has been donated by community coders and
//  integrated by the UTron team coders - Thank you for all the help
// ====================================================================
//  Netowrk Packet OverFlow -Hacker weapon
// ====================================================================
class NPO extends UTronTournamentWeapon;



#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

var float Angle, Count;
var PBolt PlasmaBeam;

var() sound DownSound;

simulated function Destroyed()
{
	if ( PlasmaBeam != None )
		PlasmaBeam.Destroy();

	Super.Destroyed();
}

simulated function AnimEnd()
{
	if ( (Level.NetMode == NM_Client) && (Mesh != PickupViewMesh) )
	{
		//if ( AnimSequence == 'SpinDown' )
			//AnimSequence = 'Idle';
		PlayIdleAnim();
	}
}

simulated function PlayFiring(){}
simulated function PlayAltFiring(){}
function AltFire( float Value ){}

///////////////////////////////////////////////////////
state NormalFire
{
	ignores AnimEnd;

	function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
	{
		local Vector Start, X,Y,Z;
		local Pawn P;
		
		Owner.MakeNoise(Pawn(Owner).SoundDampening);
		GetAxes(Pawn(owner).ViewRotation,X,Y,Z);
		Start = Owner.Location + CalcDrawOffset() + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z; 
		Owner.MakeNoise(2.0 * P.SoundDampening);
		AdjustedAim = pawn(owner).AdjustAim(ProjSpeed, Start, AimError, True, bWarn);	
		Start = Start - Sin(Angle)*Y*4 + (Cos(Angle)*4 - 10.78)*Z;
		Angle += 1.8;
		return Spawn(ProjClass,,, Start,AdjustedAim);	
	}

	function Tick( float DeltaTime )
	{
		if (Owner==None) 
			GotoState('Pickup');
	}

	function BeginState()
	{
		Super.BeginState();
		Angle = 0;
		AmbientGlow = 200;
	}

	function EndState()
	{
		//PlaySpinDown();
		AmbientSound = None;
		AmbientGlow = 0;	
		OldFlashCount = FlashCount;	
		Super.EndState();
	}

Begin:
	Sleep(0.18);
	Finish();
}

state ClientFiring
{
	simulated function Tick( float DeltaTime )
	{
		if ( (Pawn(Owner) != None) && (Pawn(Owner).bFire != 0) )
			AmbientSound = FireSound;
		else
			AmbientSound = None;
	}

	simulated function AnimEnd()
	{
		
	}
}

///////////////////////////////////////////////////////////////
state ClientAltFiring
{
	simulated function AnimEnd()
	{
		
	}
}

state AltFiring
{
	ignores AnimEnd;

	function Tick(float DeltaTime)
	{
		
	}
	
	function EndState()
	{
		
	}

Begin:
	
}

state Idle
{
Begin:
	bPointing=False;
	if ( (AmmoType != None) && (AmmoType.AmmoAmount<=0) ) 
		Pawn(Owner).SwitchToBestWeapon();  //Goto Weapon that has Ammo
	if ( Pawn(Owner).bFire!=0 ) Fire(0.0);
	if ( Pawn(Owner).bAltFire!=0 ) AltFire(0.0);	

	Disable('AnimEnd');
	PlayIdleAnim();
}

///////////////////////////////////////////////////////////
simulated function PlayIdleAnim(){}
simulated function TweenDown(){}

defaultproperties
{
      Angle=0.000000
      Count=0.000000
      PlasmaBeam=None
      DownSound=None
      WeaponDescription="Classification: NPO "
      InstFlash=-0.150000
      InstFog=(X=139.000000,Y=218.000000,Z=72.000000)
      AmmoName=Class'Botpack.PAmmo'
      PickupAmmoCount=600
      bRapidFire=True
      FireOffset=(X=15.000000,Y=-15.000000,Z=2.000000)
      ProjectileClass=Class'UTron.DeathPacket'
      ShakeMag=135.000000
      ShakeVert=8.000000
      AIRating=0.700000
      RefireRate=7.000000
      AltRefireRate=0.990000
      MessageNoAmmo=" has no Packets."
      DeathMessage="%o ate %k's burning Packet death."
      NameColor=(R=128,B=128)
      FlashLength=0.020000
      AutoSwitchPriority=5
      InventoryGroup=2
      PickupMessage="You got a NPO"
      ItemName="NPO"
      PlayerViewOffset=(X=1.500000,Z=-2.000000)
      PickupViewMesh=LodMesh'Botpack.PulsePickup'
      bMuzzleFlashParticles=True
      MuzzleFlashMesh=LodMesh'Botpack.muzzPF3'
      MuzzleFlashScale=0.400000
      PickupSound=Sound'UnrealShare.Pickups.WeaponPickup'
      Icon=None
      Mesh=LodMesh'Botpack.PulsePickup'
      bNoSmooth=False
      SoundRadius=64
      SoundVolume=255
      CollisionRadius=32.000000
}

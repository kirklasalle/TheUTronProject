// ====================================================================
//  Class:  UTron.EMP
//  Parent: UTron.UTronTournamentWeapon
//
//  This is a UTron Project uscript class created and 
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZepperus (LedZep) Some code has been added to 
//  or donated by community coders and integrated by the 
//  UTron team coders - Thank you for all the help
//=====================================================================
//  ElectroMagnetic Pulse -Viri weapon
// ====================================================================
class EMP extends UTronTournamentWeapon;

//===========================================================================
#exec MESH IMPORT MESH=Box ANIVFILE=MODELS\Box_a.3d DATAFILE=MODELS\Box_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=Box X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=Box SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=Box SEQ=box STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=Box MESH=Box
#exec MESHMAP SCALE MESHMAP=Box X=0.1 Y=0.1 Z=0.2

var EMPfield Bpulse;
var bool ShieldActive;

function SetWeaponStay()
{
	bWeaponStay = false;
}

function float RateSelf( out int bUseAltMode )
{
	local Pawn P, E;
	local Bot O;

	O = Bot(Owner);
	if ( (O == None) || (AmmoType.AmmoAmount <=0) || (O.Enemy == None) )
		return -2;
	
	bUseAltMode = 0;
	E = O.Enemy;
	bUseAltMode = int( FRand() < 0.5 );
	for ( P=Level.PawnList; P!=None; P=P.NextPawn )
		if ( P.bIsPlayer && (P != O) && (P != E)
			&& (!Level.Game.bTeamGame || (O.PlayerReplicationInfo.Team != P.PlayerReplicationInfo.Team))
			&& (VSize(E.Location - P.Location) < 650) 
			&& (!Level.Game.IsA('TeamGamePlus') || TeamGamePlus(Level.Game).PriorityObjective(O) < 2)
			&& FastTrace(P.Location, E.Location) )
		{
			if ( VSize(E.Location - O.Location) > 500 )
				return 2.0;
			else
				return 1.0;
		}

	return 0.35;
}

// return delta to combat style
function float SuggestAttackStyle()
{
	return -1.0;
}

simulated function PlayFiring()
{		
	//PlayAnim( 'Fire', 0.3 );
	PlayOwnedSound(FireSound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
}

simulated function PlayAltFiring()
{		
	//PlayAnim( 'Reload', 0.3 );
	PlayOwnedSound(AltFireSound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
}

simulated function TweenToStill() { }
simulated function PlayShake() { }
simulated function PlayIdleAnim() { }
simulated function TweenDown() { }
simulated function PlaySelect()
{		
	//PlayAnim( 'Reload', 0.3 );
	PlayOwnedSound(ActivateSound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
}

function Fire( float Value )
{
	local Vector Start, X,Y,Z;
	local Bot B;
	local Pawn P;

	GetAxes(Rotation, X,Y,Z);
	
	if ( AmmoType == None )
	{ 
	GiveAmmo(Pawn(Owner)); 
	}
	
	if (AmmoType.UseAmmo(1))
	{
		Pawn(Owner).PlayRecoil(FiringSpeed);
		bPointing=True;
		bCanClientFire = true;
		Owner.MakeNoise(Pawn(Owner).SoundDampening);
		GetAxes(Pawn(owner).ViewRotation,X,Y,Z);
		Start = Owner.Location + CalcDrawOffset();
		Spawn(class'WeaponLight',,'',Start+X*20,rot(0,0,0));		
		Start = Start + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z; 
		AdjustedAim = pawn(owner).AdjustToss(AltProjectileSpeed, Start, AimError, True, bAltWarnTarget);
		Spawn(class'EMP_proj',,, Start,AdjustedAim);
		//GotoState('NormalFire');
		ClientFire(Value);	
		PlayFiring();
		PlayOwnedSound(FireSound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
		
		if ( (AmmoType != None) && (AmmoType.AmmoAmount<=0) ) 
		Pawn(Owner).SwitchToBestWeapon();
	}
	
	Finish();
	
}


function AltFire( float Value )
{	
local Vector Start, X,Y,Z;

	if ( AmmoType == None )	
	{ 
	GiveAmmo(Pawn(Owner));
	}

	if ( Bpulse != none )
	{
		PlayOwnedSound(Misc2Sound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
	   	Bpulse.destroy();
		Bpulse = none;
	}

	if ( Bpulse == none )
	{
		if ( AmmoType == None ) GiveAmmo(Pawn(Owner));
		if (ShieldActive)
		{
			Pawn(Owner).PlayRecoil(FiringSpeed);
			bPointing=True;
			bCanClientFire = true;
			Owner.MakeNoise(Pawn(Owner).SoundDampening);
			GetAxes(Pawn(owner).ViewRotation,X,Y,Z);
			Start = Owner.Location + CalcDrawOffset();
			Spawn(class'WeaponLight',,'',Start+X*20,rot(0,0,0));		
			Start = Start + FireOffset.X  * X + FireOffset.Y * Y + FireOffset.Z * Z  ; 
			AdjustedAim = pawn(owner).AdjustToss(AltProjectileSpeed, Start, AimError, True, bAltWarnTarget);
			Bpulse = Spawn(class'EMPfield',,'',Owner.location,rot(0,0,0));
			Bpulse.charge = 100;
			if ( pawn(owner).health <= 100 )
			{
				pawn(owner).health = pawn(owner).health -45;//cost health to use the shield
			}
			
			GotoState('AltFiring');
			ClientFire(Value);	
			PlayAltFiring();
			PlayOwnedSound(AltFireSound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
			if ( (AmmoType != None) && (AmmoType.AmmoAmount<=0) ) 
				Pawn(Owner).SwitchToBestWeapon();  //Goto Weapon that has Ammo
	
		}	

	} 
	
}



/*
state AltFiring
{
	
	function Fire(float F) 
	{
	local Vector Start, X,Y,Z;
	local Bot B;
	local Pawn P;

	GetAxes(Rotation, X,Y,Z);
	
	if ( AmmoType == None )
	//{ GiveAmmo(Pawn(Owner)); }
	
	if (AmmoType.UseAmmo(1))
	{
		Pawn(Owner).PlayRecoil(FiringSpeed);
		bPointing=True;
		bCanClientFire = true;
		Owner.MakeNoise(Pawn(Owner).SoundDampening);
		GetAxes(Pawn(owner).ViewRotation,X,Y,Z);
		Start = Owner.Location + CalcDrawOffset();
		//Spawn(class'WeaponLight',,'',Start+X*20,rot(0,0,0));		
		Start = Start + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z; 
		AdjustedAim = pawn(owner).AdjustToss(AltProjectileSpeed, Start, AimError, True, bAltWarnTarget);
		Spawn(class'EMP_proj',,, Start,AdjustedAim);
		GotoState('NormalFire');
		//ClientFire(Value);	
		PlayFiring();
		PlayOwnedSound(FireSound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
		if ( (AmmoType != None) && (AmmoType.AmmoAmount<=0) ) 
		Pawn(Owner).SwitchToBestWeapon();
		}
	
		Finish();
	}

	function AltFire(float F) 
	{
	}

	function ForceFire()
	{
		bForceFire = true;
	}

	function ForceAltFire()
	{
		bForceAltFire = true;
	}

	function AnimEnd()
	{
		Finish();
	}

Begin:
	Sleep(0.0);
	
}
*/

defaultproperties
{
      Bpulse=None
      ShieldActive=False
      AmmoName=Class'Botpack.RocketPack'
      ReloadCount=1
      PickupAmmoCount=1
      bWarnTarget=True
      bSplashDamage=True
      FiringSpeed=1.000000
      FireOffset=(X=12.000000,Y=-11.000000,Z=-6.000000)
      ShakeMag=350.000000
      ShakeTime=0.200000
      ShakeVert=7.500000
      AIRating=0.720000
      AltRefireRate=0.700000
      FireSound=Sound'UTronMedia1.SFX.SFXLaserShot03'
      AltFireSound=Sound'UTronMedia1.SFX.SFXGeneric15'
      SelectSound=Sound'UTronMedia1.SFX.SFXGeneric19'
      DeathMessage="%o was derezed by %k's %w."
      AutoSwitchPriority=9
      InventoryGroup=2
      PickupMessage="You got the EMP"
      ItemName="EMP"
      RespawnTime=60.000000
      PickupViewMesh=LodMesh'UTron.Box'
      PickupViewScale=0.750000
      ThirdPersonMesh=LodMesh'UTron.Box'
      ThirdPersonScale=0.500000
      Style=STY_Translucent
      Texture=FireTexture'UnrealShare.Belt_fx.ShieldBelt.Greenshield'
      Mesh=LodMesh'UTron.Box'
      bNoSmooth=False
      bMeshEnviroMap=True
}

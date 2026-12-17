// ====================================================================
//  Class:  UTron.EnergyORB
//  Parent: UTron.UTronTournamentWeapon
//
//  This is a UTron Project uscript class created and 
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZep 
//  Some code has been donated by community coders and
//  integrated by the UTron team coders - Thank you for all the help
// ====================================================================
//  EnergyORB - Arena weapon
// ====================================================================
class EnergyORB expands UTronTournamentWeapon;


//X=-5 Y=0 Z=-10 YAW=-70 PITCH=5 ROLL=0
//#exec MESH MODELIMPORT MESH=EnergyOrbMesh MODELFILE=models\EnergyOrb.PSK LODSTYLE=10
//#exec MESH ORIGIN X=-10 Y=15 Z=5 YAW=-70 PITCH=0 ROLL=0
//#exec ANIM IMPORT ANIMFILE=models\EnergyOrb.PSA COMPRESS=1 MAXKEYS=999999
//#exec MESHMAP SCALE X=0.1 Y=0.1 Z=0.1
//#exec MESH DEFAULTANIM MESH=EnergyOrbMesh ANIM=EnergyOrbAnims

// Animation sequences. These can replace or override the implicit (exporter-defined) sequences.
//#EXEC ANIM SEQUENCE ANIM=EnergyOrbAnims SEQ=fire STARTFRAME=0 NUMFRAMES=21 RATE=15,0000 COMPRESS=1,00 GROUP=None 
//#EXEC ANIM SEQUENCE ANIM=EnergyOrbAnims SEQ=idle STARTFRAME=21 NUMFRAMES=37 RATE=15,0000 COMPRESS=1,00 GROUP=None 

// Digest and compress the animation data. Must come after the sequence declarations.
// 'VERBOSE' gives more debugging info in UCC.log 
//#exec ANIM DIGEST ANIM=EnergyOrbAnims  //VERBOSE
//#EXEC TEXTURE IMPORT NAME=EnergyOrbTex0  FILE=TEXTURES\skin01.tga  GROUP=Skins
//#EXEC MESHMAP SETTEXTURE MESHMAP=EnergyOrbMesh NUM=0 TEXTURE=EnergyOrbTex0
// Original material [0] is [Skin] SkinIndex: 0 Bitmap: skin01.tga  Path: E:\UTron\DeadlyDisc 


//========Arm Skins=======================================================
#exec TEXTURE IMPORT NAME=energy1 FILE=Textures\energy1.PCX GROUP=Skins FLAGS=2 // Skin
//#exec MESHMAP SETTEXTURE NUM=0 TEXTURE=energy1

#exec TEXTURE IMPORT NAME=RedArm_01 FILE=Textures\RedArm_01.PCX GROUP=skins FLAGS=2     //Arm Skin test (Red)
#exec TEXTURE IMPORT NAME=BlueArm_01 FILE=Textures\BlueArm_01.PCX GROUP=skins FLAGS=2     //Arm Skin test (Blue)
#exec TEXTURE IMPORT NAME=GreenArm_01 FILE=Textures\GreenArm_01.PCX GROUP=skins FLAGS=2     //Arm Skin test (Green)
#exec TEXTURE IMPORT NAME=YellowArm_01 FILE=Textures\YellowArm_01.PCX GROUP=skins FLAGS=2     //Arm Skin test (Yellow)

//#exec MESHMAP SETTEXTURE NUM=0 TEXTURE=RedArm_01 //TLOD=30  //Arm skin test (Blue)
//#exec MESHMAP SETTEXTURE NUM=0 TEXTURE=BlueArm_01 //TLOD=30  //Arm skin test (Blue)
//#exec MESHMAP SETTEXTURE NUM=0 TEXTURE=GreenArm_01 //TLOD=30  //Arm skin test (Blue)
//#exec MESHMAP SETTEXTURE NUM=0 TEXTURE=YellowArm_01 //TLOD=30  //Arm skin test (Blue)

#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1


var bool bDebug, bReady, bReleased;
var texture TeamArmSkins[4];
var Vector Start, X,Y,Z;
var Pawn PawnOwner;
var() sound TensionSound;


// tell bot how valuable this weapon would be to use, based on the bot's combat situation
// also suggest whether to use regular or alternate fire mode

//Taken from UT_Eightball and will be modified to suite my needs   MuaHahahahaha  ;-)
function float RateSelf( out int bUseAltMode )
{
	local float EnemyDist, Rating;
	local bool bRetreating;
	local vector EnemyDir;
	local Pawn P;

	// don't recommend self if out of ammo
	if ( AmmoType.AmmoAmount <=0 )
		return -2;

	// by default use regular mode (rockets)
	bUseAltMode = 0;
	P = Pawn(Owner);
	if ( P.Enemy == None )
		return AIRating;

	// if standing on a lift, make sure not about to go around a corner and lose sight of target
	// (don't want to blow up a rocket in bot's face)
	if ( (P.Base != None) && (P.Base.Velocity != vect(0,0,0))
		&& !P.CheckFutureSight(0.1) )
		return 0.1;

	EnemyDir = P.Enemy.Location - Owner.Location; 
	EnemyDist = VSize(EnemyDir);
	Rating = AIRating;

	// don't pick rocket launcher is enemy is too close
	if ( EnemyDist < 150 )
	{
		if ( P.Weapon == self )
		{
			// don't switch away from rocket launcher unless really bad tactical situation
			if ( (EnemyDist > 230) || ((P.Health < 50) && (P.Health < P.Enemy.Health - 30)) )
				return Rating;
		}
		return 0.05 + EnemyDist * 0.001;
	}

	// increase rating for situations for which rocket launcher is well suited
	if ( P.Enemy.IsA('StationaryPawn') )
		Rating += 0.4;

	// rockets are good if higher than target, bad if lower than target
	if ( Owner.Location.Z > P.Enemy.Location.Z + 120 )
		Rating += 0.25;
	else if ( P.Enemy.Location.Z > Owner.Location.Z + 160 )
		Rating -= 0.35;
	else if ( P.Enemy.Location.Z > Owner.Location.Z + 80 )
		Rating -= 0.05;
	
		// grenades are good covering fire when retreating
		bRetreating = ( ((EnemyDir/EnemyDist) Dot Owner.Velocity) < -0.7 );
		bUseAltMode = 0;
		if ( bRetreating && (EnemyDist < 800) && (FRand() < 0.4) )
			bUseAltMode = 0;
	
	return Rating;
}


simulated event RenderOverlays( canvas Canvas )
{
	//Make the Disc in hand AND the arm have a team color
    local Pawn P;
    local texture t;
    
    P = Pawn(Owner);
    if(pawn(owner).PlayerReplicationInfo.Team !=255)
    {
      (P.weapon).multiskins[2] = TeamArmSkins[pawn(owner).PlayerReplicationInfo.Team];
    }
	/*if ( AmmoType != None )
		
//Reference	//Tex.DrawTile( 0, 0, Tex.USize, Tex.VSize, 0, 0, Textures[CurrentTexture].USize, Textures[CurrentTexture].VSize, Textures[CurrentTexture], False );
		Canvas.setpos(0,0);
		Canvas.DrawTile(Texture'Botpack.ASMDAlt_a00',0,0,0,0,0,0);*/
	
	Super.RenderOverlays(Canvas);
}
/*
simulated event RenderOverlays( canvas Canvas )
{
	if ( Weapon != None )
		Weapon.RenderOverlays(Canvas);
}
*/
simulated function TweenToStill()	{}
simulated function TweenDown()	{}
simulated function PlaySelect() 	{}

simulated function playidleanim()
{
    PlayAnim( 'idle',0.5 ,);
    if(bDebug)log("idle anim playing");
}


simulated function PlayFiring()
   {
      	if(bDebug) log("playfiring called");
	PlayOwnedSound(fireSound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
       	PlayAnim('fire',0.7 + 0.6 * fireAdjust, 0.05 );
   }


simulated function PlayAltFiring()
   {
        //PlayFiring();
      	//breleased=false;
        if(bDebug) log("playfiring called");
   	PlayOwnedSound(AltfireSound, SLOT_None,4.0*Pawn(Owner).SoundDampening);
        PlayAnim('fire',0.7 + 0.6 * fireAdjust, 0.05 );
   }

simulated function Fire( float Value )
{
  
  	if (AmmoType.UseAmmo(1))
  	{
       	 GotoState('NormalFire');
       		if ( PlayerPawn(Owner) != None )
            		PlayerPawn(Owner).ShakeView(ShakeTime, ShakeMag, ShakeVert);
          		bPointing=True;
          		PlayFiring();
       				if ( !bRapidFire && (FiringSpeed > 0) )
            			Pawn(Owner).PlayRecoil(FiringSpeed);
       		if ( bInstantHit )
            TraceFire(0.0);
    else
      //ProjectileFire(ProjectileClass, ProjectileSpeed, bWarnTarget);
      
       if ( Owner.bHidden )
            CheckVisibility();
	    
  }
}

simulated function Altfire( float Value )
{
  	if (AmmoType.UseAmmo(1))
  	{
       	 GotoState('NormalFire');
       		if ( PlayerPawn(Owner) != None )
            		PlayerPawn(Owner).ShakeView(ShakeTime, ShakeMag, ShakeVert);
          		bPointing=True;
          		PlayFiring();
       				if ( !bRapidFire && (FiringSpeed > 0) )
            			Pawn(Owner).PlayRecoil(FiringSpeed);
       		if ( bInstantHit )
            TraceFire(0.0);
    else
      //ProjectileFire(ProjectileClass, ProjectileSpeed, bWarnTarget);
      
       if ( Owner.bHidden )
            CheckVisibility();
	    
  	}
}
/////////////////////////////////////////////////////////////////////////////

simulated function bool clientfire( float Value )
{
     if ( bCanClientfire && ((Role == ROLE_Authority) || (AmmoType == None) || (AmmoType.AmmoAmount > 0)) )
     {
          if(bDebug) log("calling playfiring from clientfire in no state");
          PlayFiring();
          if ( Role < ROLE_Authority )
          {
               if(bDebug)log("going to clientfiring state from no state");
               //wGotostate('ClientFirea','begin');
	       //PlayAnim('fire',0.7 + 0.6 * fireAdjust, 0.05 );
	       //pawn(owner).PlayAnim('BlockSm',0.9);//testing
          }
          return true;
     }
     return false;
}

//---------------------------
simulated state ClientFiring
{
	simulated function AnimEnd()
	{
		AmbientSound = TensionSound;
		SoundVolume = 255*Pawn(Owner).SoundDampening;		
	}
}
//---------------------------          
///////////////////////////////////////////////////////////////////////////////
Simulated state Normalfire
{
  function fire(float F) 
  {
  
  }
  function Altfire(float F) 
  {
  
  }
  Simulated function tick(float DeltaTime)
     {
        local projectile p;
	
		//bReleased=true;
            if(bDebug)log("playing fire anim, in tick in normalfire state");
     }
  
  Begin:
  	PlayAnim('fire');
	pawn(owner).PlayAnim('BlockSm',0.9);//testing
  	// Firing delay
  	Sleep(0.9);
  	Projectilefire(ProjectileClass, ProjectileSpeed, bWarnTarget);
	
	
  FinishAnim();
  Finish();

  
}
///////////////////////////////////////////////////////
Simulated state AltFiring
{
	
    
    
    
  function fire(float F) 
  {
  
  }
  function Altfire(float F) 
  {
  
  }
  Simulated function tick(float DeltaTime)
     {
        local projectile p;
	
		//bReleased=true;
            if(bDebug)log("playing fire anim, in tick in normalfire state");
     }
  
  Begin:
  	PlayAnim('fire');
	pawn(owner).PlayAnim('BlockSm',0.9);//testing
  	// Firing delay
  	Sleep(0.9);
  	
	Start = Owner.Location + CalcDrawOffset() + fireOffset.X * X +
          fireOffset.Y * Y + fireOffset.Z * Z; 
    
    Projectilefire(ProjectileClass, ProjectileSpeed, bWarnTarget);
   /* AdjustedAim = PawnOwner.AdjustAim(ProjSpeed, Start, AimError, True, bWarn);
    newAdjustedAim = AdjustedAim;
    newAdjustedAim.Yaw += 4096;
    Spawn(ProjClass,,, Start, newAdjustedAim);
    newAdjustedAim.Yaw -= 8192;
    Spawn(ProjClass,,, Start, newAdjustedAim);
    //return Spawn(ProjClass,,, Start,AdjustedAim); 
   */
  FinishAnim();
  Finish();
 
}

Simulated function Projectile Projectilefire(class<projectile> ProjClass,
             float ProjSpeed, bool bWarn)
  {
    local Vector Start, X,Y,Z;
    local Pawn PawnOwner;

    PawnOwner = Pawn(Owner);
    Owner.MakeNoise(PawnOwner.SoundDampening);
    GetAxes(PawnOwner.ViewRotation,X,Y,Z);
    Start = Owner.Location + CalcDrawOffset() + fireOffset.X * X + 
    fireOffset.Y * Y + fireOffset.Z * Z; 
    AdjustedAim = PawnOwner.AdjustAim(ProjSpeed, Start, AimError, True, bWarn); 
    
    return Spawn(ProjClass,,, Start,AdjustedAim); 
  }

defaultproperties
{
      bDebug=False
      bReady=False
      bReleased=False
      TeamArmSkins(0)=None
      TeamArmSkins(1)=None
      TeamArmSkins(2)=None
      TeamArmSkins(3)=None
      Start=(X=0.000000,Y=0.000000,Z=0.000000)
      X=(X=0.000000,Y=0.000000,Z=0.000000)
      Y=(X=0.000000,Y=0.000000,Z=0.000000)
      Z=(X=0.000000,Y=0.000000,Z=0.000000)
      PawnOwner=None
      TensionSound=Sound'Botpack.ASMD.ImpactLoop'
      WeaponDescription="Classification: EnergyORB, a burst of power cycles or 'power surge'created bye entities in the computer world"
      AmmoName=Class'Botpack.ShockCore'
      PickupAmmoCount=1
      FireOffset=(X=50.000000,Z=-5.000000)
      ProjectileClass=Class'UTron.Energy'
      FireSound=Sound'UTronMedia1.SFX.SFXGeneric21'
      SelectSound=Sound'UTronMedia1.SFX.SFXGeneric19'
      MessageNoAmmo=" has no Energy."
      DeathMessage="%o ate %k's burning ORB death."
      NameColor=(R=128,B=128)
      AutoSwitchPriority=0
      InventoryGroup=2
      PickupMessage="You poses power for an EnergyORB"
      ItemName="EnergyORB"
      PlayerViewOffset=(X=0.000000,Z=0.000000)
      PlayerViewMesh=LodMesh'UTron.Sphere'
      PickupViewMesh=LodMesh'UTron.Sphere'
      PickupViewScale=0.200000
      ThirdPersonMesh=LodMesh'UTron.Sphere'
      ThirdPersonScale=0.120000
      StatusIcon=Texture'UTronHUD.Icons.hud_ico_orb1'
      Icon=None
      Texture=Texture'Botpack.ASMDAlt.ASMDAlt_a00'
      Skin=Texture'UTron.Skins.energy1'
      Mesh=LodMesh'UTron.Sphere'
      DrawScale=0.600000
      ScaleGlow=200.000000
      bUnlit=True
      bNoSmooth=False
      SoundRadius=64
      SoundVolume=200
      CollisionRadius=42.000000
      CollisionHeight=32.000000
      bCollideWorld=True
      bBlockActors=True
      bBlockPlayers=True
}

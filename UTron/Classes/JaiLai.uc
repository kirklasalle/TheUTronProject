// ====================================================================
//  Class:  UTron.JaiLai
//  Parent: Botpack.TournamentWeapon
//
//  This is a UTron Project uscript class created and
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZep
//  Some code has been donated by community coders and
//  integrated by the UTron team coders - Thank you for all the help
// ====================================================================
//  JaiLai -Arena weapon
// ====================================================================
class JaiLai extends UTronTournamentWeapon;

#exec MESH  MODELIMPORT MESH=JaiLaiMesh MODELFILE=models\JaiLai.PSK LODSTYLE=10
#exec MESH  ORIGIN MESH=jailaiMesh X=-10 Y=15 Z=5 YAW=-70 PITCH=0 ROLL=0//X=-5 Y=0 Z=0 YAW=-50 PITCH=0 ROLL=0 //#exec MESH  ORIGIN MESH=JaiLaiMesh X=0 Y=0 Z=0 YAW=0 PITCH=0 ROLL=0

#exec ANIM  IMPORT ANIM=JaiLaiAnims ANIMFILE=models\JaiLai.PSA COMPRESS=1 MAXKEYS=999999
#exec MESHMAP   SCALE MESHMAP=JaiLaiMesh X=0.1 Y=0.1 Z=0.1
#exec MESH  DEFAULTANIM MESH=JaiLaiMesh ANIM=JaiLaiAnims

// Animation sequences. These can replace or override the implicit (exporter-defined) sequences.
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=attack1 STARTFRAME=0 NUMFRAMES=12 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=attack2 STARTFRAME=12 NUMFRAMES=12 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=attack3 STARTFRAME=24 NUMFRAMES=12 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=catch1 STARTFRAME=36 NUMFRAMES=15 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=catch2 STARTFRAME=51 NUMFRAMES=15 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=select1 STARTFRAME=66 NUMFRAMES=7 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=select2 STARTFRAME=73 NUMFRAMES=8 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=idle1 STARTFRAME=81 NUMFRAMES=13 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=idle2 STARTFRAME=94 NUMFRAMES=27 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=idle3 STARTFRAME=121 NUMFRAMES=22 RATE=15,0000 COMPRESS=1,00 GROUP=None
#EXEC ANIM  SEQUENCE ANIM=JaiLaiAnims SEQ=still STARTFRAME=143 NUMFRAMES=2 RATE=15,0000 COMPRESS=1,00 GROUP=None

// Digest and compress the animation data. Must come after the sequence declarations.
// 'VERBOSE' gives more debugging info in UCC.log
#exec ANIM DIGEST ANIM=JaiLaiAnims


//====Arm Skins===================================
#exec TEXTURE IMPORT NAME=RedArm_01 FILE=Textures\RedArm_01.PCX //GROUP=Armskins FLAGS=2     //Arm Skin test (Red)
#exec TEXTURE IMPORT NAME=BlueArm_01 FILE=Textures\BlueArm_01.PCX //GROUP=Armskins FLAGS=2     //Arm Skin test (Blue)
#exec TEXTURE IMPORT NAME=GreenArm_01 FILE=Textures\GreenArm_01.PCX //GROUP=Armskins FLAGS=2     //Arm Skin test (Green)
#exec TEXTURE IMPORT NAME=YellowArm_01 FILE=Textures\YellowArm_01.PCX //GROUP=Armskins FLAGS=2     //Arm Skin test (Yellow)

#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiMesh NUM=0 TEXTURE=RedArm_01 TLOD=30  //Arm skin test (Red)
#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiMesh NUM=0 TEXTURE=GreenArm_01 TLOD=30  //Arm skin test (Green)
#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiMesh NUM=0 TEXTURE=YellowArm_01 TLOD=30  //Arm skin test (Yellow)
#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiMesh NUM=0 TEXTURE=BlueArm_01 TLOD=30  //Arm skin test (Blue)

//===========3RD Person View===================================================
#exec MESH IMPORT MESH=JaiLaiM ANIVFILE=MODELS\JaiLaiM_a.3d DATAFILE=MODELS\JaiLaiM_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=JaiLaiM X=25 Y=-25 Z=-14 YAW=-64	PITCH=-64
#exec MESH SEQUENCE MESH=JaiLaiM SEQ=All       STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=JaiLaiM SEQ=JaiLai3RD STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW   MESHMAP=JaiLaiM MESH=JaiLaiM
#exec MESHMAP SCALE MESHMAP=JaiLaiM X=0.4 Y=0.4 Z=0.4

//====JaiLaiSkin===================================
#exec TEXTURE IMPORT NAME=jai-lai3rd_r FILE=Textures\jai-lai3rd_r.PCX //GROUP=JaiLaikins FLAGS=2     //JAiLAi Skin test
#exec TEXTURE IMPORT NAME=jai-lai3rd_b FILE=Textures\jai-lai3rd_b.PCX //GROUP=JaiLaikins FLAGS=2     //JAiLAi Skin test
#exec TEXTURE IMPORT NAME=jai-lai3rd_g FILE=Textures\jai-lai3rd_g.PCX //GROUP=JaiLaikins FLAGS=2     //JAiLAi Skin test
#exec TEXTURE IMPORT NAME=jai-lai3rd_y FILE=Textures\jai-lai3rd_y.PCX //GROUP=JaiLaikins FLAGS=2     //JAiLAi Skin test
#exec TEXTURE IMPORT NAME=jai-lai3rd_p FILE=Textures\jai-lai3rd_p.PCX //GROUP=JaiLaikins FLAGS=2     //JAiLAi Skin test

#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiMesh NUM=1 TEXTURE=jai-lai3rd_r TLOD=30
#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiMesh NUM=1 TEXTURE=jai-lai3rd_b TLOD=30
#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiMesh NUM=1 TEXTURE=jai-lai3rd_g TLOD=30
#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiMesh NUM=1 TEXTURE=jai-lai3rd_y TLOD=30
#exec MESHMAP SETTEXTURE MESHMAP=JaiLaiM NUM=0 TEXTURE=jai-lai3rd_b TLOD=30

Var	Bool	bLoaded, bDebug;
var texture TeamArmSkins[4], TeamJaiLaiSkins[4];
var JaiLaiball JBL;
var int AttackAnimStyle, CatchAnimstyle, IdleAnimStyle; // used to select between various attack animations


// Fire Jai-Lai Ball
function Fire( float Value )
{
	local Vector Start, X,Y,Z;

	if ( AmmoType == None ) GiveAmmo(Pawn(Owner));
	if (bLoaded)
	{
		Pawn(Owner).PlayRecoil(FiringSpeed);
		bPointing=True;
		bCanClientFire = true;
		Owner.MakeNoise(Pawn(Owner).SoundDampening);
		GetAxes(Pawn(owner).ViewRotation,X,Y,Z);
		Start = Owner.Location + CalcDrawOffset();
		Start = Start + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z;
		AdjustedAim = pawn(owner).AdjustToss(AltProjectileSpeed, Start, AimError, True, bAltWarnTarget);
		JBL = Spawn(class'JaiLaiBall', Owner, , Start, AdjustedAim);
		bLoaded=False;
		ClientAltFire(Value);
		//GoToState('NormalFire');
		//Should create a state "Ready" for melee attacks?
		//GoToState('Catching');
		PlayFiring();
		//GoToState('Idle');
		GoToState('Catching');
//		Pawn(Owner).SwitchToBestWeapon();
	}
	Else Pawn(Owner).ClientMessage("NO BALL!",'CriticalEvent');
}
//----------------------------------------------------------------------
//snipped from robins Disc code
simulated function bool clientfire( float Value )
{
    if(bdebug) log(" *JaiLai* clientfire called in global state bCanclientfire, Role, ammotype:"@bCanClientFire@role@ammotype);
     if ( /*bCanClientFire &&*/ ((Role == ROLE_Authority) || (AmmoType == none) || (AmmoType.AmmoAmount > 0)) )
     {

          if(bDebug) log("**JaiLai** calling playfiring from clientfire in global state");
          PlayFiring();
          if ( Role < ROLE_Authority )
          {
               if(bDebug)log("**JaiLai** going to clientfiring state from global state on client");
               Gotostate('ClientFiring','begin');
          }
          return true;
     }
     return false;
}

simulated function bool ClientAltFire( float Value )
{
     if(bdebug) log("**JaiLai** clientaltfiring in global state called bcanClientFire = "$bcanClientFire);
     if ( bCanClientFire && ((Role == ROLE_Authority) || (AmmoType == None) || (AmmoType.AmmoAmount > 0)) )
     {
          PlayAltFiring();
          if ( Role < ROLE_Authority )
               //GotoState('Blocking');
          return true;
     }
     return false;
}


//----------------------------------------------------------------------

simulated function PlayFiring()
{
	PlayAnim('Attack1',0.7 + 0.6 * FireAdjust, 0.05 );
	//snipped the case switch from robins disc code, theanks Robin...
	/*AttackAnimStyle=((AttackAnimStyle+1)%4);  // cycle through anims for testing
	if(bDebug) log("playfiring called");
	switch(AttackAnimStyle+1)
		{ // may need to ajust rates below for different styles
		case 1: PlayAnim('Attack1',0.7 + 0.6 * FireAdjust, 0.05 ); break;
        	case 2: PlayAnim('Attack2',0.7 + 0.6 * FireAdjust, 0.05 ); break;
        	case 3: PlayAnim('Attack3',0.7 + 0.6 * FireAdjust, 0.05 ); break;
      		}
     	PlayOwnedSound(FireSound, SLOT_Misc,Pawn(Owner).SoundDampening*4.0);*/

}


simulated function PlayAltFiring()
{

	PlayAnim('Catch1',0.7 + 0.6 * FireAdjust, 0.05 );
	//snipped the case switch from robins disc code, theanks Robin...
	/*CatchAnimStyle = ( (CatchAnimStyle +1) %4);  // cycle through anims for testing
	if(bDebug) log("Catch animation called");
	switch(CatchAnimStyle +1)
		{
		case 1: PlayAnim('Catch1',0.7 + 0.6 * FireAdjust, 0.05 ); break;
        	case 2: PlayAnim('Catch2',0.7 + 0.6 * FireAdjust, 0.05 ); break;
        	}
	PlayOwnedSound(AltFireSound, SLOT_Misc,Pawn(Owner).SoundDampening*4.0);*/
}


function AltFire( float Value )
{
	local Vector Start, X,Y,Z;

	if(!bLoaded) GoToState('Catching');
	else Pawn(Owner).ClientMessage("You still have a ball!",'CriticalEvent');
	//GoToState('Idle');//testing
}


////////////////////////////////////////////////////////////
state AltFiring
{
	function EndState()
	{
	}

	function AnimEnd()
	{
	}

Begin:

}


state ClientFiring
{
}

state ClientAltFiring
{
}

state NormalFire
{
	function EndState()
	{
	}

	function AnimEnd()
	{
		Finish();
	}


Begin:

}

///////////////////////////////////////////////////////////




state catching
{
    function Tick(float DeltaTime)
    {
        if (Owner == None)
            return;
        if (JBL == None || JBL.bDeleteMe)
        {
            bLoaded = True;
            Finish();
            GotoState('Idle');
            return;
        }
        if (Pawn(Owner) != None && Pawn(Owner).bAltFire == 1 && VSize(JBL.Location - Owner.Location) < 220.0)
        {
            bLoaded = True;
            JBL.Destroy();
            JBL = None;
            PlayAltFiring();
            Finish();
            GotoState('Idle');
        }
    }
Begin:
}
//===============================
state Idle
{

	function AnimEnd()
	{
			//if ( (AnimSequence != 'Idle1') && (AmmoType.AmmoAmount > 0) )
			//bLoaded=True;
			//PlayReloading();
			//else
			//Finish();

	}
	function BeginState()
	{
	}


Begin:
	//bPointing=False;
	if ( (AmmoType != None) && (AmmoType.AmmoAmount>=0) )
		bLoaded=true;
		else
		GoToState('Catching');


	Disable('AnimEnd');
	PlayIdleAnim();




}
simulated function playidleanim()
{
	//snipped the case switch from robins disc code, thanks Robin...
	/*IdleAnimStyle =( (IdleAnimStyle +1) %4);  // cycle through anims for testing
	if(bDebug) log("Idle animations called");
	switch (IdleAnimStyle +1)
		{ // may need to ajust rates below for different styles
		case 1: PlayAnim('Idle1'  ); break;
        	case 2: PlayAnim('Idle2'  ); break;
        	case 3: PlayAnim('Idle3'  ); break;
      		}*/
}

defaultproperties
{
      bLoaded=True
      bDebug=False
      TeamArmSkins(0)=Texture'UTronDiscs.Base.RedArm_01'
      TeamArmSkins(1)=Texture'UTronDiscs.Base.BlueArm_01'
      TeamArmSkins(2)=Texture'UTronDiscs.Base.GreenArm_01'
      TeamArmSkins(3)=Texture'UTronDiscs.Base.YellowArm_01'
      TeamJaiLaiSkins(0)=Texture'UTron.jai-lai3rd_r'
      TeamJaiLaiSkins(1)=Texture'UTron.jai-lai3rd_b'
      TeamJaiLaiSkins(2)=Texture'UTron.jai-lai3rd_g'
      TeamJaiLaiSkins(3)=Texture'UTron.jai-lai3rd_y'
      JBL=None
      AttackAnimStyle=0
      catchanimstyle=0
      IdleAnimStyle=0
      WeaponDescription="Classification: JaiLai"
      PickupAmmoCount=1
      bWarnTarget=True
      bAltWarnTarget=True
      bSplashDamage=True
      FiringSpeed=1.000000
      AimError=700.000000
      ShakeMag=350.000000
      ShakeTime=0.150000
      ShakeVert=8.500000
      AIRating=0.750000
      SelectSound=Sound'UTronMedia1.SFX.SFXGeneric19'
      DeathMessage="%o was completely derezed by %k's %w."
      NameColor=(G=96,B=0)
      AutoSwitchPriority=4
      InventoryGroup=2
      PickupMessage="You have the Jai Lai."
      ItemName="JaiLai"
      PlayerViewOffset=(X=0.000000,Z=0.000000)
      PlayerViewMesh=SkeletalMesh'UTron.JaiLaiMesh'
      BobDamping=0.970000
      PickupViewMesh=LodMesh'UTron.JaiLaiM'
      ThirdPersonMesh=LodMesh'UTron.JaiLaiM'
      StatusIcon=Texture'UTronHUD.Icons.HUD_ICO_JAILAI'
      Icon=Texture'UTronHUD.Icons.HUD_ICO_JAILAI'
      Mesh=SkeletalMesh'UTron.JaiLaiMesh'
      DrawScale=0.100000
      bUnlit=True
      bNoSmooth=False
      CollisionRadius=32.000000
      CollisionHeight=23.000000
      LightBrightness=228
      LightHue=30
      LightSaturation=71
      LightRadius=14
}

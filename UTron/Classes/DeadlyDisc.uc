// ====================================================================
//  UTron
//  Identity Disc AKA DeadlyDisc
//
//  This is a UTron Project uscript class
//  Originally coded by Robin Bussell 'Malaclypse'
// ====================================================================
//  Deadly Disc -Arena weapon
// ====================================================================
class DeadlyDisc extends UTronTournamentWeapon;

#exec MESH IMPORT mesh=disc ANIVFILE=MODELS\Disc_a.3d DATAFILE=MODELS\Disc_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=disc X=0 Y=0 Z=-50 //X=0 Y=0 Z=0

#exec MESH SEQUENCE MESH=disc SEQ=All           STARTFRAME=0 NUMFRAMES=201 rate=12
#exec mesh SEQUENCE MESH=disc SEQ=BACK1         STARTFRAME=0 NUMFRAMES=5  rate=12
#exec mesh SEQUENCE MESH=disc SEQ=HOLDBACK      STARTFRAME=5 NUMFRAMES=1  rate=12
#exec mesh SEQUENCE mesh=DISC SEQ=ATTACK1       STARTFRAME=5 NUMFRAMES=6  RATE=12
#exec MESH SEQUENCE MESH=disc SEQ=BACK2         STARTFRAME=11 NUMFRAMES=5 rate=12
#exec mesh SEQUENCE MESH=disc SEQ=ATTACK2       STARTFRAME=16 NUMFRAMES=6 rate=12
#exec mesh SEQUENCE mesh=disc SEQ=BACK3         STARTFRAME=22 NUMFRAMES=5 rate=12
#exec mesh SEQUENCE mesh=disc SEQ=ATTACK3       STARTFRAME=27 NUMFRAMES=6 rate=12
#exec MESH SEQUENCE MESH=disc SEQ=BACK4         STARTFRAME=32 NUMFRAMES=5 rate=12
#exec mesh SEQUENCE MESH=disc SEQ=ATTACK4       STARTFRAME=37 NUMFRAMES=6 rate=12
#exec MESH SEQUENCE MESH=disc SEQ=BLOCKEND      STARTFRAME=44 NUMFRAMES=10 rate=15
#exec MESH SEQUENCE MESH=disc SEQ=BLOCKSTART    STARTFRAME=54 NUMFRAMES=10 rate=15
#exec MESH SEQUENCE MESH=disc SEQ=CALLDISC      STARTFRAME=64 NUMFRAMES=27 rate=12
#exec MESH SEQUENCE MESH=disc SEQ=CATCH1        STARTFRAME=91 NUMFRAMES=13 rate=12
#exec mesh SEQUENCE MESH=disc SEQ=CATCH2        STARTFRAME=104 NUMFRAMES=13 rate=12
#exec MESH SEQUENCE MESH=disc SEQ=CATCH3        STARTFRAME=117 NUMFRAMES=13 rate=12
#exec mesh SEQUENCE MESH=disc SEQ=CATCH4        STARTFRAME=130 NUMFRAMES=13 rate=12
#exec MESH SEQUENCE MESH=disc SEQ=HOLD_BLOCK    STARTFRAME=143 NUMFRAMES=1
#exec mesh SEQUENCE MESH=disc SEQ=IDLE1         STARTFRAME=144 NUMFRAMES=15 rate=11
#exec mesh SEQUENCE MESH=disc SEQ=RECOIL_BOTTOM STARTFRAME=159 NUMFRAMES=9  rate=15
#exec MESH SEQUENCE MESH=disc SEQ=RECOIL_MIDDLE STARTFRAME=168 NUMFRAMES=9  rate=15
#exec MESH SEQUENCE MESH=disc SEQ=RECOIL_TOP    STARTFRAME=177 NUMFRAMES=9  rate=15
#exec MESH SEQUENCE MESH=disc SEQ=SELECT1       STARTFRAME=186 NUMFRAMES=7  rate=10
#exec mesh SEQUENCE MESH=disc SEQ=SELECT2       STARTFRAME=193 NUMFRAMES=7  rate=10
#exec MESH SEQUENCE MESH=disc SEQ=STILL         STARTFRAME=200 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=disc MESH=disc
#exec MESHMAP SCALE MESHMAP=disc X=0.1 Y=0.1 Z=0.2
//================================================


//====Arm Skins===================================
#exec texture IMPORT NAME=RedArm_01 FILE=Textures\RedArm_01.PCX //GROUP=Armskins FLAGS=2     //Arm Skin test (Red)
#exec TEXTURE IMPORT NAME=BlueArm_01 FILE=Textures\BlueArm_01.PCX //GROUP=Armskins FLAGS=2     //Arm Skin test (Blue)
#exec TEXTURE IMPORT NAME=GreenArm_01 FILE=Textures\GreenArm_01.PCX //GROUP=Armskins FLAGS=2     //Arm Skin test (Green)
#exec TEXTURE IMPORT NAME=YellowArm_01 FILE=Textures\YellowArm_01.PCX //GROUP=Armskins FLAGS=2     //Arm Skin test (Yellow)

#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=2 TEXTURE=RedArm_01 TLOD=30  //Arm skin test (Red)
#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=2 TEXTURE=GreenArm_01 TLOD=30  //Arm skin test (Green)
#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=2 TEXTURE=YellowArm_01 TLOD=30  //Arm skin test (Yellow)
#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=2 TEXTURE=BlueArm_01 TLOD=30  //Arm skin test (Blue)

//====Disc Skin===================================
#exec TEXTURE IMPORT NAME=metalDisc_01 FILE=Textures\metalDisc_01.PCX //GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=RedDisc_01 FILE=Textures\RedDisc_01.PCX //GROUP=skins FLAGS=2     //disc skin test (Red)
#exec texture IMPORT NAME=BlueDisc_01 FILE=Textures\BlueDisc_01.PCX //GROUP=skins FLAGS=2     //disc skin test (Blue)
#exec TEXTURE IMPORT NAME=GreenDisc_01 FILE=Textures\GreenDisc_01.PCX //GROUP=skins FLAGS=2     //disc skin test (Green)
#exec TEXTURE IMPORT NAME=YellowDisc_01 FILE=Textures\YellowDisc_01.PCX //GROUP=skins FLAGS=2     //disc skin test (Yellow)
//#exec TEXTURE IMPORT NAME=PurpleDisc_01 FILE=Textures\PurpleDisc_01.PCX //GROUP=skins FLAGS=2     //disc skin test (Yellow)

#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=1 TEXTURE=RedDisc_01 TLOD=30 //disc skin test (Red)
#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=1 TEXTURE=BlueDisc_01 TLOD=30 //disc skin test (Blue)
#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=1 TEXTURE=GreenDisc_01 TLOD=30 //disc skin test (Green)
#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=1 TEXTURE=YellowDisc_01 TLOD=30 //disc skin test (Yellow)
//#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=1 TEXTURE=PurpleDisc_01 TLOD=30
#exec MESHMAP SETTEXTURE MESHMAP=disc NUM=1 TEXTURE=metalDisc_01 TLOD=30


//====World Mesh===================================
#exec MESH IMPORT MESH=DiscPickup ANIVFILE=MODELS\pickup_a.3d DATAFILE=MODELS\pickup_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=DiscPickup X=-300 Y=64 Z=0 Roll=64 Yaw=-30
#exec MESH SEQUENCE MESH=DiscPickup SEQ=All                      STARTFRAME=0 NUMFRAMES=3
#exec MESH SEQUENCE MESH=DiscPickup SEQ=pickup                   STARTFRAME=0 NUMFRAMES=3
#exec MESHMAP SCALE MESHMAP=DiscPickup X=0.1 Y=0.1 Z=0.2

#exec TEXTURE IMPORT NAME=RedDisc_01 FILE=Textures\RedDisc_01.PCX GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=BlueDisc_01 FILE=Textures\BlueDisc_01.PCX GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=GreenDisc_01 FILE=Textures\GreenDisc_01.PCX GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=YellowDisc_01 FILE=Textures\YellowDisc_01.PCX GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=metalDisc_02 FILE=Textures\metalDisc_02.PCX GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=metalDisc_01 FILE=Textures\metalDisc_01.PCX GROUP=Skins TOD=30

#exec MESHMAP SETTEXTURE MESHMAP=DiscPickup NUM=1 TEXTURE=RedDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=DiscPickup NUM=1 TEXTURE=BlueDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=DiscPickup NUM=1 TEXTURE=GreenDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=DiscPickup NUM=1 TEXTURE=YellowDisc_01
#exec MESHMAP SETTEXTURE MESHMAP=DiscPickup NUM=1 TEXTURE=metalDisc_02
#exec MESHMAP SETTEXTURE MESHMAP=DiscPickup NUM=1 TEXTURE=metalDisc_01

//====Crosshair textures=======================================================
#exec TEXTURE IMPORT NAME=UTronXhair003_lvl01 FILE=Textures\UTronXhair003_lvl01.PCX //GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=UTronXhair003_lvl02 FILE=Textures\UTronXhair003_lvl02.PCX //GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=UTronXhair003_lvl03 FILE=Textures\UTronXhair003_lvl03.PCX //GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=UTronXhair003_lvl04 FILE=Textures\UTronXhair003_lvl04.PCX //GROUP=Skins TLOD=30
#exec texture IMPORT NAME=UTronXhair003_lvl05 FILE=Textures\UTronXhair003_lvl05.PCX //GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=UTronXhair003_lvl06 FILE=Textures\UTronXhair003_lvl06.PCX //GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=UTronXhair003_lvl07 FILE=Textures\UTronXhair003_lvl07.PCX //GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=UTronXhair003_lvl08 FILE=Textures\UTronXhair003_lvl08.PCX //GROUP=Skins TLOD=30
#exec TEXTURE IMPORT NAME=UTronXhair003_lvl09 FILE=Textures\UTronXhair003_lvl09.PCX //GROUP=Skins TLOD=30
//===========================================================

//====Audio and Texture Package Import=============
#exec OBJ LOAD FILE=..\Sounds\UTronAIvoice.uax PACKAGE=UTronAIvoice
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1
#exec OBJ LOAD FILE=..\Textures\UTroncrosses.utx PACKAGE=UTroncrosses.crosses
//#exec OBJ LOAD FILE=..\Textures\UTronDiscs.utx PACKAGE=UTronDiscs


var bool bReleased, bPendinglock, bDiscaway,bDebug;
var Actor LockedTarget, newTarget, OldTarget;

var vector amplitudes,phases,frequencies;
var   DiscFlying disc;
var Weapon DeadlyDisc;
var float lock_check_interval, fast_Lock_check, dv_per_lock;
var int locklevel,locklevel2; //used to increase seeking ability as crosshairs are held on target
var texture crosses[11];

var texture TeamProjSkins[5], TeamArmSkins[5], TeamDiscSkins[5];
var pickup SlapBackr, WrapBlockr, GridSnapr, Muxr,DMPr;
var int clones; // number of discs to clone in flight if mux is activated
var int AttackAnimStyle, catchanimstyle, blockanimstyle; // used to select between various attack animations
var int multidiscs; // number of discs that can be launched in a row.
var sound ThrowSound, CatchingSound;

var() travel int TimeAway; //Time disc has been away in flight
var() travel int TimeHeld; //Time disc has been held by bot


replication
{
 reliable if(bNetOwner && role==ROLE_authority)
                  locklevel2,bDiscaway,Lockedtarget;
}

//==========================================================
//Just want to test out some AI, Mainly to make them block. Bots should Throw,
//Call disc back, Block, and Lock targets I will be tweeking this a little more
//but, will do a serious algorythm for Disc weapon logic
//
//TODO-
//maybe use counter for # of blocks and throws. If too many blocks increase AIrating
//if too many throws, increase freaquency of CheckTarget();...?
// -KAL

//This function tells a bot how valuable this weapon would be to use, based on
//the bot's combat situation, it also suggest whether to use regular or alternate
//fire mode
//=-Still Testing methods-=//
//==========================================================
function float RateSelf( out int bUseAltMode )
{
    local float EnemyDist, Rating;
    local bool bRetreating, bFiredShot;
    local vector EnemyDir;
    local Pawn P;

    //
    bUseAltMode = 0;
    P = Pawn(Owner);
    if( (deadlydisc(P.Weapon).isinstate('discaway')) || (TimeAway >= int (FRand()< 10.3)) )
    	//bUseAltMode = int( FRand() < 3.5 );
	//bUseAltMode = 1;

    if ( P.Enemy == None )
        return AIRating;

   if ( (P != None ) || (deadlydisc(P.Weapon).isinstate('discaway')) && (FRand() < 0.8) )
        bUseAltMode = 1;

        else
        CheckTarget();
            if ( !bPendingLock )
                bUseALtMode = 0;

        bRetreating = ( ((EnemyDir/EnemyDist) Dot Owner.Velocity) < -0.7 );
        bUseAltMode = 1;
        if ( bRetreating && (EnemyDist < 400) && (FRand() < 0.8) )
            //CheckTarget();
                //if ( !bPendingLock )
                    bUseAltMode = 0;

    //And get smarter  =)
    return Rating;

    if ( (P.Base != None) && (P.Base.Velocity != vect(0,0,0))
        && !P.CheckFutureSight(0.1) )
		CheckTarget();	// testing
            if ( !bPendingLock )//
                bUseALtMode = 0;//
        return 0.1;

    EnemyDir = P.Enemy.Location - Owner.Location;
    EnemyDist = VSize(EnemyDir);
    Rating = AIRating;

    if ( P.Enemy.IsA('StationaryPawn') )
        CheckTarget();
         if ( !bPendingLock )
		bUseALtMode = 0;
                     Rating += 0.4;

    if ( Owner.Location.Z > P.Enemy.Location.Z + 120 )
        CheckTarget();
            if ( !bPendingLock )
                bUseALtMode = 0;
            		Rating += 0.25;

    if ( P.Enemy.Location.Z > Owner.Location.Z + 160 )
        Rating -= 0.35;
    else if ( P.Enemy.Location.Z > Owner.Location.Z + 80 )
        Rating -= 0.05;


/*
    //==========================================================
    // Don't  launch Disc if enemy is too Far
    if ( EnemyDist > 1000 )
    {
        if ( P.Weapon == self )
        {

        //==========================================================
            // Don't switch away from Disc unless really bad tactical situation
            if ( (EnemyDist < 200) || ((P.Health < 50) && (P.Health < P.Enemy.Health - 30)) )
                return Rating;
        }
        return 0.09 + EnemyDist * 0.001;
    }
*/


}

/* //=========================//SAVE BELOW for TESTING//
function float RateSelf( out int bUseAltMode )
{
    local float EnemyDist, Rating;
    local bool bRetreating, bFiredShot;
    local vector EnemyDir;
    local Pawn P;

    //----------------------------------------------------------
    //Ammo
    //Ammo is never out for the DeadlyDisc! I haven't fully tested this bug but,
    //the bots seemed confused when this "wasn't" commented out, dunno why?

    //if ( AmmoType.AmmoAmount <=0 )
        //return -2;

    //----------------------------------------------------------
    //THROW DISC
    //Dy default, use regular mode (Throw Disc) but, we also need
    //For now the bots will check every 3.5 ticks and randomly
    //decide to call the Disc back.
    bUseAltMode = 0;
    P = Pawn(Owner);
    //bUseAltMode = int( FRand() < 3.5 );
    //if ( P.Enemy == None )
    //    return AIRating;

	if ( (TimeHeld >= int(FRand()<10.5)) ) //(!P.CheckFutureSight(0.1)) ||
		bUseALtMode = 0;
   //Testing, I don't really know if this is making them throw more or not
        else
        CheckTarget();
            if ( !bPendingLock )
                bUseALtMode = 0;
	return AIRating;

	//----------------------------------------------------------
    	//BLOCKING
    	if ( (P != None ) || (deadlydisc(P.Weapon).isinstate('discaway')) )
		bUseAltMode = 1;
    	else
	// Disc Blocking is good when retreating & Taget locking at a distance.
        bRetreating = ( ((EnemyDir/EnemyDist) Dot Owner.Velocity) < -0.7 );
        bUseAltMode = 1;
        //And get smarter  =)
    		return Rating;

    //----------------------------------------------------------
    //CALL BACK
    If (TimeAway >= int (FRand()< 5.3) )
	bUseALtMode = 0;

    //----------------------------------------------------------
    //if standing on a lift, make sure Player is not about to
    //go around a corner and lose sight of target
    if ( (P.Base != None) && (P.Base.Velocity != vect(0,0,0))
        && !P.CheckFutureSight(0.1) )
        return 0.1;

    EnemyDir = P.Enemy.Location - Owner.Location;
    EnemyDist = VSize(EnemyDir);
    Rating = AIRating;


    //----------------------------------------------------------
    // increase rating for situations in which the DeadlyDisc is well suited
    if ( P.Enemy.IsA('StationaryPawn') )
        CheckTarget();
         if ( !bPendingLock )
                     Rating += 0.4;

    //----------------------------------------------------------
    // Discs are good if higher than enemy
    if ( Owner.Location.Z > P.Enemy.Location.Z + 120 )
        CheckTarget();
            if ( !bPendingLock )
                bUseALtMode = 0;
            Rating += 0.25;

    //Not so good if lower than Enemy
    if ( P.Enemy.Location.Z > Owner.Location.Z + 160 )
        Rating -= 0.35;
    else if ( P.Enemy.Location.Z > Owner.Location.Z + 80 )
        Rating -= 0.05;

}
*/
//==============================================================

/*
function float SuggestAttackStyle()
{

    local float EnemyDist;

    if ( !bPendingLock )
        return -0.6;

    EnemyDist = VSize(Pawn(Owner).Enemy.Location - Owner.Location);
    if ( EnemyDist < 700 )
        return 1.0;
    else
        return -0.2;

    //return 0.2;
    return -1.0;
}
*/

function float SuggestAttackStyle()
{
	if ( !bPendingLock )
		return 0.1;
	else
    		return -1.0;
}

function float SuggestDefenseStyle()
{
    return -1.0;
}

simulated event RenderOverlays( canvas Canvas )
{
	//Make the Disc in hand AND the arm have a team color
    local Pawn P;
    P = Pawn(Owner);
    if(pawn(owner).PlayerReplicationInfo.Team !=255)
    {
      (P.weapon).multiskins[2] = TeamArmSkins[pawn(owner).PlayerReplicationInfo.Team];
      (P.weapon).multiskins[1] = TeamDiscSkins[pawn(owner).PlayerReplicationInfo.Team];
    }
	Super.RenderOverlays(Canvas);
}

//================================================
simulated function playidleanim()
{

    if (frand() < 0.2 ) playanim('idle1',0.1);
    else playanim('still', 0.01);
    if(bDebug)log("**Disc**  idle anim playing time = "$level.timeseconds@self);
    if(bdebug)log("**Disc**  state is "$self.getstatename());
}


simulated function PlayBlockRecoil( float z)
{
     local float Height;

     Height = Owner.CollisionHeight;
     // normalise Z to player location
     z = z - owner.location.Z;
     if(z > 0.5* height) playanim('RECOIL_TOP',1,0.25);
       else if (z > -0.5* height) playanim('RECOIL_BOTTOM',1,0.25);//need to change this
     else playanim('RECOIL_MIDDLE',1,0.25);
}
/*
//==============================================
simulated function PostRender( canvas Canvas )
{

     //-------------------
      local Pawn P;
    P = Pawn(Owner);
    if(pawn(owner).PlayerReplicationInfo.Team !=255)
    {
      (P.weapon).multiskins[2] = TeamArmSkins[pawn(owner).PlayerReplicationInfo.Team];
      (P.weapon).multiskins[1] = TeamDiscSkins[pawn(owner).PlayerReplicationInfo.Team];
    }
	Super.RenderOverlays(Canvas);
     //-------------------




     local float XScale;
     local texture cross;
     bOwnsCrossHair = bLockedOn;
     if ( bOwnsCrossHair )
     {
          // if locked on, draw special crosshair
          cross = crosses[locklevel-1];
          //log(cross);
          //log(locklevel);
          XScale = FMax(1.0, Canvas.ClipX/640.0);
          Canvas.SetPos(0.5 * (Canvas.ClipX - cross.USize * XScale), 0.5 * (Canvas.ClipY - cross.VSize * XScale));
          Canvas.Style = ERenderStyle.STY_Normal;
          Canvas.DrawIcon(cross, 1.0);
          Canvas.Style = 1;

	Super.PostRender(Canvas);

     }
}
*/
//==============================================

function Actor CheckTarget()
{
     local Actor ETarget;
     local Vector Start, X,Y,Z;
     local float bestDist, bestAim;
     local Pawn PawnOwner;
     local rotator AimRot;
     local int diff;
     if(bdebug) log(" *disc* checktarget called");
     PawnOwner = Pawn(Owner);
     bPointing = false;
     if ( Owner.IsA('PlayerPawn') )
     {
          GetAxes(PawnOwner.ViewRotation,X,Y,Z);
          Start = Owner.Location + CalcDrawOffset() + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z;
          bestAim = 0.93;
          ETarget = PawnOwner.PickTarget(bestAim, bestDist, X, Start);
     }
     else if ( PawnOwner.Enemy == None )
          return None;
     else if ( Owner.IsA('Bot') && Bot(Owner).bNovice )
          return None;
     else if ( VSize(PawnOwner.Enemy.Location - PawnOwner.Location) < 3000 )
     {
          Start = Owner.Location + CalcDrawOffset() + FireOffset.Z * vect(0,0,1);
          AimRot = rotator(PawnOwner.Enemy.Location - Start);
          diff = abs((AimRot.Yaw & 65535) - (PawnOwner.Rotation.Yaw & 65535));
          if ( (diff > 7200) && (diff < 58335) )
               return None;
          // check if can hold lock
          if ( !bPendingLock ) //not already locked
          {
               AimRot = rotator(PawnOwner.Enemy.Location + (3 - PawnOwner.Skill) * 0.3 * PawnOwner.Enemy.Velocity - Start);
               diff = abs((AimRot.Yaw & 65535) - (PawnOwner.Rotation.Yaw & 65535));
               if ( (diff > 16000) && (diff < 49535) )
                    return None;
          }

          // check line of sight
          ETarget = Trace(X,Y, PawnOwner.Enemy.Location, Start, false);
          if ( ETarget != None )
               return None;

          return PawnOwner.Enemy;
     }
     bPointing = (ETarget != none);
     Return ETarget;
}



function Projectile ProjectileFire(class<projectile> ProjClass, float ProjSpeed, bool bWarn)
{
     local Vector Start, X,Y,Z;
     if(bDebug)log("**disc** start of projfire in trondisc");
     Owner.MakeNoise(Pawn(Owner).SoundDampening);
     GetAxes(Pawn(owner).ViewRotation,X,Y,Z);
     Start = Owner.Location + CalcDrawOffset() + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z;
     AdjustedAim = pawn(owner).AdjustAim(ProjSpeed, Start, AimError, True, bWarn);
     //if(Overclockr !=none) OverClocker(overclockr).usecharge(1);
     return Spawn(ProjClass,owner,, Start,AdjustedAim);
}

simulated function PlaySelect()
{

	bForceFire = false;
	bForceAltFire = false;
	bCanClientFire = false;
	if ( !IsAnimating() || (AnimSequence != 'Select') )
		if (frand() < 0.2 ) playanim('Select1');
       else playanim('Select2');
		//PlayAnim('Select1',1.0,0.0);
	Owner.PlaySound(SelectSound, SLOT_Misc, Pawn(Owner).SoundDampening);

}
simulated function TweenDown()
{
	/*
	if ( IsAnimating() && (AnimSequence != '') && (GetAnimGroup(AnimSequence) == 'Select') )
		TweenAnim( AnimSequence, AnimFrame * 0.4 );
	else
		PlayAnim('Down', 1.0, 0.05);
	*/
}


simulated function PlayFiring()
{
    bReleased=False;
    // AttackAnimStyle=rand(4)+1; //select an attack animation to play this time
    AttackAnimStyle=((AttackAnimStyle+1)%4);  // cycle through anims for testing
    if(bDebug) log("** disc** playfiring called");

    switch(AttackAnimStyle+1)
      { // may need to ajust rates below for different styles
        // plays an 'arm pulled back ready to throw' animation
        case 1: PlayAnim('BACK1',0.7 + 0.6 * FireAdjust, 0.05 ); break;
        case 2: PlayAnim('BACK2',0.7 + 0.6 * FireAdjust, 0.05 ); break;
        case 3: PlayAnim('BACK3',0.7 + 0.6 * FireAdjust, 0.05 ); break;
        case 4: PlayAnim('BACK4',0.7 + 0.6 * FireAdjust, 0.05 ); break;
      }
     // better sound needed here: PlayOwnedSound(class'Razor2'.Default.SpawnSound, SLOT_None,4.2);
}

simulated function bool clientfire( float Value )
{

    if(bdebug) log(" *disc* clientfire called in global state bCanclientfire, Role, ammotype:"@bCanClientFire@role@ammotype);
     if ( /*bCanClientFire &&*/ ((Role == ROLE_Authority) || (AmmoType == none) || (AmmoType.AmmoAmount > 0)) )
     {

          if(bDebug) log("**disc** calling playfiring from clientfire in global state");
          PlayFiring();
          if ( Role < ROLE_Authority )
          {
               if(bDebug)log("**disc** going to clientfiring state from global state on client");
               Gotostate('ClientFiring','begin');
          }
          return true;
     }
     return false;
}

simulated function bool ClientAltFire( float Value )
{
     if(bdebug) log("**disc** clientaltfiring in global state called. bcanClientFire = "$bcanClientFire);
     if (/* bCanClientFire && */ ((Role == ROLE_Authority) || (AmmoType == None) || (AmmoType.AmmoAmount > 0)) )
     {
          PlayAltFiring();
          if ( Role < ROLE_Authority )
               GotoState('Blocking');
	  return true;
     }
     return false;
}


simulated function Fire( float Value )
{
         if(bdebug) log(" *disc* fire called in global state" );
          GotoState('NormalFire','begin');
          bPointing=True;
          bCanClientFire = true;
          pawn(owner).playrecoil(FiringSpeed);
          ClientFire(Value);
}

simulated function PlayAltFiring()
{
 if(bDebug)log("**disc** playaltfiring(base state) called");
 PlayAnim('BlockStart');
}

//simulated function AltFire( float value )
simulated function AltFire( float value )
{
  if(bdebug) log("altfire(base) called");
   bCanClientFire = true;
  PlayAltFiring();
  GotoState('Blocking','begin');
}


state Pickup
{


 simulated function   beginstate()
 {
    PlayAnim('Select2');//======testing
    //get rid of flying disc if weapon tossed (when player dies forinstance)
    if(disc !=none) disc.destroy();
 }
}


///////////////////////////////////////////////////////
auto simulated State idle
{
simulated function Timer()
     {
          //log(" *disc* timer called ");
          gridsnapr=gridsnap(pawn(owner).FindInventoryType(class'gridsnap'));
          if(GridSnapr!=none && utrontournamentpickup(GridSnapr).dockslot!=-1)
            {
              if(bdebug) log(" *Disc*   we have a gridsnap!");
              lock_check_interval = 0.1;
              fast_lock_check = 0.1;
            }
          else
            {
              lock_check_interval = default.lock_check_interval;
              fast_lock_check = default.fast_lock_check;
            }

          newTarget = CheckTarget();
          if ( NewTarget == OldTarget )
          {
               LockedTarget = NewTarget;
               if (LockedTarget != None)
               {
                    if(bdebug) log(" *disc* locktarget is "$lockedtarget);
                    bLockedOn=True;
                    Lock_check_interval = fast_lock_check;
                    locklevel++;
                    charge=locklevel;
                    if (locklevel > 10) locklevel=10;
                    if(role==role_authority)
                      {
                        locklevel2=locklevel;
                        log(" ******************************locklevel2 assigned! "@locklevel2);
                      }
                    //Owner.MakeNoise(Pawn(Owner).SoundDampening);
                    //Owner.PlaySound(Misc1Sound, SLOT_None,Pawn(Owner).SoundDampening);
		            playsound(sound'UTronMedia1.SFX.SFXGeneric18');
                    if ( (Pawn(LockedTarget) != None) && (FRand() < 0.7) )
                         Pawn(LockedTarget).WarnTarget(Pawn(Owner), ProjectileSpeed, vector(Pawn(Owner).ViewRotation));
                    if ( bPendingLock )
                    {
                         OldTarget = NewTarget;
                         Pawn(Owner).bFire = 0;
                         return;
                    }
               }
          }
          else if( (OldTarget != None) && (NewTarget == None) )
          {
               Owner.PlaySound(Misc2Sound, SLOT_None,Pawn(Owner).SoundDampening);
               bLockedOn = False;
               Lock_check_interval=default.lock_check_interval;
               locklevel=0;
          }
          else
          {
               LockedTarget = None;
               bLockedOn = False;
          }
          OldTarget = NewTarget;
          bPendingLock = false;
          settimer(lock_check_interval,true);
          //twiddle fingers a bit  every now and then
          if (frand() < 0.05 && !bAnimFinished) playanim('idle1');
     }



Begin:
     if(bdebug ) log("**disc** entering idle state");
     playidleanim();
     disable('animend');
     if (Pawn(Owner).bFire!=0) Fire(0.0);
     if (Pawn(Owner).bAltFire!=0) AltFire(0.0);
     bPointing=False;
     OldTarget = CheckTarget();
     SetTimer(Lock_Check_interval,True);   // check lock on every 2.5 secs
     LockedTarget = None;
     bLockedOn = false;
PendingLock:
     if ( bPendingLock )
          bPointing = true;
     if ( TimerRate <= 0 )
          SetTimer(1.0, true);


}


////////////////////////////////////////////////////////////
simulated state NormalFire
{

     function forceFire()
     {
          bForceFire = true;
     }

     function forceAltFire()
     {
          bForceAltFire = true;
     }

     function Fire(float F)
     {
     }
     function AltFire(float F)
     {

     }

     simulated function AnimEnd()
     {
       local int discount;
       local discflying discbackup; //ugly ugly....
       if (disc !=none) discbackup=disc; //save master disc (first disc to be thrown) reference
       disc = DiscFlying(ProjectileFire(ProjectileClass, ProjectileSpeed, bWarnTarget));

       if (disc !=none)

       {
          if(pawn(owner).PlayerReplicationInfo.Team !=255)  //quick hack.. still need to put this elsewhere really
          disc.multiskins[1]=TeamProjSkins[pawn(owner).PlayerReplicationInfo.Team];
          disc.setphases(phases);
          disc.setfreqs(frequencies);
          disc.amplitudes=amplitudes;
	  if(bLockedon)
            {
              disc.seektarget=LockedTarget;
              disc.maxdv = disc.maxdv + (dv_per_lock * locklevel);
              // make disc accellerate towards target more when lock held longer
            }
          muxr=mux(pawn(owner).FindInventoryType(class'mux'));
          if(muxr !=none)
          for(discount = clones;(muxr.usecharge(1)>0)&&( discount>0);discount --) disc.muxed++;
       }
       if( multidiscs < default.multidiscs )
        {
          //need to tell this disc that it is a clone so it knows to switch to returning mode when
          //the first one does
          disc.bClone =true;
          disc.leader = discbackup;
          disc=discbackup;
        }
       finish();
       DMPr=DMP(pawn(owner).FindInventoryType(class'DMP'));
       if(DMPr != none && multidiscs >=1)
         {
           if( DMPr.usecharge(1) >0 )
             {
               multidiscs --;
               gotostate('idle');
             }
           else gotostate('discaway');
         }

         else gotostate('discaway');
     }

     simulated function tick(float DeltaTime)
     {
         if (bReleased == FALSE && pawn(Owner).bFire==0)
         {
            bReleased=true;
            if(bDebug)log("**disc** playing fire anim, in tick in normalfire state");
            switch(AttackAnimStyle+1)
              {
               case 1: PlayAnim( 'Attack1', 2.0 * FireAdjust, 0.05 ); break;
               case 2: PlayAnim( 'Attack2', 2.0 * FireAdjust, 0.05 ); break;
               case 3: PlayAnim( 'Attack3', 2.0 * FireAdjust, 0.05 ); break;
               case 4: PlayAnim( 'Attack4', 2.0 * FireAdjust, 0.05 ); break;
              }
         }
     }

Begin:
     Disable('AnimEnd');
     Disable('Tick');
   if (bdebug)  Log("**disc** entered normalfiring state");
     //----------------
 //   if(bdebug) log("**disc** entering state discaway");
   loopanim('Holdback');
   ThirdPersonScale=0.001;
   bDiscAway=true;
   //-------------------
     Finishanim();
     Enable('Tick');
     Enable('AnimEnd');
}
///////////////////////////////////////////////////////////////////////////
simulated state ClientFiring
{
     simulated function bool ClientFire(float Value)
     {
          return false;
     }

     simulated function bool ClientAltFire(float Value)
     {
          return false;
     }

     simulated function Fire(float F)
     {
     }

     simulated function AltFire(float F)
     {
     }

   /*  simulated function AnimEnd()
     {
          if ( (Pawn(Owner) == None)
               || ((AmmoType != None) && (AmmoType.AmmoAmount <= 0)) )
          {
               PlayIdleAnim();
               GotoState('idle');
          }
          else if ( !bCanClientFire )
               GotoState('idle');
          else if ( Pawn(Owner).bFire != 0 )
               Global.ClientFire(0);
          else if ( Pawn(Owner).bAltFire != 0 )
               Global.ClientAltFire(0);
          else
          {
               PlayIdleAnim();
               GotoState('idle');
          }
     }
       */


     simulated function animend()
     {
     if(bDebug)log("**disc** animend in clientfire");
     if(bReleased) {   // i.e firing anim just finished
       bReleased =false;
       if(bdebug) log("**disc** going to state discaway from animend in clientfire");
       gotostate('discaway');
     }
 //    else tweenanim( 'holdback',0.5);
     }

     simulated function EndState()
     {
          AmbientSound = None;
          if(bDebug)Log("**disc** ending clientfire state");
     }

     simulated function tick(float DeltaTime)
     {
         if (bReleased == FALSE && pawn(Owner).bFire==0 )
         {
            bReleased=true;
            if(bDebug) log("**disc** playing fire anim, in tick in clientfire state");
            switch(AttackAnimStyle+1)
              {
               case 1: PlayAnim( 'Attack1', 2.0 * FireAdjust, 0.05 ); break;
               case 2: PlayAnim( 'Attack2', 2.0 * FireAdjust, 0.05 ); break;
               case 3: PlayAnim( 'Attack3', 2.0 * FireAdjust, 0.05 ); break;
               case 4: PlayAnim( 'Attack4', 2.0 * FireAdjust, 0.05 ); break;
              }

	 PlayerPawn(Owner).PlaySound(ThrowSound, SLOT_None, 2.7*PlayerPawn(Owner).SoundDampening);

	 }
     }
Begin:

    if(bDebug)log("**disc** entered clientfiring state");
    //----------------
    Finishanim();
    if(bDebug) log("**disc** finished anim in clientfiring state");
}

/////////////////////////////////////////////////////////////////////////////
simulated state discaway
{
simulated function Fire(float F)
     {
        if (owner.isa('playerpawn'))
           disc.gotostate('Returning');
            else if (owner.isa('bot'))
                if (vsize(owner.location-disc.location)-200 > vsize(pawn(owner).enemy.location-disc.location))
           disc.gotostate('Returning');
           if( bDebug ) log(" fire called in discaway state " );
           PlayAnim('CallDisc');
     }

simulated function altfire(float F)
{
}

simulated function bool clientaltfire(float value)
{
}

simulated function bool clientfire(float value)
{
}


simulated function weapon weaponchange(byte F)
 {

  return none;
  // don't allow change of weapon while disc is away ... sort of works, hud selection
  // changes but weapon doesn't
 }

simulated function animend()
{
  if(bdebug) log("**disc** animend in discaway state");
  loopanim('Holdback');
}
simulated function endstate()
{
 bDiscaway=false;
 ThirdPersonScale=default.thirdpersonscale;
}
begin:
   if(bdebug) log("**disc** entering state discaway");
   ThirdPersonScale=0.001;
   bDiscAway=true;
}
////////////////////////////////////////////////////////////////////////////
simulated state catching
{

simulated function fire(float F)
{
}

simulated function altfire(float F)
{
	pawn(owner).PlayAnim('BlockSm',0.2); //test better effect for 3rd person block
}


begin:
if(bDebug)log("**disc** playing cock back anim in catching state");

 //CatchAnimStyle = Rand(4)+1;
 catchanimstyle=((catchanimstyle+1)%4);
 switch(CatchAnimStyle +1 )
   {
     case 1: PlayAnim( 'Catch1', 2.0 * FireAdjust, 0.3 ); break;
     case 2: PlayAnim( 'Catch2', 2.0 * FireAdjust, 0.3 ); break;
     case 3: PlayAnim( 'Catch3', 2.0 * FireAdjust, 0.3 ); break;
     case 4: PlayAnim( 'Catch4', 2.0 * FireAdjust, 0.3 ); break;
   }

 PlayerPawn(Owner).PlaySound(CatchingSound, SLOT_None, 2.7*PlayerPawn(Owner).SoundDampening);
 //Owner.PlayOwnedSound(CatchingSound, SLOT_Misc, 1.7*Pawn(Owner).SoundDampening,,,);//test
 finishanim();
 ThirdPersonScale=default.ThirdPersonScale;
 bLockedon=false;
 Lock_check_interval=default.lock_check_interval;
 locklevel=0;
 disc=none;
 multidiscs=default.multidiscs;
 gotostate('idle');

}


simulated state Blocking
{
  simulated function Fire( float value )
  {
  }

  simulated function AltFire( float value )
  {
  }

  Begin:
  if(bDebug) Log( "**disc** Begin Block" );
  Loopanim('Hold_Block',1,0.2);

  while(pawn(owner).baltfire !=0)
  {

    loopanim('Hold_Block');
    pawn(owner).PlayAnim('BlockSm',0.2); //test better effect for 3rd person block

    if (bdebug) log("**disc**  ***************in blocking loop");
    Sleep(0.1);
  }
  if(bDebug) Log( "**disc** End Block" );
    GotoState('idle');
}

defaultproperties
{
      bReleased=False
      bPendingLock=False
      bDiscaway=False
      bDebug=False
      LockedTarget=None
      NewTarget=None
      oldTarget=None
      amplitudes=(X=128.000000,Y=0.000000,Z=0.000000)
      phases=(X=0.500000,Y=0.000000,Z=0.000000)
      frequencies=(X=0.750000,Y=0.000000,Z=0.000000)
      Disc=None
      DeadlyDisc=None
      lock_check_interval=2.500000
      fast_Lock_check=1.000000
      dv_per_lock=25.000000
      locklevel=0
      locklevel2=0
      crosses(0)=Texture'UTron.UTronXhair003_lvl01'
      crosses(1)=Texture'UTron.UTronXhair003_lvl01'
      crosses(2)=Texture'UTron.UTronXhair003_lvl01'
      crosses(3)=Texture'UTron.UTronXhair003_lvl01'
      crosses(4)=Texture'UTron.UTronXhair003_lvl01'
      crosses(5)=Texture'UTron.UTronXhair003_lvl01'
      crosses(6)=Texture'UTron.UTronXhair003_lvl01'
      crosses(7)=Texture'UTron.UTronXhair003_lvl01'
      crosses(8)=Texture'UTron.UTronXhair003_lvl01'
      crosses(9)=None
      crosses(10)=None
      TeamProjSkins(0)=Texture'UTronDiscs.Base.RedDisc_01'
      TeamProjSkins(1)=Texture'UTronDiscs.Base.BlueDisc_01'
      TeamProjSkins(2)=Texture'UTronDiscs.Base.GreenDisc_01'
      TeamProjSkins(3)=Texture'UTronDiscs.Base.PurpleDisc_01'
      TeamProjSkins(4)=None
      TeamArmSkins(0)=Texture'UTronDiscs.Base.RedArm_01'
      TeamArmSkins(1)=Texture'UTronDiscs.Base.BlueArm_01'
      TeamArmSkins(2)=Texture'UTronDiscs.Base.GreenArm_01'
      TeamArmSkins(3)=Texture'UTronDiscs.Base.YellowArm_01'
      TeamArmSkins(4)=None
      TeamDiscSkins(0)=Texture'UTronDiscs.Base.RedDisc_01'
      TeamDiscSkins(1)=Texture'UTronDiscs.Base.BlueDisc_01'
      TeamDiscSkins(2)=Texture'UTronDiscs.Base.GreenDisc_01'
      TeamDiscSkins(3)=Texture'UTronDiscs.Base.PurpleDisc_01'
      TeamDiscSkins(4)=None
      SlapBackr=None
      WrapBlockr=None
      GridSnapr=None
      Muxr=None
      DMPr=None
      clones=2
      AttackAnimStyle=0
      catchanimstyle=0
      blockanimstyle=0
      multidiscs=2
      ThrowSound=Sound'UTronMedia1.Arcade.ARCADESfxThrow'
      CatchingSound=None
      TimeAway=0
      TimeHeld=0
      WeaponDescription="Classification: Identity Disk"
      AmmoName=Class'UTron.DiscAmmo'
      PickupAmmoCount=1
      bCanThrow=False
      FiringSpeed=4.000000
      ProjectileClass=Class'UTron.Discflying'
      ProjectileSpeed=200.000000
      RefireRate=0.000000
      AltRefireRate=0.000000
      SelectSound=Sound'UTronMedia1.SFX.SFXGeneric19'
      DeathMessage="%k derezzed %o with the %w."
      AutoSwitchPriority=9
      InventoryGroup=2
      PickupMessage="You Got the Deadly Disc."
      ItemName="Deadly Disk"
      PlayerViewOffset=(X=2.500000)
      PlayerViewMesh=LodMesh'UTron.Disc'
      PlayerViewScale=0.100000
      PickupViewMesh=LodMesh'UTron.DiscPickup'
      PickupViewScale=0.400000
      ThirdPersonMesh=LodMesh'UTron.DiscPickup'
      ThirdPersonScale=0.120000
      StatusIcon=Texture'UTronHUD.Icons.hud_ico_disc_armed'
      Texture=None
      Mesh=LodMesh'UTron.Disc'
      ScaleGlow=180.000000
      bUnlit=True
      CollisionRadius=80.000000
      CollisionHeight=32.000000
      Mass=10.000000
}

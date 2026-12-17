// ====================================================================
//  Class:  UTron.GuardStaff
//  Parent: UTron.MeleeWeapon
//
//  This is a UTron Project uscript class created and 
//  developed by in whole or part by KennyLives, ZedSquared
//  and LedZep 
//  Some code has been donated by community coders and
//  integrated by the UTron team coders - Thank you for all the help
// ====================================================================
//  Guard Staff -Elite Guard weapon
// ====================================================================
class GuardStaff extends UTronTournamentWeapon;

#exec mesh import mesh=GuardStaff anivfile=Models\GuardStaff_a.3d datafile=Models\GuardStaff_d.3d x=0 y=0 z=0 mlod=0
#exec mesh origin mesh=GuardStaff x=-50 y=0 z=0 PITCH=64 YAW=-64
#exec mesh sequence mesh=GuardStaff seq=All startframe=0 numframes=1
#exec meshmap new meshmap=GuardStaff mesh=GuardStaff
#exec meshmap scale meshmap=GuardStaff x=0.13923 y=0.13923 z=0.27846

#exec MESH IMPORT MESH=GuardStick1st ANIVFILE=MODELS\stick_a.3d DATAFILE=MODELS\stick_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=GuardStick1st X=0 Y=0 Z=0 ROLL=64 PITCH=64
#exec MESH SEQUENCE MESH=GuardStick1st SEQ=All         STARTFRAME=0   NUMFRAMES=302
#exec MESH SEQUENCE MESH=GuardStick1st SEQ=DownSwing   STARTFRAME=0   NUMFRAMES=23
#exec MESH SEQUENCE MESH=GuardStick1st SEQ=cross2right STARTFRAME=24  NUMFRAMES=19
#exec MESH SEQUENCE MESH=GuardStick1st SEQ=cross2left  STARTFRAME=44  NUMFRAMES=17
#exec MESH SEQUENCE MESH=GuardStick1st SEQ=horzcopter  STARTFRAME=161 NUMFRAMES=79
#exec MESHMAP NEW MESHMAP=GuardStick1st MESH=GuardStick1st
#exec MESHMAP SCALE MESHMAP=GuardStick1st X=0.1 Y=0.1 Z=0.2
#exec TEXTURE IMPORT NAME=Staff_01 FILE=Textures\Staff_01.pcx GROUP=Skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=GuardStick1st NUM=0 TEXTURE=Staff_01 TLOD=30
#exec MESHMAP SETTEXTURE MESHMAP=GuardStaff NUM=0 TEXTURE=Staff_01 TLOD=30   

// Customisation variables

// Damage dealt
var float Damage;
var float AltDamage;
// Range is pretty self explainatory
var float Range;
var float AltRange;
// Higher recoil makes the target get knocked back more
var float Recoil;
var float AltRecoil;
// Higher speed means slower rate of fire
var float Speed;
var float AltSpeed;
// Whether or not the player is blocking
var bool bBlocking;
// Area affected by primary & secondary attack
var vector PriArea, AltArea;

replication
{
  // Things the server should send to the client.
  reliable if (Role == ROLE_Authority)
    bBlocking;
}

function Fire(float Value)
{
  GotoState('NormalFire');
}

// Handle melee target location, damage dealing etc.
function MeleeFire(bool bPrimary)
{
  local vector HitLocation, HitNormal, EndTrace, X, Y, Z, Start;
  local actor Other;

  // Retrieve where the player is facing
  GetAxes(Pawn(owner).ViewRotation, X, Y, Z);
  // Calculate a line between the player and the weapon's maximum range
  Start = Owner.Location + CalcDrawOffset() + FireOffset.X * X + FireOffset.Y * Y + FireOffset.Z * Z;
  AdjustedAim = Pawn(Owner).AdjustAim(1000000, Start, AimError, False, False);

  // Primary attack?
  if (bPrimary)
  {
    EndTrace = Owner.Location + (Range * vector(AdjustedAim));
    // Use TraceActors to "hit" an area
    foreach TraceActors(class'Actor', Other, HitLocation, HitNormal, EndTrace, Start, PriArea)
    {
      // Don't damage self
      if ((Other != Owner) && (Other != self))
        Other.TakeDamage(Damage, Pawn(Owner), HitLocation, Recoil * X, MyDamageType);
      // Spawn sparks, but not on players or dead bodies
      if (!Other.bIsPawn && !Other.IsA('Carcass'))
        spawn(class'UnrealShare.WallHitEffect',,, HitLocation+HitNormal, rotator(HitNormal));
    }
  }
}
//----------------------------------------------------------
function AltFire(float Value)
{
  	local actor HitActor;
	local vector HitLocation, HitNormal, Start; 

	if ( Owner == None )
		return;

	GotoState('AltFiring');
	Pawn(Owner).PlayRecoil(FiringSpeed);
	bCanClientFire = true;
	bPointing=True;
	TraceFire(0.0);
	ClientAltFire(value);
}

function TraceFire( float Accuracy )
{
	local vector HitLocation, HitNormal, StartTrace, EndTrace, X,Y,Z;
	local actor Other;

	Owner.MakeNoise(Pawn(Owner).SoundDampening);
	GetAxes(Pawn(owner).ViewRotation,X,Y,Z);
	StartTrace = Owner.Location + CalcDrawOffset() + FireOffset.Y * Y + FireOffset.Z * Z; 
	EndTrace = StartTrace + Accuracy * (FRand() - 0.5 )* Y * 1000
		+ Accuracy * (FRand() - 0.5 ) * Z * 1000 ;
	AdjustedAim = pawn(owner).AdjustAim(1000000, StartTrace, 2.75*AimError, False, False);	
	EndTrace += (10000 * vector(AdjustedAim)); 
	Other = Pawn(Owner).TraceShot(HitLocation,HitNormal,EndTrace,StartTrace);
	ProcessTraceHit(Other, HitLocation, HitNormal, vector(AdjustedAim),Y,Z);
}

function ProcessTraceHit(Actor Other, Vector HitLocation, Vector HitNormal, Vector X, Vector Y, Vector Z)
{
	if (Other==None)
	{
		HitNormal = -X;
		HitLocation = Owner.Location + X*10000.0;
	}

	SpawnEffect(HitLocation, Owner.Location + CalcDrawOffset() + (FireOffset.X + 20) * X + FireOffset.Y * Y + FireOffset.Z * Z);
	Spawn(class'ut_SuperRing2',,, HitLocation+HitNormal*8,rotator(HitNormal));

	if ( (Other != self) && (Other != Owner) && (Other != None) ) 
		Other.TakeDamage(AltDamage, Pawn(Owner), HitLocation, AltRecoil * X, MyDamageType);//changed to Altdamage
}


function SpawnEffect(vector HitLocation, vector SmokeLocation)
{
	local SuperShockBeam Smoke,shock;
	local Vector DVector;
	local int NumPoints;
	local rotator SmokeRotation;

	DVector = HitLocation - SmokeLocation;
	NumPoints = VSize(DVector)/135.0;
	if ( NumPoints < 1 )
		return;
	SmokeRotation = rotator(DVector);
	SmokeRotation.roll = Rand(65535);
	
	Smoke = Spawn(class'SuperShockBeam',,,SmokeLocation,SmokeRotation);
	//Smoke.MoveAmount = DVector/NumPoints;
	//Smoke.NumPuffs = NumPoints - 1;	
}

//---------------------------------------------------------
state NormalFire
{
  // Prevent the weapon from being fired whilst it's already firing
  function Fire(float F)
  {
  }

  function AltFire(float F)
  {
  }

Begin:
  // Firing delay
  Sleep(0.2);
  MeleeFire(True);
  // Wait a bit to control the rate of fire
  Sleep(Speed);
  Finish();
}


state AltFiring
{
  // Prevent the weapon from being fired whilst it's already firing
  function Fire(float F)
  {
  }

  function AltFire(float F)
  {
  }

Begin:
  
  TraceFire(0.0);
  bBlocking = True;
  Sleep(AltSpeed / 2);
  // Recovering...
  bBlocking = False;
  Sleep(AltSpeed / 2);
  Finish();
}

//==================================================
// Bring newly active weapon up
state Active
{
  ignores animend;

  function ForceFire()
  {
    bForceFire = true;
  }

  function ForceAltFire()
  {
    bForceAltFire = true;
  }

  function BeginState()
  {
    bChangeWeapon = false;
    // Switch to 3rd person if not in 3rd person already
    if (HasAnim('DownSwing')) PlayAnim('DownSwing', 1.2, 0.05);
    // If a bot's using this weapon, update their MeleeRange
    if (Owner.IsA('Bot'))
    {
      if (Range > AltRange)
        Bot(Owner).MeleeRange = Range;
      else
        Bot(Owner).MeleeRange = AltRange;
    }
  }

  function EndState()
  {
    Super.EndState();
    bForceFire = false;
    bForceAltFire = false;
  }

Begin:
  FinishAnim();
  if ( bChangeWeapon )
    GotoState('DownWeapon');
  bWeaponUp = True;
  PlayPostSelect();
  FinishAnim();
  bCanClientFire = true;
  
  if ( (Level.Netmode != NM_Standalone) && Owner.IsA('TournamentPlayer')
    && (PlayerPawn(Owner).Player != None)
    && !PlayerPawn(Owner).Player.IsA('ViewPort') )
  {
    if ( bForceFire || (Pawn(Owner).bFire != 0) )
      TournamentPlayer(Owner).SendFire(self);
    else if ( bForceAltFire || (Pawn(Owner).bAltFire != 0) )
      TournamentPlayer(Owner).SendAltFire(self);
    else if ( !bChangeWeapon )
      TournamentPlayer(Owner).UpdateRealWeapon(self);
  } 
  Finish();
}

// Putting down weapon in favor of a new one
State DownWeapon
{
ignores Fire, AltFire, AnimEnd;

  function BeginState()
  {
    Super.BeginState();
    bCanClientFire = false;
    // Switch to 1st person
    // PlayerPawn(Owner).bBehindView = False;
  }
}

// Tweak these values to customise the weapon

defaultproperties
{
      Damage=80.000000
      AltDamage=500.000000
      Range=90.000000
      AltRange=1000.000000
      Recoil=400.000000
      AltRecoil=500.000000
      speed=0.600000
      AltSpeed=1.000000
      bBlocking=False
      PriArea=(X=0.000000,Y=0.000000,Z=0.000000)
      AltArea=(X=0.000000,Y=0.000000,Z=0.000000)
      WeaponDescription="Classification: Melee Weapon, Energy staff carried by the Warrior Elite Guard units"
      bMeleeWeapon=True
      SelectSound=Sound'UTronMedia1.SFX.SFXGeneric19'
      DeathMessage="%k ripped into %o with an electrically charged %w."
      AutoSwitchPriority=2
      InventoryGroup=2
      PickupMessage="You have the Elite Guard Staff"
      ItemName="Energy Staff"
      PlayerViewOffset=(X=0.000000,Z=0.000000)
      PickupViewMesh=Mesh'UTron.GuardStaff'
      ThirdPersonMesh=Mesh'UTron.GuardStaff'
      Icon=Texture'UTronHUD.Icons.HUD_ICO_STAFF'
      Style=STY_Translucent
      Texture=Texture'Botpack.Skins.JDomN0'
      Skin=Texture'Botpack.Skins.JDomN0'
      Mesh=Mesh'UTron.GuardStaff'
      bNoSmooth=False
      bMeshEnviroMap=True
      bCollideWhenPlacing=True
      MultiSkins(0)=Texture'Botpack.Skins.JDomN0'
      CollisionRadius=31.879999
      CollisionHeight=35.639999
      bCollideWorld=True
      bBlockActors=True
      bBlockPlayers=True
}

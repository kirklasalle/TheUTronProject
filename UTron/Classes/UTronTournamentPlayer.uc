// ====================================================================
//  Class:  UTron.TournamentPlayer
//  Parent: Engine.PlayerPawn
//
//			-=ViRTUAL INTERACTiVE=-
//  This is a uscript class created for the UTron Project. Some code
//  has been added to or donated by community coders and integrated
//  by the UTron team coders - KennyLives, Malaclyps, LedZep
//
//  Special Thanks to -
//  Mr. Self Destruct, Dalai, POSTaL, SPencer(mb10), PlanetUnreal and
//  community Unreal sites, Chimeric, BeyondUnreal, Numerous forums and more...
//
//  Thank you for all the help
//
// ====================================================================
//  UTronTournamentPlayer - Base Class for most UTron Pawns
// ====================================================================
class UTronTournamentPlayer extends TournamentPlayer
    config(UTronUser);

//get new sounds setup
//#exec AUDIO IMPORT FILE="..\Sounds\SFXspree-sound.WAV" NAME="SpreeSound" GROUP="ChatSound"

//#exec TEXTURE IMPORT NAME=Man FILE=TEXTURES\HUD\IMale2.PCX GROUP="Icons" MIPS=OFF
//#exec TEXTURE IMPORT NAME=ManBelt FILE=TEXTURES\HUD\IMaleSBelt.PCX GROUP="Icons" MIPS=OFF
#exec OBJ LOAD FILE=..\Textures\UTronHUD.utx PACKAGE=UTronHUD
#exec OBJ LOAD FILE=..\Textures\UTronHUD.utx PACKAGE=UTronHUD.FX
#exec OBJ LOAD FILE=..\Sounds\UTronMedia1.uax PACKAGE=UTronMedia1

var class<UTronCriticalEventPlus> UTronTimeMessageClass;
//var Class<UTronVoicePack> UTronVoicePack;
//var class<Actor> BossRef;
var int Deadwaittime;
var HiScoreReplicationInfo HRI;
var bool bWasCrouching;

//var MainMenu MM;

var mesh PMesh;
var bool bLockView;
var float lowenergythreshold;  // fraction of total energy at which depletion effects kick in... see processmove()

replication
{
  // Functions client can call on the server
  reliable if (Role < ROLE_Authority)
	/*SetClass, Vote, VoteKick, VoteMap, VoteFF,*/ serversetdockslot;
  reliable if (role == role_authority) HRI;
}
//------------------------------------------------------------------------------------
/*           //----//testing soon  - just a lil suedo looky looky here//----//


   // check for edge
   	if ( edge trace method is in place here and PHYS_falling may be called) )
	{
		PlayAnim('Dead9',, 0.1); // play wobble animation, use TredSm animation
                                 // at faster ani speed for edge wobble effect

		if (trace method is (called > 1 times) && (is < TooSoonAgain_TimeAmount)) ||
                            called >= 1 times) && (Pawn is hit)
                           // not sure a bout this    && (isInState wobble)?
                           //  should I make a wobble state and an edge trace function ?
		{
		let player fall
		}

        return;
	}
*/
//---------------------------------------------------------------------------------------

event PostBeginPlay()
{
    Super.PostBeginPlay();
    EnsureDeadlyDisc();
}

event Possess()
{
    Super.Possess();
    EnsureDeadlyDisc();
}

event TravelPostAccept()
{
    Super.TravelPostAccept();
    EnsureDeadlyDisc();
}

function EnsureDeadlyDisc()
{
    local Weapon Disc;
    local Inventory Inv, NextInv;

	if (Level.Game != None && Level.Game.IsA('UTronHubGame') && UTronHubGame(Level.Game).bPeacefulHub) return;

    if (Role < ROLE_Authority || IsA('Spectator') || IsA('CyclePawn'))
        return;

    // Delete any generic UT weapons if present
    for (Inv = Inventory; Inv != None; Inv = NextInv)
    {
        NextInv = Inv.Inventory;
        if (Inv.IsA('ImpactHammer') || Inv.IsA('Enforcer') || Inv.IsA('Translocator'))
        {
            DeleteInventory(Inv);
            Inv.Destroy();
        }
    }

    // Find or spawn the Deadly Disc
    Disc = Weapon(FindInventoryType(class'UTron.DeadlyDisc'));
    if (Disc == None)
    {
        Disc = Spawn(class'UTron.DeadlyDisc');
        if (Disc != None)
        {
            Disc.Instigator = Self;
            Disc.BecomeItem();
            AddInventory(Disc);
            Disc.GiveAmmo(Self);
            Disc.SetHand(Handedness);
            Disc.SetSwitchPriority(Self);
            Disc.WeaponSet(Self);
        }
    }

    if (Disc != None)
    {
        Weapon = Disc;
        PendingWeapon = None;
        Disc.Instigator = Self;
        Disc.BringUp();
        ChangedWeapon();
    }
}

function ReplicateMove
(
	float DeltaTime,
	vector NewAccel,
	eDodgeDir DodgeMove,
	rotator DeltaRot
)
{
// slightly modified to stop all that weapon state changing nonsense that fscks up our
// multi stage anims on the clients

	Super(playerpawn).ReplicateMove(DeltaTime,NewAccel,DodgeMove,DeltaRot);
	if ( (Weapon != None) && !Weapon.IsAnimating() )
	{
		if ( (Weapon == ClientPending) || (Weapon != OldClientWeapon) )
		{
			if ( Weapon.IsInState('ClientActive') )
				AnimEnd();
			else
				Weapon.GotoState('ClientActive');
			if ( (Weapon != ClientPending) && (myHUD != None) && myHUD.IsA('ChallengeHUD') )
				ChallengeHUD(myHUD).WeaponNameFade = 1.3;
			if ( (Weapon != OldClientWeapon) && (OldClientWeapon != None) )
				OldClientWeapon.GotoState('');

			ClientPending = None;
			bNeedActivate = false;
		}
		else
		{
		if(!weapon.isa('deadlydisc'))
		   {
        	log("  *utrontournamentplayer* resetting weapon state to '' ");
            Weapon.GotoState('');
			Weapon.TweenToStill();
		   }
		}
	}
	OldClientWeapon = Weapon;
}



function vector CheckAccel ( float DeltaTime, vector newAccel)
{
  //this is where we add in effects of low energy
  // it's a bit rough now, there are some issues with jumps forinstance
  // (player gets castapulted backwards on landing from a running jump)
  // needs net testing too

  // might be better to do this in playermove
  // aargh! sudden thought.. wot about bots!
  // best to do it all by damagemutator I reckon....
 local vector nextvelocity;
 local float healthfraction;
 local float deltaspeed, cripplespeed;
 healthfraction = float(health)/default.health;

if(healthfraction < lowenergythreshold)
  {
  // log(" ** pawn ** speed needs reducing, healthfraction = "@healthfraction);
   nextvelocity = velocity + newaccel * deltatime;
  // log(" ** pawn **   nextvelocity = "@nextvelocity@"next speed = "@vsize(nextvelocity));
   cripplespeed = fclamp(default.GroundSpeed * (healthfraction/lowenergythreshold),150,default.GroundSpeed); // work out max speed according to energy
  // log(" cripplespeed = "@cripplespeed);
   if(vsize(nextvelocity) > cripplespeed) // if we're going to be going too fast then set accelleration appropriately
     {
       deltaspeed = cripplespeed - vsize(nextvelocity) ;
   //    log("deltaspeed = "@deltaspeed);
       newaccel = normal(newaccel)*(deltaspeed/deltatime);
   //    log("new accel ="@newaccel);
     }
   }
return(newAccel);
}




function ProcessMove ( float DeltaTime, vector newAccel, eDodgeDir DodgeMove, rotator DeltaRot)
{
newaccel=checkaccel(deltatime,newaccel);
super.ProcessMove(deltatime,newaccel,dodgemove,deltarot);
}


function UpdateRotation(float DeltaTime, float maxPitch)
{
  if(bLockView) return;
  else super.UpdateRotation(deltatime,maxpitch);
}

function TimeMessage(int Num)
{
    if ( UTronTimeMessageClass == None )
        UTronTimeMessageClass = class<UTronCriticalEventPlus>(DynamicLoadObject("UTron.UTronTimeMessage", class'Class'));
    ReceiveLocalizedMessage( UTronTimeMessageClass, 16 - Num );
}

// Console callable function to set player class
exec function SetClass(int ClassNum)
{
  local UTronPRI TempPRI;

  if (ClassNum >=0 && ClassNum <=4)
  {
    TempPRI = UTronPRI(self.PlayerReplicationInfo);
    if (TempPRI != None)
    {
      TempPRI.UTronClass = ClassNum;
      TempPRI.Default.UTronClass = ClassNum;
      self.ClientMessage("System settings will take effect next time you respawn...");
    }
  }
  else
    self.ClientMessage("Invalid System setting!");
}
     /*
// Display the main menu
simulated exec function MainMenu(byte Show)
{
  local UMenuRootWindow ParentWindow;

  if (Level.NetMode == NM_DedicatedServer)
    return;

  if (Show == 1)
  {
    ParentWindow = UMenuRootWindow(WindowConsole(Player.Console).Root);
    if(MM == None)
    {
      MM = MainMenu(ParentWindow.CreateWindow(Class'UTron.MainMenu', 100, 100, 200, 200));
      MM.bLeaveOnScreen = True;
    }
    WindowConsole(Player.Console).Root.SetMousePos(0, 132.0 / 768 * WindowConsole(Player.Console).Root.WinWidth);
    if (ChallengeHUD(myHUD) != None)
      ChallengeHUD(myHUD).bHideCenterMessages = True;
    MM.SlideInWindow();
    WindowConsole(Player.Console).bQuickKeyEnable = True;
    WindowConsole(Player.Console).LaunchUWindow();
  }
  else
  {
    if (ChallengeHUD(myHUD) != None)
    ChallengeHUD(myHUD).bHideCenterMessages = False;
    WindowConsole(Player.Console).bQuickKeyEnable = False;
    MM.HideChildren();
    MM.SlideOutWindow();
  }
}
     */
// Server side voting functions
   /*
// Vote type 1 - kick a player
exec function VoteKick(string VoteOption)
{
  if (Len(VoteOption) == 0)
    return;

  Vote(VoteOption, 1);
}

// Vote type 2 - change map
exec function VoteMap(string VoteOption)
{
  if (Len(VoteOption) == 0)
    return;

  Vote(VoteOption, 2);
}

// Vote type 3 - friendly fire
exec function VoteFF(string VoteOption)
{
  if (Len(VoteOption) == 0 || !(VoteOption ~= "on" || VoteOption ~= "off"))
    return;

  Vote(VoteOption, 3);
}

// Find VoteManager and search through VoteList to find relevant vote object and register vote
function Vote(string VoteOption, int VoteType)
{
  local DVote AVote;
  local VoteManager VM;

  // Find the VoteManager object
  foreach AllActors(class'UTron.VoteManager', VM)
  {
    if (VM != None)
    {
      for (AVote = VM.VoteList; AVote != None; AVote = AVote.Next)
        if (AVote.VoteType == VoteType)
        {
          AVote.RegisterVote(self, VoteOption);
          break;
        }
    }
  }
}

 */

exec function serversetdockslot(utrontournamentpickup pup, int slot)
{
    if (pup == None || pup.Owner != Self || slot < -1 || slot >= 3)
        return;
    pup.dockslot = slot;
}

//=================================================================
//While learning about the behindview functions on numerous forums
//I came across the Blood Cruasade code. So I thought, why re-invent the wheel
// =)  Props to Mr. Self Destruct and the the rest of the team who worked on Blood Crusade
// TODO LATER- create smooth transition for camera view instead of switching.
//   ...Now read and learn! 8)
//
// Neat new behind view...remains at a fixed distance behind the player (unless there is
// an obstruction) and the camera faces toward where the player is aiming
function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
{
  	local int ViewDist, ViewHeight;
  	local float Alpha, Beta, X, Y;
  	local vector HitLocation, HitNormal;

  	// Convert ViewRotation.Yaw into radians
  	Alpha = ViewRotation.Yaw / 10430.2192;

	// Rotate it through 180 degress
  	Alpha += Pi;
  	if (Alpha > 2 * Pi)
    	Alpha -= 2 * Pi;

	//-------------------------------------------------------
  	// Camera distance behind player and elevation
  	ViewDist = CollisionRadius + 90;  //128   //adjusted
  	ViewHeight = CollisionHeight + 30;    //64    //adjusted
  	//-------------------------------------------------------

	// Calculate co'ordinates for camera
  	X = ViewDist * Cos(Alpha);
  	Y = ViewDist * Sin(Alpha);

	// Set camera location
  	CameraLocation.Z += ViewHeight;
  	CameraLocation.X += X;
  	CameraLocation.Y += Y;

	// Trace to camera location to find if there is an obstruction
  	if (Trace(HitLocation, HitNormal, CameraLocation, Location) != None)
    	CameraLocation = HitLocation + HitNormal;

	// Set camera rotation to face where player is aiming
  	Alpha = ViewRotation.Pitch / 10430.2192;

	// Use trigonometry to determine angle to where player is aiming
  	X = Sin(Alpha) * 250;
  	Y = Cos(Alpha) * 250;

	// Compensate for if camera location has been adjusted
  	HitLocation = Location;
  	HitLocation.Z += ViewHeight;
  	ViewDist = VSize(HitLocation - CameraLocation);
  	Beta = ATan((X - ViewHeight) / (Y + ViewDist));

	// Convert out of radians
  	Beta *= 10430.22;

	// Set camera rotation
  	CameraRotation = ViewRotation;
  	CameraRotation.Pitch = Beta;
 	bBehindview = True;
}

//---------------------------------------------
//
exec function ShowArenaMenu( string ClassName )
{
	local class<menu> UTronArenaSelect;

	UTronArenaSelect = class<menu>( DynamicLoadObject( ClassName, class'Class' ) );
	if( UTronArenaSelect!=None )
	{
		bSpecialMenu = true;
		SpecialMenu = UTronArenaSelect;
		ShowMenu();
	}
}

//---------------------------------------------
function PlayWinMessage(bool bWinner)
{
    local sound Announcement;

    if ( bWinner )
        Announcement = Sound(DynamicLoadObject("UTronMedia1.MCP.MCPDiesPlaying", class'Sound'));
    else
        Announcement = Sound(DynamicLoadObject("UTronMedia1.MCP.MCPEndOfLine", class'Sound'));

    ClientPlaySound(Announcement, true, true);
}

function PreCacheReferences()
{
    //never called - here to force precaching of meshes
    spawn(class'Tron');
    spawn(class'Flynn');
    spawn(class'Sark');
    //spawn(class'Guard');
    spawn(class'Recognizer');

    spawn(class'DeadlyDisc');
    spawn(class'EnergyORB');


}

//Well, we don't have rockets
function ServerSetInstantRocket(bool B)
{
//  bInstantRocket = B;
}
//We don't even have instant rockets! Hmm...  instant rockest, just like bad coffe ;-)
exec function SetInstantRocket(bool B)
{
//  bInstantRocket = B;
//  ServerSetInstantRocket(B);
}
//We only have one hand right now, but really, your not even throwing it, it's in the game !
function ChangeSetHand( string S )
{
//  Super.ChangeSetHand(S);
//  if ( Handedness == 1 )
//      LoadLeftHand();
}
function LoadLeftHand()
{
    /*// we don't have left handed weapon's right now too...   hmm... this looks pretty bad.
    local mesh M;

    // load left handed weapon meshes
    M = mesh(DynamicLoadObject("Botpack.PulseGunL", class'Mesh'));
    M = mesh(DynamicLoadObject("Botpack.Rifle2mL", class'Mesh'));
    M = mesh(DynamicLoadObject("Botpack.EightML", class'Mesh'));
    M = mesh(DynamicLoadObject("Botpack.Minigun2L", class'Mesh'));
    */
}

exec function Loaded()
{
    local inventory Inv;
    local weapon Weap;
    local DeathMatchPlus DM;

    if( !bCheatsEnabled )
        return;
    if( Level.Netmode!=NM_Standalone )
        return;

    DM = DeathMatchPlus(Level.Game);
    if ( DM == None )
        return;
    DM.GiveWeapon(self, "UTron.DeadlyDisc");
    DM.GiveWeapon(self, "UTron.EnegyORB");

    for ( inv=inventory; inv!=None; inv=inv.inventory )
    {
        weap = Weapon(inv);
        if ( (weap != None) && (weap.AmmoType != None) )
            weap.AmmoType.AmmoAmount = weap.AmmoType.MaxAmmo;
    }
     /*
    inv = Spawn(class'Armor2');
    if( inv != None )
    {
        inv.bHeldItem = true;
        inv.RespawnTime = 0.0;
        inv.GiveTo(self);
    }

    inv = Spawn(class'Armor2');
    if( inv != None )
    {
        inv.bHeldItem = true;
        inv.RespawnTime = 0.0;
        inv.GiveTo(self);
    }
      */
    inv = Spawn(class'Thighpads');
    if( inv != None )
    {
        inv.bHeldItem = true;
        inv.RespawnTime = 0.0;
        inv.GiveTo(self);
    }
}

simulated function PlayBeepSound()
{
    PlaySound(sound'UTronMedia1.SFX.SFXBloopbleep',SLOT_Interface, 2.0);
}


//========================================
// TODO
// - spawn chatbox mesh directly infront of player...
// - controls for a protal. Use keystrokes step thru cams...
// WIll also have a fixed CHat window on chatbox mesh
// with integrated IRC chat alongside in-game chat (sounds kina tough, naaaahhhh  ;-)
function PlayChatting()
{
    if ( mesh != None )
        LoopAnim('Chat1', 0.7, 0.25);
	//LoopAnim('Taunt1', 0.7, 0.25);

        //Should spawn a mesh infront of the player (like a computer monitor)
	//cb = Spawn(class'UTronDeco.ChatBox',,,Location + Vect(6,0,24));
        //Spawn(class<Actor>(DynamicLoadObject("UTronDeco.ChatBox",class'Class')));
}
//========================================


function EndSpree(PlayerReplicationInfo Killer, PlayerReplicationInfo Other)
{
    if ( (Killer == Other) || (Killer == None) )
        ReceiveLocalizedMessage( class'UTronKillingSpree', 1, None, Other );
    else
        ReceiveLocalizedMessage( class'UTronKillingSpree', 0, Other, Killer );
}

exec function IAmTheOne()
{
    // What are you doing looking at this?!  CHEATER!!!
    bCheatsEnabled = False;
    //can't have ppl running cheat commands and getting UT weapon's now can we
}

exec function Summon( string ClassName )
{
    local class<actor> NewClass;
    if( !bCheatsEnabled )
        return;
    if( !bAdmin && (Level.Netmode != NM_Standalone) )
        return;
    if( instr(ClassName,".")==-1 )
        //ClassName = "Botpack." $ ClassName; // Botpack. summon will always work
        //else
        Classname = "UTron." $ ClassName; // But let's make it easy to summon UTron stuff

    Super.Summon( className );
}

simulated function PlayFootStep()
{
    if ( (Level.NetMode != NM_Client)
        && ((Weapon == None) || !Weapon.bPointing) )
        MakeNoise(0.1);

    if ( bBehindView || (Role==ROLE_SimulatedProxy) )
        FootStepping();
}

function PlayHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
    local float rnd;
    local Bubble1 bub;
    local bool bServerGuessWeapon;
    local class<DamageType> DamageClass;
    local vector BloodOffset, Mo;
    local int iDam, i;

    if ( (Damage <= 0) && (ReducedDamageType != 'All') )
        return;

    for (i = 0; i < FMin(Damage,30); i += 2)
    Spawn(class'DIGHitSpark',,,HitLocation);

    //DamageClass = class(damageType);
    if ( ReducedDamageType != 'All' ) //spawn some more sparks
    {
        if (damageType == 'Drowned')
        {
            bub = spawn(class 'Bubble1',,, Location
                + 0.7 * CollisionRadius * vector(ViewRotation) + 0.3 * EyeHeight * vect(0,0,1));
            if (bub != None)
                bub.DrawScale = FRand()*0.06+0.04;
        }
        else if ( (damageType != 'Burned') && (damageType != 'Corroded')
                    && (damageType != 'Fell') )
        {
            BloodOffset = 0.2 * CollisionRadius * Normal(HitLocation - Location);
            BloodOffset.Z = BloodOffset.Z * 0.5;
            if ( (DamageType == 'shot') || (DamageType == 'decapitated') || (DamageType == 'shredded') )
            {
                Mo = Momentum;
                if ( Mo.Z > 0 )
                    Mo.Z *= 0.5;
                spawn(class 'DIGHitSpark',self,,hitLocation + BloodOffset, rotator(Mo));
            }
            else
                spawn(class 'DIGSpark',self,,hitLocation + BloodOffset);
        }
    }

    rnd = FClamp(Damage, 20, 60);
    if ( damageType == 'Burned' )
        ClientFlash( -0.009375 * rnd, rnd * vect(16.41, 11.719, 4.6875));
    else if ( damageType == 'Corroded' )
        ClientFlash( -0.01171875 * rnd, rnd * vect(9.375, 14.0625, 4.6875));
    else if ( damageType == 'Drowned' )
        ClientFlash(-0.390, vect(312.5,468.75,468.75));
    else
        ClientFlash( -0.019 * rnd, rnd * vect(26.5, 4.5, 4.5));

    ShakeView(0.15 + 0.005 * Damage, Damage * 30, 0.3 * Damage);
    PlayTakeHitSound(Damage, damageType, 1);
    bServerGuessWeapon = ( ((Weapon != None) && Weapon.bPointing) || (GetAnimGroup(AnimSequence) == 'Dodge') );
    iDam = Clamp(Damage,0,200);
    ClientPlayTakeHit(hitLocation - Location, iDam, bServerGuessWeapon );
    if ( !bServerGuessWeapon
        && ((Level.NetMode == NM_DedicatedServer) || (Level.NetMode == NM_ListenServer)) )
    {
        Enable('AnimEnd');
        BaseEyeHeight = Default.BaseEyeHeight;
        bAnimTransition = true;
        PlayTakeHit(0.1, hitLocation, Damage);
    }
}

function PlayDeathHit(float Damage, vector HitLocation, name damageType, vector Momentum)
{
    local Bubble1 bub;
    local vector Mo;

    if ( Region.Zone.bDestructive && (Region.Zone.ExitActor != None) )
        Spawn(Region.Zone.ExitActor);
    if (HeadRegion.Zone.bWaterZone)
    {
        bub = spawn(class 'Bubble1',,, Location
            + 0.3 * CollisionRadius * vector(Rotation) + 0.8 * EyeHeight * vect(0,0,1));
        if (bub != None)
            bub.DrawScale = FRand()*0.08+0.03;
        bub = spawn(class 'Bubble1',,, Location
            + 0.2 * CollisionRadius * VRand() + 0.7 * EyeHeight * vect(0,0,1));
        if (bub != None)
            bub.DrawScale = FRand()*0.08+0.03;
        bub = spawn(class 'Bubble1',,, Location
            + 0.3 * CollisionRadius * VRand() + 0.6 * EyeHeight * vect(0,0,1));
        if (bub != None)
            bub.DrawScale = FRand()*0.08+0.03;
    }

    if ( (!Level.bDropDetail || (FRand() < 0.67))
            && ((DamageType == 'shot') || (DamageType == 'decapitated') || (DamageType == 'shredded')) )
    {
        Mo = Momentum;
        if ( Mo.Z > 0 )
            Mo.Z *= 0.5;
        spawn(class 'DIGHitSpark',self,,hitLocation, rotator(Mo));
    }
    else if ( (damageType != 'Drowned') && (damageType != 'Corroded') )
        spawn(class 'DIGSpark',self,'', hitLocation);
}

//-----------------------------------------------
//First custom player animation for blocking
Function PlayBlocking()
{
    //local float decision;

    //BaseEyeHeight = 0;
    /*decision = frand();
    if ( decision < 0.2 )
        TweenAnim('StillSmFr', 0.5);
    else if ( decision < 0.4 )*/
        TweenAnim('Blocksm', 0.5);
    /*else
        TweenAnim('StrafeL', 0.5);*/

}
//-----------------------------------------------
// a lil effect for edge detection, maybe
/*
function PlayWobble()
{
              PlayAnim('Dead9',, 0.1);
		return;
}
*/


state playerwalking
{
 ignores SeePlayer, HearNoise, Bump;

  function ProcessMove ( float DeltaTime, vector newAccel, eDodgeDir DodgeMove, rotator DeltaRot)
  {
   newaccel=checkaccel(deltatime,newaccel);
   super.ProcessMove(deltatime,newaccel,dodgemove,deltarot);
  }
}


state Dying
{
ignores SeePlayer, HearNoise, KilledBy, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, SwitchWeapon, Falling, PainTimer;

    function ServerReStartPlayer()
    {
        if ( Level.NetMode == NM_Client )
            return;
        if ( Level.Game.RestartPlayer(self) )
        {
            bHidden = false;
            SetPhysics(PHYS_Falling);
            Level.Game.StartPlayer(self);
            if ( Mesh != None )
                PlayWaiting();
            ClientReStart();
            EnsureDeadlyDisc();
        }
    }

    exec function Fire( optional float F )
    {
        ServerReStartPlayer();
    }

    exec function AltFire( optional float F )
    {
        ServerReStartPlayer();
    }

    function BeginState()
    {
        Super.BeginState();
        Deadwaittime = Level.TimeSeconds;
        SetTimer(1.5, false);
    }

    function endstate()
    {
       log(" *pawn*  exiting dying state, restartstate is "$PlayerRestartState);
       super.EndState();
    }

    function timer()
    {
       Fire();
    }
}
             /*
//=========================================================================================================
//Copied from UT's skeletal player - Really don't think we need it...?
function PlayDying(name DamageType, vector HitLoc)
{
	BaseEyeHeight = Default.BaseEyeHeight;
	PlayDyingSound();

	if ( DamageType == 'Suicided' )
	{
		PlayAnim('Dead8',, 0.1);
		return;
	}

	// check for head hit
	if ( (DamageType == 'Decapitated') && !class'GameInfo'.Default.bLowGore )
	{
		PlayDecap();
		return;
	}

	if ( FRand() < 0.15 )
	{
		PlayAnim('Dead2',,0.1);
		return;
	}

	// check for big hit
	if ( (Velocity.Z > 250) && (FRand() < 0.75) )
	{
		if ( FRand() < 0.5 )
			PlayAnim('Dead1',,0.1);
		else
			PlayAnim('Dead11',, 0.1);
		return;
	}

	// check for repeater death
	if ( (Health > -10) && ((DamageType == 'shot') || (DamageType == 'zapped')) )
	{
		PlayAnim('Dead9',, 0.1);
		return;
	}

	if ( (HitLoc.Z - Location.Z > 0.7 * CollisionHeight) && !class'GameInfo'.Default.bLowGore )
	{
		if ( FRand() < 0.5 )
			PlayDecap();
		else
			PlayAnim('Dead7',, 0.1);
		return;
	}

	if ( Region.Zone.bWaterZone || (FRand() < 0.5) ) //then hit in front or back
		PlayAnim('Dead3',, 0.1);
	else
		PlayAnim('Dead8',, 0.1);
}

function PlayDecap()
{
	PlayAnim('Dead4',, 0.1);
}

function PlayGutHit(float tweentime)
{
	if ( (AnimSequence == 'GutHit') || (AnimSequence == 'Dead2') )
	{
		if (FRand() < 0.5)
			TweenAnim('LeftHit', tweentime);
		else
			TweenAnim('RightHit', tweentime);
	}
	else if ( FRand() < 0.6 )
		TweenAnim('GutHit', tweentime);
	else
		TweenAnim('Dead8', tweentime);

}

function PlayHeadHit(float tweentime)
{
	if ( (AnimSequence == 'HeadHit') || (AnimSequence == 'Dead7') )
		TweenAnim('GutHit', tweentime);
	else if ( FRand() < 0.6 )
		TweenAnim('HeadHit', tweentime);
	else
		TweenAnim('Dead7', tweentime);
}

function PlayLeftHit(float tweentime)
{
	if ( (AnimSequence == 'LeftHit') || (AnimSequence == 'Dead9') )
		TweenAnim('GutHit', tweentime);
	else if ( FRand() < 0.6 )
		TweenAnim('LeftHit', tweentime);
	else
		TweenAnim('Dead9', tweentime);
}

function PlayRightHit(float tweentime)
{
	if ( (AnimSequence == 'RightHit') || (AnimSequence == 'Dead1') )
		TweenAnim('GutHit', tweentime);
	else if ( FRand() < 0.6 )
		TweenAnim('RightHit', tweentime);
	else
		TweenAnim('Dead1', tweentime);
}


             */
// Override GameEnded state to provide the normal behind view for viewing the winner
state GameEnded
{
  ignores SeePlayer, HearNoise, KilledBy, Bump, HitWall, HeadZoneChange, FootZoneChange, ZoneChange, Falling, TakeDamage, PainTimer, Died;

  exec function Fire( optional float F )
  {
    if ( Role < ROLE_Authority )
      return;

    if ( (Level.NetMode == NM_Standalone) && !bFrozen )
      ServerReStartGame();
  }

  // The normal behind view
  function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
  {
    local vector View,HitLocation,HitNormal;
    local float ViewDist;

    CameraRotation = ViewRotation;
    View = vect(1,0,0) >> CameraRotation;
    if( Trace( HitLocation, HitNormal, CameraLocation - (Dist + 30) * vector(CameraRotation), CameraLocation ) != None )
      ViewDist = FMin( (CameraLocation - HitLocation) Dot View, Dist );
    else
      ViewDist = Dist;
    CameraLocation -= (ViewDist - 30) * View;
  }
}

defaultproperties
{
      VoicePackMetaClass="UTronMedia.UTronVoicePack"
      UTronTimeMessageClass=None
      Deadwaittime=0
      HRI=None
      bWasCrouching=False
      PMesh=None
      bLockView=False
      lowenergythreshold=0.200000
      spreenote(0)="is on a Derezzing spree!"
      spreenote(1)="is feeling a POWER SURGE!"
      spreenote(2)="is the DOMAIN KING!"
      spreenote(3)="is Truncating the competition!"
      spreenote(4)="is an unstoppable Virus!"
      spreenote(5)="hacked you!"
      spreenote(7)="is a USER!!"
      Deaths(0)=Sound'UTronMedia1.SFX.SFXde-rez'
      Deaths(1)=Sound'UTronVoice.UTronMale1.TM0derez'
      Deaths(2)=Sound'UTronVoice.UTronMale1.TM0derez2'
      Deaths(3)=Sound'UTronVoice.UTronMale1.TM0derez4'
      Deaths(4)=Sound'UTronVoice.UTronMale1.TM0derez4'
      Deaths(5)=Sound'UTronVoice.UTronMale1.TM0derez5'
      drown=Sound'UTronVoice.UTronMale1.TM0drown'
      breathagain=Sound'UTronVoice.UTronMale1.TM0upforair'
      Footstep1=None
      Footstep2=Sound'UTronMedia1.Arcade.ARCADESfxFloorSnd'
      HitSound3=Sound'UTronMedia1.SFX.SFXHitplayer'
      HitSound4=Sound'UTronMedia1.SFX.SFXHitplayer'
      GaspSound=Sound'UTronMedia1.UTronMale1.TM0upforair2'
      UWHit1=Sound'UTronMedia1.SFX.SFXHitplayer'
      UWHit2=Sound'UTronMedia1.SFX.SFXHitplayer'
      bAutoTaunt=True
      StatusDoll=Texture'UTronHUD.Doll.TronDoll1'
      StatusBelt=Texture'UTronHUD.Doll.TronDoll3'
      Bob=0.000000
      JumpSound=Sound'UTronVoice.UTronMale1.TM0jump'
      bMaxMouseSmoothing=True
      bNoFlash=False
      bNeverAutoSwitch=False
      MouseSensitivity=5.000000
      WeaponPriority(0)="DeadlyDisc"
      WeaponPriority(1)="ImpactHammer"
      WeaponPriority(2)="DeadlyDisc"
      WeaponPriority(4)="energyorb"
      WeaponPriority(5)="DeadlyDisc"
      WeaponPriority(6)="DeadlyDisc"
      WeaponPriority(7)="DeadlyDisc"
      WeaponPriority(8)="TankGun"
      WeaponPriority(9)="UT_FlakCannon"
      WeaponPriority(10)="DeadlyDisc"
      WeaponPriority(11)="DeadlyDisc"
      WeaponPriority(12)="DeadlyDisc"
      WeaponPriority(13)="DeadlyDisc"
      WeaponPriority(14)="DeadlyDisc"
      WeaponPriority(15)="DeadlyDisc"
      WeaponPriority(16)="DeadlyDisc"
      WeaponPriority(17)="DeadlyDisc"
      WeaponPriority(18)="DeadlyDisc"
      WeaponPriority(19)="DeadlyDisc"
      WeaponPriority(20)="DeadlyDisc"
      WeaponPriority(21)="DeadlyDisc"
      WeaponPriority(22)="DeadlyDisc"
      WeaponPriority(23)="DeadlyDisc"
      WeaponPriority(24)="DeadlyDisc"
      ngSecretSet=True
      bNeverSwitchOnPickup=False
      Health=256
      HitSound1=Sound'UTronMedia1.Disc.DSCthrow3'
      HitSound2=Sound'UTronMedia1.Disc.DSCthrow3'
      Die=Sound'UTronMedia1.SFX.SFXde-rez'
      PlayerReplicationInfoClass=Class'UTron.UTronDDAPRI'
      AmbientGlow=254
}

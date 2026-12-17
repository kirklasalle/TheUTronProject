//-----------------------------------------------------------
//  Genetically Programmed CycleBot experiment
//  Inspired by java tron animat applet by Funes, Skalar, Hugues and Pollack, 1999
//-----------------------------------------------------------


//TODO: work out how to store and retrieve populations of bots
//  maybe use a server(not necessarily a UT server) and tcpip classes to store
//   and retrieve bots from all clients out there

// run dedicated UT servers playing off bot against bot as fast as possible
// to develop initial population for improvement against humans maybe?



class GPCyclebot extends Actor;

var GPnode rootnode, rootnode2;
var int MaxTreeDepth;
var int GamesWonVsBots, GamesWonVsHumans;
var int lefts,rights,totlefts,totrights;
var float thinkrate;
var int health;
var bool bTurnedLeftLastTime;			// to make sure you turn only once on a single keypress
var bool bTurnedRightLastTime;			// to make sure you turn only once on a single keypress
var float DistanceTravelledSinceLastTurn;
var vector CycleOldLocation;	// the player's location last tick
var EDodgeDir DodgeMove;
var float GroundSpeed;

// light cycle trail vars
var Wall LastWall;		// the last wall the player dropped
var vector LastWallSpot;	// location of the last wall
var float LastWallSize;		// collision radius of the last wall
var bool bNewWall;
var() texture WallTexture;
var int maxwall; // maximum size that a wall seg can grow to

// Replication Info
var() class<PlayerReplicationInfo> PlayerReplicationInfoClass;
var PlayerReplicationInfo PlayerReplicationInfo;


// GP brain maintenance functions

var gpinfo GPI;
var gpmaster GPM;
var int trials;
var bool wonflag;

function changebrain()
{
  GPM.pullgene(GPI);
 if ( rootnode == none ) rootnode = spawn(class'GPnode');
 rootnode.prune();
 rootnode.ReadFromString(GPI.code);
 trials=0;
}

function restartme()
{
 local navigationpoint start;
 local string codestring;
 //log( self$" restarting");
  trials++;
  totlefts=0;
  totrights=0;
  if(trials > 10)
   {
     rootnode.WriteToString(codestring);
     GPM.returngene(GPI,codestring);
     changebrain();
   }
  start=deathmatchplus(level.Game).FindPlayerStart(none,255);
  //log("Start = "$start);
  if(start != none )
    {
      setlocation(start.Location+vect(0,0,100));
      setrotation(start.Rotation);
      init();
     }
   gotostate('');
}


event prebeginplay()
{
 local string s,t;
 local int counter;
 // for now just grow a tree randomly, later select from strings held by gametype
 // to think about:  fitness function and breeding programme (gametype should do
 // breeding and keep stats probably... for now lets just test the basics)
 //log(self$" prebegin ");
 rootnode = spawn(class'GPnode');
 rootnode.mypawn = self;
 /*
 // kick off recursive random growth of parse tree

 log("growing gp tree, maxdepth = "$maxTreedepth);
 rootnode.RandomGrow(0,maxtreedepth);

 rootnode.WriteToString(s);


 log("tree string = "$s);
   tree test code below
 // now read it in again to see if it worked

 rootnode2=spawn(class'GPNode');
 rootnode2.ReadFromString(s);
 log(" created second tree");
 log("writing out tree 2 , should be the same");
 rootnode2.WriteToString(t);
 log(" second string is "$t);
 rootnode2.countnodes(counter);
 log(" number of nodes according to countnodes is "$counter);
 counter=0;
 log(" pruning all children off rootnode2" );
 rootnode2.prune();
 rootnode2.countnodes(counter);
 log(" number of nodes according to countnodes is "$counter);

 log(" attempting to clone subtree off first branch of first node ");
 rootnode2.children[0]=rootnode.children[0].children[0].cloneme();
 t="";
 rootnode2.WriteToString(t);
 log(" new rootnode2 string is"$t);

 */
 super.PreBeginPlay();
 }

event postbeginplay()
{
  local string s;
  //log(self$" postbegin");
  super.PostBeginPlay();
  GPM=utronArcadeGame(level.Game).GPM;
 // log(" GPM = "$GPM);
 GPI=spawn(class'GPinfo');
 GPM.PullGene(GPI);
 s=GPI.code;
 //log(" string = "$s);
 rootnode.ReadFromString(s);
  init();
}

event destroyed()
{
 //log(" ********* cyclebot destroyed! ");
 if(rootnode !=none) {
    rootnode.prune();
    rootnode.Destroy();
 }
 super.Destroyed();
}


event Landed( vector HitNormal ) {
		local vector NewLocation;
       // log(self$" landed ");
		SnapLocation();
		SnapRotation();
		DesiredRotation=Rotation;
		Velocity=vector(Rotation)*GroundSpeed;
		DistanceTravelledSinceLastTurn=0;
		LastWallSpot=Location;
		LastWallSize=0;
		SetPhysics(PHYS_Projectile);
		enable('tick');
		settimer(thinkrate,false);
	}

function init() {
//  log(self$"gpcinit");
  SnapRotation();
  SnapLocation();
  velocity=vect(0,0,0);
  SetPhysics(PHYS_Falling);
  bHidden=false;
  setcollision(true,false,true);
  disable('tick');
	}


function Tick(float DeltaTime) {
		local vector OldAccel, NewLocation;
		local float distance;
		Mesh=LodMesh'OffsetLightCycle';		// should put this in a better place
		if(physics==phys_projectile)Velocity=vector(Rotation)*GroundSpeed;
		//MoveTo(Location+vector(Rotation)*50, GroundSpeed);

		if (Role==ROLE_Authority) {
			If (WallInFront()) {
				CrashedIntoAWall();
			}
			if (Physics==PHYS_Projectile)  DropWall(Location-vector(Rotation)*100);
			CycleOldLocation=Location;
		}

	}


function think()
{
 // need to decide when to call this, ideally in timer so framerate on different
 // machines doesn't screw up fitness evaluation ... probably :-)

  rootnode.evaluate(); // yup, simple as that! the steering terminator nodes actually make
                       // the moves if they get evaluated

}

function timer()
{

  lefts=0;
  rights=0;
  dodgemove = DODGE_none;
  think();
  //("  *** bot *** after thinking, lefts = "$lefts$" rights = "$rights);
  if(lefts > rights)
     {
       dodgemove = turnleft(rotation);
       totlefts++;
     }
  if(rights > lefts)
     {
       dodgemove = turnright(rotation);
       totrights++;
     }
  //" dodgemove = "$dodgemove);
  if(dodgemove != DODGE_none) dodge(dodgemove);
  settimer(thinkrate,false);

}


event TakeDamage( int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType) {
    local RingExplosion s;
	Health=Health-Damage;
	if (Health<0) {
	GotoState('Dying');
	settimer(0,false);
//	s = spawn(class'RingExplosion');
	DestroyWalls();
	}
}



state Dying {
	function BeginState() {
		//local UT_SpriteBallExplosion s;
		local RingExplosion s;
        local actor a;
        local int livebots, livehumans;
       // log(self$"beginstate in dying, wonflag = "$wonflag);
		if(!wonflag) s = spawn(class'RingExplosion');
		DestroyWalls();
		bHidden=true;
	    SetCollision(false, false, false);
	    SetPhysics(PHYS_None);
        if(!wonflag)
         {
        //  log(" gpi.gameslostVbots ++;");
          gpi.gameslostVbots ++;
          foreach allactors( class'actor',a)
           {
             if(a.isa('GPCyclebot') && a!=self)
               {
              //  log(" cyclebot found... is "$a);
              //  log(" GPCyclebot(a).GPI.gameswonVbots++;");
                GPCyclebot(a).GPI.gameswonVbots++;
              //  log("GPCyclebot(a).wonflag=true;");
              //  GPCyclebot(a).wonflag=true;
              //  log("GPCyclebot(a).GotoState('Dying');");
              //  GPCyclebot(a).GotoState('Dying');
               }
           }
         }
        wonflag=false;
        restartme();
	}


	event TakeDamage( int Damage, Pawn EventInstigator, vector HitLocation, vector Momentum, name DamageType) { }
	function Tick(float DeltaTime) { }
}

//-------------------------------------------------------------------------
// Special bike functions
//-------------------------------------------------------------------------

function Dodge(eDodgeDir DodgeMove) {
	local rotator NewRotation;
	local vector NewLocation, TOldLocation;
	local Effects D;

	NewRotation=Rotation;
	NewLocation=Location;

	if (DodgeMove>DODGE_None && DodgeMove<DODGE_Active) {
		TOldLocation=Location;
		NewLocation.X=int(Location.X/50)*50;
		NewLocation.Y=int(Location.Y/50)*50;
		if (!SetLocation(NewLocation)) log("Failed to set location");

		if (Role==ROLE_Authority)
		   DropWall(location);
           lastwallspot=location;
                                    /*
		switch(GetCurrentDirection(Rotation)) {
			case DODGE_Left: DODGE_Right:  LastWallSpot.Y=TOldLocation.Y; break;
			case DODGE_Forward: DODGE_Back:  LastWallSpot.X=TOldLocation.X; break;
		}
                  */

		//DropDebugChipAt(LastWallSpot+vect(0,0,50), 255, 0);
		//log("dodge chip at "$LastWallSpot);

		bNewWall=true;

		switch (DodgeMove) {
			case DODGE_Left: NewRotation.Yaw=32768; break;
			case DODGE_Right: NewRotation.Yaw=0; break;
			case DODGE_Forward: NewRotation.Yaw=49152; break;
			case DODGE_Back: NewRotation.Yaw=16384; break;
		}
		//NewRotation.Roll=1000;
		SetRotation(NewRotation);

		PlaySound(sound'UTron.Turn', SLOT_Misc, 254,, 1024);
		Velocity=vector(Rotation)*GroundSpeed;
		Acceleration=vect(0,0,0);
		DistanceTravelledSinceLastTurn=0;
		DodgeDir = DODGE_Active;
	}
}

// snaps the player's rotation to the x/y axes
function SnapRotation() {
	local rotator NewRotation;

	NewRotation=Rotation;

	NewRotation.Yaw=NewRotation.Yaw & 65535;
	NewRotation.Yaw=int(Rotation.Yaw/16384.0)*16384.0;
	NewRotation.Pitch=0;
	NewRotation.Roll=0;
	SetRotation(NewRotation);

	DesiredRotation.Yaw=DesiredRotation.Yaw & 65535;
	DesiredRotation.Yaw=int(DesiredRotation.Yaw/16384.0)*16384.0;
}

function SnapLocation() {
	local vector NewLocation;

	NewLocation=Location;
	NewLocation.X=int(Location.X/50)*50;
	NewLocation.Y=int(Location.Y/50)*50;
	SetLocation(NewLocation);
}

// if player collides with any geometry, he dies
function CrashedIntoAWall() {
//	log(self$" CrashedIntoAWall()");
	//TakeDamage(1000, self, Location, vect(0,0,0), 'Wall');
	TakeDamage(1000, Pawn(Owner), Location, vect(0,0,0), 'Wall');
}

function bool WallInFront() {
	local Actor a;
	local wall w;
	local vector HitLocation, HitNormal, EndTrace, StartTrace,extent;
	local Effects D;

	EndTrace=Location+vector(Rotation)*CollisionRadius*1.5;
   // extent=vect(64,64,64);
//	DropDebugChipAt(EndTrace+vect(0,0,100), 255, 1.0);

    StartTrace=CycleOldLocation;
//	w=Trace(HitLocation, HitNormal, EndTrace, Location, true,extent);

	foreach TraceActors(class'Actor', a, HitLocation, HitNormal, EndTrace, StartTrace) {
	//	 log(" iterator found actor"@a);
       if (a.IsA('LevelInfo'))
			return true;
		w = Wall(a);
		if (w != None &&
         w.Collides(Location+vector(Rotation)*CollisionRadius))
			return true;
	}


	return false;		// hit something else, let the player go through it
}

// drops a light cycle wall just behind the player, leading up to the last wall dropped
function DropWall(vector to)
{
//	DropDebugChipAt(w+vect(0,0,100), 255, 0);
//	logstring="drop wall chip at "$w;
	if (LastWall == none) lastwallspot = to-vector(Rotation)*32;

	//log(logstring);
	if(bNewWall || lastwallsize > maxwall)
      {
        LastWall=spawn(class'UTron.Wall',,,to);
        bNewwall=false;
        LastWall.Creator=self;
        LastWall.Multiskins[0]=WallTexture;
      }

	LastWallSize=LastWall.SizeWall(LastWallSpot,to);

	if(lastwallsize > maxwall || to==location )

	  {
	    lastwallspot=to;
	    bNewWall=true;
	    lastwall.SetCollisionSize(lastwallsize/2,maxwall/2);
	  }
}


// makes all the player's walls fade out
function DestroyWalls() {
	local Wall w;

	foreach AllActors(class'Wall', w) {
		if (w.Creator==self) w.GotoState('FadingOut');
	}
	bNewwall=true;
	lastwall=none;
}

// returns a dodge move indicating your current direction
function eDodgeDir GetCurrentDirection(Rotator r) {
	local eDodgeDir dir;

	r.Yaw=r.Yaw & 65535;
	r.Yaw=int(r.Yaw/16384.0)*16384;

	if (r.Yaw~=0) dir=DODGE_Right;
	if (r.Yaw~=16384) dir=DODGE_Back;
	if (r.Yaw~=32768) dir=DODGE_Left;
	if (r.Yaw~=49152) dir=DODGE_Forward;

	return dir;
}

// returns the relevant dodgemove to turn the player left 90 degrees
function eDodgeDir TurnLeft(Rotator r) {
	local eDodgeDir dir;

	r.Yaw=r.Yaw & 65535;
	r.Yaw=int(r.Yaw/16384.0)*16384;

	if (r.Yaw~=0) dir=DODGE_Forward;
	if (r.Yaw~=16384) dir=DODGE_Right;
	if (r.Yaw~=32768) dir=DODGE_Back;
	if (r.Yaw~=49152) dir=DODGE_Left;

//	log("TurnLeft ("$Rotation$") = "$dir);

	return dir;
}

// returns the relevant dodgemove to turn the player right 90 degrees
function eDodgeDir TurnRight(Rotator r) {
	local eDodgeDir dir;

	r.Yaw=r.Yaw & 65535;
	r.Yaw=int(r.Yaw/16384.0)*16384;

	if (r.Yaw~=0) dir=DODGE_Back;
	if (r.Yaw~=16384) dir=DODGE_left;
	if (r.Yaw~=32768) dir=DODGE_Forward;
	if (r.Yaw~=49152) dir=DODGE_Right;

//og("TurnRight ("$Rotation$") = "$dir);

	return dir;
}

//-------------------------------------------------------------------------
// Debug functions
//-------------------------------------------------------------------------

function DropDebugChipAt(vector L, int glow, float life) {
	local Effects D;

	D=spawn(Class'Chip',self,'',L);
	if (D!=none) {
		D.AmbientGlow=glow;
		D.Style=STY_Normal;
		D.Lifespan=life;
		D.GotoState('');
		D.SetPhysics(PHYS_None);
	}
}

defaultproperties
{
      rootnode=None
      rootnode2=None
      MaxTreeDepth=5
      GamesWonVsBots=0
      GamesWonVsHumans=0
      lefts=0
      rights=0
      totlefts=0
      totrights=0
      thinkrate=0.150000
      Health=100
      bTurnedLeftLastTime=False
      bTurnedRightLastTime=False
      DistanceTravelledSinceLastTurn=0.000000
      CycleOldLocation=(X=0.000000,Y=0.000000,Z=0.000000)
      DodgeMove=DODGE_None
      GroundSpeed=1400.000000
      LastWall=None
      LastWallSpot=(X=0.000000,Y=0.000000,Z=0.000000)
      LastWallSize=0.000000
      bNewWall=True
      WallTexture=None
      maxwall=800
      PlayerReplicationInfoClass=None
      PlayerReplicationInfo=None
      GPI=None
      GPM=None
      trials=0
      wonflag=False
      Physics=PHYS_Falling
      DrawType=DT_Mesh
      CollisionRadius=40.000000
      CollisionHeight=64.000000
      bCollideActors=True
      bCollideWorld=True
      bBlockPlayers=True
}

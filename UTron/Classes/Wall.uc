//-----------------------------------------------------------
// class used for the Light Cycle walls
//
// collision assumes walls to be oriented to the x/y axes
//-----------------------------------------------------------
class Wall extends Actor;

#exec texture IMPORT NAME=WallBlueTexture FILE=Textures\BlueTexture.pcx GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=WallBlueTexture FILE=Textures\BlueTexture.pcx GROUP=Skins PALETTE=WallBlueTexture
#exec TEXTURE IMPORT NAME=WallRedTexture FILE=Textures\RedTexture.pcx GROUP=Skins FLAGS=2
#exec TEXTURE IMPORT NAME=WallRedTexture FILE=Textures\RedTexture.pcx GROUP=Skins PALETTE=WallRedTexture
//#exec MESHMAP scale MESHMAP=wall X=0.435 Y=0.435 Z=0.87

#exec MESH IMPORT MESH=panel2x4 ANIVFILE=MODELS\2x4panel_a.3d DATAFILE=MODELS\2x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel2x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel2x4 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel2x4 MESH=panel2x4
#exec MESHMAP SCALE MESHMAP=panel2x4 X=0.1 Y=0.1 Z=0.2
#exec MESHMAP SETTEXTURE MESHMAP=panel2x4 NUM=0 TEXTURE=WallBlueTexture

#exec MESH IMPORT MESH=20square ANIVFILE=MODELS\2x4panel_a.3d DATAFILE=MODELS\2x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=20square X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=20square SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=20square MESH=20square
#exec MESHMAP SCALE MESHMAP=20square X=0.1 Y=0.1 Z=0.2
#exec MESHMAP SETTEXTURE MESHMAP=20square NUM=0 TEXTURE=WallBlueTexture


#exec MESH IMPORT MESH=panel4x4 ANIVFILE=MODELS\4x4panel_a.3d DATAFILE=MODELS\4x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel4x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel4x4 SEQ=All STARTFRAME=0 NUMFRAMES=30
#exec MESHMAP NEW MESHMAP=panel4x4 MESH=panel4x4
#exec MESHMAP SCALE MESHMAP=panel4x4 X=0.1 Y=0.1 Z=0.2
#exec MESHMAP SETTEXTURE MESHMAP=panel4x4 NUM=0 TEXTURE=WallBlueTexture

#exec MESH IMPORT MESH=panel8x4 ANIVFILE=MODELS\8x4panel_a.3d DATAFILE=MODELS\8x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel8x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel8x4 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel8x4 MESH=panel8x4
#exec MESHMAP SCALE MESHMAP=panel8x4 X=0.1 Y=0.1 Z=0.2
#exec MESHMAP SETTEXTURE MESHMAP=panel8x4 NUM=0 TEXTURE=WallBlueTexture

#exec MESH IMPORT MESH=panel12x4 ANIVFILE=MODELS\12x4panel_a.3d DATAFILE=MODELS\12x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel12x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel12x4 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel12x4 MESH=panel12x4
#exec MESHMAP SCALE MESHMAP=panel12x4 X=0.1 Y=0.1 Z=0.2
#exec MESHMAP SETTEXTURE MESHMAP=panel12x4 NUM=0 TEXTURE=WallBlueTexture

var bool bHorizontal;		// the orientation of the wall (birds eye view)
var float WallWidth;		// how thick the wall is for collision purposes (player collision done from a point, so extend this to account for wallwidth and player width)
var float DistanceFromEndOfLastWall;
var float mintrail;
var Actor Creator;		// thing that created this wall
var vector endpoint;
var bool bFading;
var float wlen;       // length of wall mesh used (when drawscale == 1 )

var texture TeamWallSkins[2];

function BeginPlay() {
	local rotator NewRotation;
	NewRotation=Rotation;
	NewRotation.Pitch=0;
	NewRotation.Roll=0;
	SetRotation(NewRotation);
	disable('bump');
	disable('touch');

	//Multiskins[0] = TeamWallSkins[pawn(owner).PlayerReplicationInfo.Team];//--------testing
}

function bool Collides(vector v) {
	local rotator NewRotation;
	local float X, Y;

/*	log(self$" checking collision with point:");
	log("P:"$v);
	log("W:"$Location);
*/
    //DropDebugChipAt(v+vect(0,0,50), 255, 0);
    scaleglow=1.2;
   // multiskins[0]=texture'wallredtexture';
	NewRotation=Rotation;
	NewRotation.Yaw=NewRotation.Yaw & 65535;

	if ( (NewRotation.Yaw>8129 && NewRotation.Yaw<24576) ||
				(NewRotation.Yaw>40960 && NewRotation.Yaw<57344) ) {
		bHorizontal=false;
	} else {
		bHorizontal=true;
	}
	//log("H:"$bHorizontal);

	X=abs(Location.X-v.X);	// horizontal distance from wall centre
	Y=abs(Location.Y-v.Y);  // vertical distance from wall's centre

	if (bHorizontal) {
		return (Y<=WallWidth);
	}
	return (X<=WallWidth);
}

function bool traces (vector tracestart, vector hitloc)
{
 // test to see if trace that hits cylinder also hits wall (2D case... assumes trace is
// parallel to ground and below wall height)

  local vector wallend1, wallend2; //end points of the wall
  local bool result;
  wallend1 = (location + (wlen*(drawscale/2))*vector(rotation))*vect(1,1,0);
  wallend2 = (location - (wlen*drawscale/2)*vector(rotation))*vect(1,1,0);
//  DropDebugChipAt(wallend1+vect(0,0,50), 255, 10);
//  DropDebugChipAt(wallend2+vect(0,0,50), 255, 10);
//  DropDebugChipAt(hitloc+vect(0,0,50), 255, 10);
  result = (((wallend1-hitloc)dot(hitloc-tracestart)>0) && ((wallend2-hitloc) dot (hitloc-tracestart)>0));
  if(result) scaleglow=1; else scaleglow = 0.75;
  return(result);
}









function tick(float deltatime)
{
 // debug function

  if(scaleglow <= default.scaleglow) return;
  else scaleglow = scaleglow - deltatime;
  if(scaleglow <= default.scaleglow){
   //  multiskins[0]=texture'wallbluetexture';
     scaleglow=default.scaleglow;
     }
}

function timer()
{
// set by pawn if needed for auto fadeout i.e. in snake game
gotostate('FadingOut');
}


// when creator of this wall is killed, it fades into the floor
State FadingOut {
	simulated function BeginState() {
		RemoteRole=ROLE_SimulatedProxy;
		SetTimer(mintrail, false);
	}

	simulated function Timer() {
		if (!bFading) {
			Style=STY_Translucent;
			ScaleGlow=0.5;
			SetCollision(false, false, false);
			bCollideWorld=false;
			bProjTarget=false;
			SetPhysics(PHYS_Projectile);
			Velocity.Z=-80;
			SetTimer(5.0, false);
			bFading=true;
		} else {
			destroy();
		}
	}
}

/*
function SizeWall(int i) {
	if (i>5) log("warning, big wall size "$i$" added");
	switch (i) {
		case 0:log("warning, 0 sized wall added"); destroy(); break;
		case 1:SetCollisionSize(25, CollisionHeight); Mesh=LodMesh'Wall1'; break;
		case 2:SetCollisionSize(50, CollisionHeight); Mesh=LodMesh'Wall2'; break;
		case 3:SetCollisionSize(75, CollisionHeight); Mesh=LodMesh'Wall3'; break;
		case 4:SetCollisionSize(100, CollisionHeight); Mesh=LodMesh'Wall4'; break;
		default:SetCollisionSize(125, CollisionHeight); Mesh=LodMesh'Wall5'; break;
		//case 6:SetCollisionSize(150, CollisionHeight); DrawScale=1.5; Mesh=LodMesh'Wall1'; break;
		//case 7:SetCollisionSize(175, CollisionHeight); DrawScale=1.75; Mesh=LodMesh'Wall1'; break;
	}
}
 */

function float sizewall(vector from ,vector to)
{
 local float newZ, distance,x,y;
 local vector newloc;
 //log(" Sizing, from, to = "@from@to);
 distance = VSize((from * vect(1,1,0)) - (to* vect(1,1,0)));
 if(distance < 32) distance =32;
 wlen=32;
 Mesh=Mesh'panel2x4';

 if(distance > 65)
   {
     wlen = 64;
     mesh=mesh'panel4x4';
   }
 if( distance > 129 )
   {
     wlen = 128;
     mesh=mesh'panel8x4';
   }
 if( distance >  257)
   {
     wlen=192;
     mesh=mesh'panel12x4';
   }
 //log(" Sizing wall, distance ="$distance);
 DrawScale = distance/wlen;
 //drawscale=drawscale * 1.05;
 //log("drawscale = "$drawscale);
 newz=drawscale*64 ; // wall mesh is 64 uu high
 newz=(newz/2)-64 ; // we want 64 uu of the wall to poke up above the ground
 //log("newz = "$newz);
 newloc=to - vector(rotation)*drawscale*(wlen/2) ;
 newloc.Z=(to.Z-newz)- 42 ; //current bike model has orign about 42 UU above ground and to is set from bike models location
 //log("newloc="$newloc);
 setlocation(newloc);
 return( distance);
 log(self$"collison properties: radius"@collisionradius@" height"@collisionHeight);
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
      bHorizontal=False
      WallWidth=35.000000
      DistanceFromEndOfLastWall=0.000000
      mintrail=0.500000
      Creator=None
      endpoint=(X=0.000000,Y=0.000000,Z=0.000000)
      bFading=False
      wlen=0.000000
      TeamWallSkins(0)=Texture'UTron.Skins.WallBlueTexture'
      TeamWallSkins(1)=Texture'UTron.Skins.WallRedTexture'
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.panel2x4'
      ScaleGlow=0.950000
      bUnlit=True
      CollisionRadius=400.000000
      CollisionHeight=36.000000
      bCollideActors=True
      bBlockActors=True
      bProjTarget=True
}

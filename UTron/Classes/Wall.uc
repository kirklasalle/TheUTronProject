//-----------------------------------------------------------
// class used for the Light Cycle walls
//
// collision assumes walls to be oriented to the x/y axes
//-----------------------------------------------------------
class Wall extends Actor;

#exec TEXTURE IMPORT NAME=WallBlueTexture FILE=Textures\BlueTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallRedTexture FILE=Textures\RedTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallGreenTexture FILE=Textures\GreenTexture.pcx GROUP=Skins LODSET=2
#exec TEXTURE IMPORT NAME=WallYellowTexture FILE=Textures\YellowTexture.pcx GROUP=Skins LODSET=2

#exec MESH IMPORT MESH=panel2x4 ANIVFILE=MODELS\2x4panel_a.3d DATAFILE=MODELS\2x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel2x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel2x4 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel2x4 MESH=panel2x4
#exec MESHMAP SCALE MESHMAP=panel2x4 X=1.0 Y=1.0 Z=1.0
#exec MESHMAP SETTEXTURE MESHMAP=panel2x4 NUM=0 TEXTURE=WallBlueTexture

#exec MESH IMPORT MESH=20square ANIVFILE=MODELS\2x4panel_a.3d DATAFILE=MODELS\2x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=20square X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=20square SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=20square MESH=20square
#exec MESHMAP SCALE MESHMAP=20square X=1.0 Y=1.0 Z=1.0
#exec MESHMAP SETTEXTURE MESHMAP=20square NUM=0 TEXTURE=WallBlueTexture

#exec MESH IMPORT MESH=panel4x4 ANIVFILE=MODELS\4x4panel_a.3d DATAFILE=MODELS\4x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel4x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel4x4 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel4x4 MESH=panel4x4
#exec MESHMAP SCALE MESHMAP=panel4x4 X=1.0 Y=1.0 Z=1.0
#exec MESHMAP SETTEXTURE MESHMAP=panel4x4 NUM=0 TEXTURE=WallBlueTexture

#exec MESH IMPORT MESH=panel8x4 ANIVFILE=MODELS\8x4panel_a.3d DATAFILE=MODELS\8x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel8x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel8x4 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel8x4 MESH=panel8x4
#exec MESHMAP SCALE MESHMAP=panel8x4 X=1.0 Y=1.0 Z=1.0
#exec MESHMAP SETTEXTURE MESHMAP=panel8x4 NUM=0 TEXTURE=WallBlueTexture

#exec MESH IMPORT MESH=panel12x4 ANIVFILE=MODELS\12x4panel_a.3d DATAFILE=MODELS\12x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel12x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel12x4 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel12x4 MESH=panel12x4
#exec MESHMAP SCALE MESHMAP=panel12x4 X=1.0 Y=1.0 Z=1.0
#exec MESHMAP SETTEXTURE MESHMAP=panel12x4 NUM=0 TEXTURE=WallBlueTexture

var bool bHorizontal;		// the orientation of the wall (birds eye view)
var float WallWidth;		// how thick the wall is for collision purposes
var float DistanceFromEndOfLastWall;
var float mintrail;
var Actor Creator;		// thing that created this wall
var vector endpoint;
var bool bFading;
var float wlen;       // length of wall mesh used (when drawscale == 1 )

var texture TeamWallSkins[4];

function BeginPlay() {
	local rotator NewRotation;
	NewRotation=Rotation;
	NewRotation.Pitch=0;
	NewRotation.Roll=0;
	SetRotation(NewRotation);
	disable('bump');
	disable('touch');
}

function bool Collides(vector v) {
	local rotator NewRotation;
	local float X, Y;

	NewRotation=Rotation;
	NewRotation.Yaw=NewRotation.Yaw & 65535;

	if ( (NewRotation.Yaw>8129 && NewRotation.Yaw<24576) ||
				(NewRotation.Yaw>40960 && NewRotation.Yaw<57344) ) {
		bHorizontal=false;
	} else {
		bHorizontal=true;
	}

	X=abs(Location.X-v.X);	// horizontal distance from wall centre
	Y=abs(Location.Y-v.Y);  // vertical distance from wall's centre

	if (bHorizontal) {
		return (Y<=WallWidth);
	}
	return (X<=WallWidth);
}

function bool traces (vector tracestart, vector hitloc)
{
  local vector wallend1, wallend2;
  local bool result;
  wallend1 = (location + (wlen*(drawscale/2))*vector(rotation))*vect(1,1,0);
  wallend2 = (location - (wlen*drawscale/2)*vector(rotation))*vect(1,1,0);
  result = (((wallend1-hitloc)dot(hitloc-tracestart)>0) && ((wallend2-hitloc) dot (hitloc-tracestart)>0));
  if(result) scaleglow=1; else scaleglow = 0.75;
  return(result);
}

function tick(float deltatime)
{
  if(scaleglow <= default.scaleglow) return;
  else scaleglow = scaleglow - deltatime;
  if(scaleglow <= default.scaleglow){
     scaleglow=default.scaleglow;
  }
}

function timer()
{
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

function float sizewall(vector from, vector to)
{
	local float distance;
	local vector newloc;
	local rotator newrot;

	distance = VSize((to - from) * vect(1,1,0));
	if (distance < 16.0)
		distance = 16.0;

	// Pick appropriate panel mesh based on distance
	if (distance > 384.0)
	{
		wlen = 512.0;
		Mesh = Mesh'panel12x4';
	}
	else if (distance > 192.0)
	{
		wlen = 256.0;
		Mesh = Mesh'panel8x4';
	}
	else if (distance > 96.0)
	{
		wlen = 128.0;
		Mesh = Mesh'panel4x4';
	}
	else
	{
		wlen = 64.0;
		Mesh = Mesh'panel2x4';
	}

	DrawScale = distance / wlen;

	// Orient wall along direction of travel
	newrot = rotator(to - from);
	newrot.Pitch = 0;
	newrot.Roll = 0;
	SetRotation(newrot);

	// Center between start and end
	newloc = (from + to) * 0.5;
	// Origin of 3D wall mesh is at bottom-center (Z = 0)
	// Floor is 32 units below bike origin (to.Z - 32)
	newloc.Z = to.Z - 32.0;

	SetLocation(newloc);
	SetCollisionSize(distance * 0.5 + 20.0, 32.0);

	return distance;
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
      wlen=64.000000
      TeamWallSkins(0)=Texture'UTron.Skins.WallRedTexture'
      TeamWallSkins(1)=Texture'UTron.Skins.WallBlueTexture'
      TeamWallSkins(2)=Texture'UTron.Skins.WallGreenTexture'
      TeamWallSkins(3)=Texture'UTron.Skins.WallYellowTexture'
      DrawType=DT_Mesh
      Mesh=Mesh'UTron.panel2x4'
      Skin=Texture'UTron.Skins.WallBlueTexture'
      MultiSkins(0)=Texture'UTron.Skins.WallBlueTexture'
      ScaleGlow=1.000000
      AmbientGlow=255
      bUnlit=True
      CollisionRadius=35.000000
      CollisionHeight=32.000000
      bCollideActors=True
      bBlockActors=True
      bProjTarget=True
}

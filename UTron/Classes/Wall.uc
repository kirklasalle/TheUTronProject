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

#exec MESH IMPORT MESH=panel20 ANIVFILE=MODELS\20square_a.3d DATAFILE=MODELS\20square_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel20 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel20 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel20 MESH=panel20
#exec MESHMAP SCALE MESHMAP=panel20 X=1.0 Y=1.0 Z=1.0
#exec MESHMAP SETTEXTURE MESHMAP=panel20 NUM=0 TEXTURE=WallBlueTexture

#exec MESH IMPORT MESH=panel2x4 ANIVFILE=MODELS\2x4panel_a.3d DATAFILE=MODELS\2x4panel_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel2x4 X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel2x4 SEQ=All STARTFRAME=0 NUMFRAMES=1
#exec MESHMAP NEW MESHMAP=panel2x4 MESH=panel2x4
#exec MESHMAP SCALE MESHMAP=panel2x4 X=1.0 Y=1.0 Z=1.0
#exec MESHMAP SETTEXTURE MESHMAP=panel2x4 NUM=0 TEXTURE=WallBlueTexture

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

#exec MESH IMPORT MESH=panel_lead ANIVFILE=MODELS\panel_lead_a.3d DATAFILE=MODELS\panel_lead_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=panel_lead X=0 Y=0 Z=0
#exec MESH SEQUENCE MESH=panel_lead SEQ=All STARTFRAME=0 NUMFRAMES=16
#exec MESH SEQUENCE MESH=panel_lead SEQ=Grow STARTFRAME=0 NUMFRAMES=16
#exec MESHMAP NEW MESHMAP=panel_lead MESH=panel_lead
#exec MESHMAP SCALE MESHMAP=panel_lead X=1.0 Y=1.0 Z=1.0
#exec MESHMAP SETTEXTURE MESHMAP=panel_lead NUM=0 TEXTURE=WallBlueTexture

var float mintrail;
var Actor Creator;
var Wall NextRiderWall;
var bool bFading;
var float wlen;
var float RepCollisionRadius;

replication
{
    reliable if (Role == ROLE_Authority)
        RepCollisionRadius;
}
var bool bHorizontal;
var float WallWidth;
var float DistanceFromEndOfLastWall;
var vector endpoint;

var texture TeamWallSkins[4];

function BeginPlay() {
	local rotator NewRotation;
	NewRotation = Rotation;
	NewRotation.Pitch = 0;
	NewRotation.Roll = 0;
	SetRotation(NewRotation);
}

function bool Collides(vector v) {
	local vector localV;
	local vector wallDir;

	wallDir = vector(Rotation);
	localV = v - Location;

	if (abs(localV dot wallDir) > (wlen * 0.5 + 15.0))
		return false;

	if (abs(localV dot (vect(0,0,1) cross wallDir)) > 25.0)
		return false;

	return true;
}

function timer()
{
	gotostate('FadingOut');
}

State FadingOut {
	simulated function BeginState() {
		RemoteRole = ROLE_SimulatedProxy;
		SetTimer(mintrail, false);
	}

	simulated function Timer() {
		if (!bFading) {
			Style = STY_Translucent;
			ScaleGlow = 0.5;
			SetCollision(false, false, false);
			bCollideWorld = false;
			bProjTarget = false;
			SetPhysics(PHYS_Projectile);
			Velocity.Z = -80;
			SetTimer(5.0, false);
			bFading = true;
		} else {
			destroy();
		}
	}
}

function float SizeLeadWall(vector from, vector to)
{
	local float distance;
	local vector newloc;
	local rotator newrot;

	distance = VSize((to - from) * vect(1,1,0));
	if (distance < 4.0)
		distance = 4.0;

	Mesh = Mesh'panel_lead';
	DrawScale = 1.0;
	AnimSequence = 'Grow';
	AnimFrame = FClamp(distance / 128.0, 0.0, 1.0);

	newrot = rotator(to - from);
	newrot.Pitch = 0;
	newrot.Roll = 0;
	SetRotation(newrot);

	newloc = from;
	newloc.Z = to.Z - 32.0;

	SetLocation(newloc);
	RepCollisionRadius = distance * 0.5 + 4.0;
	SetCollisionSize(RepCollisionRadius, 18.0);
	return distance;
}

function float SizeWall(vector from, vector to)
{
	local float distance;
	local vector newloc;
	local rotator newrot;

	distance = VSize((to - from) * vect(1,1,0));
	if (distance < 8.0)
		distance = 8.0;

	Mesh = Mesh'panel4x4';
	wlen = 128.0;
	DrawScale = 1.0;

	newrot = rotator(to - from);
	newrot.Pitch = 0;
	newrot.Roll = 0;
	SetRotation(newrot);

	newloc = (from + to) * 0.5;
	newloc.Z = to.Z - 32.0;

	SetLocation(newloc);
	RepCollisionRadius = distance * 0.5 + 4.0;
	SetCollisionSize(RepCollisionRadius, 18.0);

	return distance;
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

simulated event Tick(float DeltaTime)
{
    Super.Tick(DeltaTime);
    if (Role < ROLE_Authority && RepCollisionRadius > 0.0 && Abs(CollisionRadius - RepCollisionRadius) > 0.5)
        SetCollisionSize(RepCollisionRadius, 18.0);
}

defaultproperties
{
      bHorizontal=False
      WallWidth=35.000000
      DistanceFromEndOfLastWall=0.000000
      endpoint=(X=0.000000,Y=0.000000,Z=0.000000)
      mintrail=0.500000
      Creator=None
      NextRiderWall=None
      bFading=False
      wlen=128.000000
      TeamWallSkins(0)=Texture'UTron.Skins.WallRedTexture'
      TeamWallSkins(1)=Texture'UTron.Skins.WallBlueTexture'
      TeamWallSkins(2)=Texture'UTron.Skins.WallGreenTexture'
      TeamWallSkins(3)=Texture'UTron.Skins.WallYellowTexture'
      DrawType=DT_Mesh
      Mesh=Mesh'UTron.panel4x4'
      Skin=Texture'UTron.Skins.WallBlueTexture'
      MultiSkins(0)=Texture'UTron.Skins.WallBlueTexture'
      ScaleGlow=2.000000
      AmbientGlow=255
      bUnlit=True
      CollisionRadius=64.000000
      CollisionHeight=18.000000
      bCollideActors=True
      bBlockActors=True
      bProjTarget=True
}

//-----------------------------------------------------------
//
//-----------------------------------------------------------
class tile extends Actor;
/// basic square tile mesh
#exec MESH IMPORT MESH=disktrail ANIVFILE=MODELS\disktrail_a.3d DATAFILE=MODELS\disktrail_d.3d X=0 Y=0 Z=0
#exec mesh ORIGIN MESH=disktrail X=0 Y=0 Z=0

#exec mesh SEQUENCE MESH=disktrail SEQ=All                      STARTFRAME=0 NUMFRAMES=1
#exec MESH SEQUENCE MESH=disktrail SEQ=trail                    STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP NEW   MESHMAP=disktrail MESH=disktrail
#exec MESHMAP SCALE MESHMAP=disktrail X=0.2 Y=0.08 Z=0.08

#exec TEXTURE IMPORT NAME=Jpickup_01 FILE=Textures\Jpickup_01.PCX GROUP=skins FLAGS=2
#exec MESHMAP SETTEXTURE MESHMAP=disktrail NUM=1 TEXTURE=Jpickup_01

// two poly arrowhead mesh

#exec mesh IMPORT MESH=arrowtile ANIVFILE=MODELS\2polyarrow_a.3d DATAFILE=MODELS\2polyarrow_d.3d X=0 Y=0 Z=0
#exec mesh ORIGIN MESH=arrowtile X=0 Y=0 Z=0

#exec mesh SEQUENCE MESH=arrowtile SEQ=All  STARTFRAME=0 NUMFRAMES=1

#exec MESHMAP new MESHMAP=arrowtile MESH=arrowtile 
#exec MESHMAP scale MESHMAP=arrowtile X=0.1 Y=0.1 Z=0.2

#exec texture IMPORT NAME=arrowtex FILE=Textures\Parrowtex1.pcx GROUP=Skins FLAGS=2
//#exec texture IMPORT name=arrowtex FILE=Parrowtex1.pcx GROUP=Skins PALETTE=parrowtex1
#exec meshMAP SETTEXTURE meshMAP=arrowtile NUM=1 texture=arrowtex

// single poly isocelese triangle mesh

#exec MESH IMPORT MESH=isotri ANIVFILE=MODELS\isotri_a.3d DATAFILE=MODELS\isotri_d.3d X=0 Y=0 Z=0
#exec MESH ORIGIN MESH=isotri X=0 Y=0 Z=0

#exec mesh SEQUENCE MESH=isotri SEQ=All STARTFRAME=0 NUMFRAMES=1
//#exec MESH SEQUENCE MESH=isotri SEQ=??? STARTFRAME=0 NUMFRAMES=30

#exec MESHMAP NEW MESHMAP=isotri MESH=isotri
#exec MESHMAP scale MESHMAP=isotri X=0.3 Y=0.3 Z=0.3
// no texture yet 
//#exec TEXTURE IMPORT NAME=Jtex1 FILE=texture1.pcx GROUP=Skins FLAGS=2
//#exec TEXTURE IMPORT NAME=Jtex1 FILE=texture1.pcx GROUP=Skins PALETTE=Jtex1
//#exec MESHMAP SETTEXTURE MESHMAP=isotri NUM=1 TEXTURE=Jtex1


var() bool bInvulnerable,bNoExplode;
var rotator spin;
var vector x,y,z;
var() float searchradius;
var tile neighbours[26];
var int num_neighbours, nindex;
var tile nearby;



event prebeginplay()
{
  neighbourscan();
  super.prebeginplay();
}

function neighbourscan()
{
 num_neighbours=0;
  // scan for neighbours in area and collect them into array
  foreach RadiusActors(   class 'tile', Nearby ,SearchRadius)
         if(nearby != self && num_neighbours < 26)
            {
              neighbours[num_neighbours]=nearby;
              num_neighbours ++;
            }
}

state spinout       // fly away and die
{

function tick(float delattime)
     {
       setrotation(rotation+spin);
     }

 function beginstate()
   {
    disable('tick');

    bCollideWorld=true;
   }

   function landed(vector hitnormal)
    {
      destroy();
    }

 begin:
    scaleglow=1;
    sleep(frand()*10+1);  // spread the load a bit :-)
    spin = rotator(vrand())*0.2;
    scaleglow = 2;
    getaxes(rotation,x,y,z);
    setphysics(PHYS_Falling);
    velocity=((frand()*1500+500)*(-1))*z+(frand()*300*y);
    enable('tick');
 }

defaultproperties
{
      bInvulnerable=False
      bNoExplode=False
      spin=(Pitch=0,Yaw=0,Roll=0)
      X=(X=0.000000,Y=0.000000,Z=0.000000)
      Y=(X=0.000000,Y=0.000000,Z=0.000000)
      Z=(X=0.000000,Y=0.000000,Z=0.000000)
      searchradius=48.000000
      neighbours(0)=None
      neighbours(1)=None
      neighbours(2)=None
      neighbours(3)=None
      neighbours(4)=None
      neighbours(5)=None
      neighbours(6)=None
      neighbours(7)=None
      neighbours(8)=None
      neighbours(9)=None
      neighbours(10)=None
      neighbours(11)=None
      neighbours(12)=None
      neighbours(13)=None
      neighbours(14)=None
      neighbours(15)=None
      neighbours(16)=None
      neighbours(17)=None
      neighbours(18)=None
      neighbours(19)=None
      neighbours(20)=None
      neighbours(21)=None
      neighbours(22)=None
      neighbours(23)=None
      neighbours(24)=None
      neighbours(25)=None
      num_neighbours=0
      nindex=0
      nearby=None
      bDirectional=True
      bEdShouldSnap=True
      DrawType=DT_Mesh
      Mesh=LodMesh'UTron.disktrail'
      bUnlit=True
      CollisionRadius=64.000000
      CollisionHeight=64.000000
      bCollideActors=True
      bProjTarget=True
}

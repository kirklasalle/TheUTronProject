class LDot extends Actor;
//used to extend Effects; 


var float angle; 
var float speed;
var texture TeamTexture[4];

var bool bLockedOnTarget;
var PlayerReplicationInfo PRI;

var Canvas canvas, Drawtext;



simulated function PostBeginPlay()
{
	speed = (FRand()*4) + 5;
}

defaultproperties
{
      Angle=0.000000
      speed=0.000000
      TeamTexture(0)=None
      TeamTexture(1)=None
      TeamTexture(2)=None
      TeamTexture(3)=None
      bLockedOnTarget=False
      PRI=None
      Canvas=None
      DrawText=None
      RemoteRole=ROLE_None
      Style=STY_Translucent
      Texture=Texture'UnrealShare.SKEffect.Skj_a00'
      DrawScale=0.150000
      AmbientGlow=128
      bUnlit=True
      SoundRadius=12
      SoundVolume=255
      SoundPitch=200
      LightBrightness=255
      LightSaturation=255
      LightRadius=5
}

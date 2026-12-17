class RadarHUDMutator expands Mutator;

//======Radar Textures==================================================
#exec TEXTURE IMPORT FILE=Textures\radar.pcx NAME=radar MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\good_blip.pcx NAME=good_blip MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\bad_blip.pcx NAME=bad_blip MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\proj_blip.pcx NAME=proj_blip MIPS=OFF FLAGS=2

//team blips
#exec TEXTURE IMPORT FILE=Textures\blipR.pcx NAME=blipR MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipB.pcx NAME=blipB MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipG.pcx NAME=blipG MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\blipY.pcx NAME=blipY MIPS=OFF FLAGS=2

//team Cycle blips
#exec TEXTURE IMPORT FILE=Textures\cblipRed.pcx NAME=cblipRed MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\cblipBlue.pcx NAME=cblipBlue MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\cblipgreen.pcx NAME=cblipgreen MIPS=OFF FLAGS=2
#exec TEXTURE IMPORT FILE=Textures\CblipYellow.pcx NAME=CblipYellow MIPS=OFF FLAGS=2

var bool Initialized;
var bool postonce;
var texture radarIcon;
var texture radarBlipIcon;
var PlayerPawn PlayerOwner;
var float current_radius;
var float radius;
var bool showItems;
var bool showEnemies;
var bool showTeammates;

function PostBeginPlay()
{
  local PlayerPawn P;

  if( Initialized ) return;
  Initialized = true;

  super.PostBeginPlay();

  ForEach AllActors(class'PlayerPawn', P) PlayerOwner = P;

  RegisterHUDMutator();
  radius = 150;
  current_radius = radius;
  showItems = true;
  showEnemies = true;
  showTeammates = true;
}

Function Tick (float Deltatime) 
{ 
  local PlayerPawn P;

  Super.Tick(DeltaTime); 

  if (!bHudMutator) 
    RegisterHUDMutator(); 

  if( PlayerOwner == None ) ForEach AllActors(class'PlayerPawn', P) PlayerOwner = P;

}

simulated function PostRender(canvas C)
{
	local float Scale;
        local Actor act;
        local vector position;
        local float theta;
        local float cosT;
        local float sinT;
        local int x, y;

        super.PostRender(C);

        Scale = ChallengeHUD(PlayerOwner.MyHUD).Scale;

        C.Style = ERenderStyle.STY_Translucent;
	C.SetPos( 0, 0);
        C.DrawColor.R = 50;
        C.DrawColor.G = 50;
        C.DrawColor.B = 50;
	C.DrawIcon( radarIcon, Scale);

        if( current_radius < radius ) current_radius = current_radius + 1;
        else if( current_radius > radius ) current_radius = current_radius - 1;

        C.Font = C.SmallFont;
        C.SetPos( 500 * Scale, 500 * Scale );
        C.DrawColor.R = 64;
        C.DrawColor.G = 255;
        C.DrawColor.B = 255;
        C.DrawText( "Max Range: "$int(current_radius) );

        theta =  (16384 - PlayerOwner.Rotation.Yaw) * Pi / 32768;
        cosT = Cos( theta );
        sinT = Sin( theta );
        
        foreach AllActors( class'Actor', act )
        {
          if( act != None && (Inventory(act) != None || Pawn(act) != None) )
          {
            if( act.IsA('Inventory') )
            {
              C.DrawColor.R = 0;
              C.DrawColor.G = 255;
              C.DrawColor.B = 0;
              if( !showItems || Inventory(act).bActive || Inventory(act).bHeldItem )
              {
                continue;
              }
            } else {
              if( Pawn(act).PlayerReplicationInfo.Team == 255 ||
                  Pawn(act).PlayerReplicationInfo.Team != PlayerOwner.PlayerReplicationInfo.Team )
              {
                if( !showEnemies ) continue;
                C.DrawColor.R = 255;
                C.DrawColor.G = 0;
                C.DrawColor.B = 0;
              } else {
                if( !showTeammates ) continue;
                C.DrawColor.R = 0;
                C.DrawColor.G = 128;
                C.DrawColor.B = 255;
              }
            }
            position = act.Location - PlayerOwner.Location;

            if( (position.Z < 500 && position.Z > -500 ) && 
                (position.X*position.X + position.Y*position.Y) / 100 <= (current_radius*current_radius) )
            {
              x = position.X * cosT - position.Y * sinT;
              x = x*128/current_radius;

              y = position.X * sinT + position.Y * cosT;
              y = y*128/current_radius;

              C.DrawColor.A = 255.0 * abs(position.Z)/500.0;
              C.SetPos( (128 - x/10 - 2) * Scale, (128 - y/10 - 2)*Scale );
              C.DrawIcon( radarBlipIcon, Scale );
            }
          }
        }

        
	if( NextHUDMutator != None )
		NextHUDMutator.PostRender( C );
}

function Mutate(string MutateString, PlayerPawn Sender)
{

        if( Sender == PlayerOwner )
        {

          if (MutateString ~= "toggleEnemies")
          {
            showEnemies = !showEnemies;
          } else if (MutateString ~= "toggleItems") {
            showItems = !showItems;
          } else if (MutateString ~= "toggleTeammates") {
            showTeammates = !showTeammates;
          } else if (MutateString ~= "zoomout") {
            radius += 10;
          } else if (MutateString ~= "zoomin") {
            radius -= 10;
            if( radius < 10 ) radius = 10;
          }

        }

	if ( NextMutator != None )
		NextMutator.Mutate(MutateString, Sender);
}

defaultproperties
{
      Initialized=False
      postonce=False
      radarIcon=Texture'UTronHUD.Icons.radar'
      radarBlipIcon=Texture'UTron.proj_blip'
      PlayerOwner=None
      current_radius=0.000000
      Radius=0.000000
      showItems=False
      showEnemies=False
      showTeammates=False
}

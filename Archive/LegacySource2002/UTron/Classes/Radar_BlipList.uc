//----------------//
// Radar_BlipList //
//----------------//

class Radar_BlipList extends Actor;

var Texture Tex, TeamBlips[4];
var globalconfig float BlipLife;
var float HUDx, HUDy;
var projectile Discflying;

var Radar_BlipList NextBlip;

defaultproperties
{
      Tex=None
      TeamBlips(0)=Texture'UTron.blipR'
      TeamBlips(1)=Texture'UTron.blipB'
      TeamBlips(2)=Texture'UTron.blipG'
      TeamBlips(3)=Texture'UTron.blipY'
      BlipLife=0.500000
      HUDX=0.000000
      HUDy=0.000000
      Discflying=None
      NextBlip=None
      bHidden=True
}

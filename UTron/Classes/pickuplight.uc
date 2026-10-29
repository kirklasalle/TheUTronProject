//-----------------------------------------------------------
// just a moveable light so it can follow the pickup which spawns it  around
//-----------------------------------------------------------
class pickuplight extends Light;
//
// just deleted the comment above in this new version :-)

defaultproperties
{
      bStatic=False
      bNoDelete=False
      Rotation=(Pitch=-16384)
      bDirectional=True
      LightRadius=16
      LightCone=77
      bCorona=True
}

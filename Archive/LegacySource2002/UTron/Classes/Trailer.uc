// ====================================================================
//  Class:  UTron.Trailer
//  Parent: Engine.Effects
// Generic trailer effect from Chimeric tutorial
//  Trails - author: [mr.self-destruct] 
//  Implimentation - Kirk "KennyLives" LaSalle
// ====================================================================

class Trailer extends Effects;


// Position in trail & maximum number of trails
var int Pos, MaxTrails;
// Next part of the trail, Owner is used to keep track of previous part of trail
var Trailer Next;
// Time delay to lag the trail updating by
var float lagBy;
var float cntr;
// What to spawn as trails
var class<Trailer>TrailerClass;
// Location on a cylinder around the object being trailed that trail should appear from
// X = radius, Y = elevation, Z = angle, e.g. 10UUs directly behind at same level would be vector(10,0,180)
var vector TrailOffset;

replication
{
  unreliable if (ROLE == ROLE_Authority)
    Pos;
}

// Make sure the whole trail gets destroyed at once
simulated function Destroyed()
{
  Super.Destroyed();

  if (Next != None)
    Next.Destroy();
}

// Update the trailer
simulated function Update()
{
  local vector Offset;
  local float Alpha, X, Y;

  // Call Update() on next trail
  if (Next != None)
    Next.Update();

  // Move to where the previous part of the trail was (or player location for that matter)
  if (Pos == 0)
  {
    // Convert Owner horizontal rotation into radians
    Alpha = Owner.Rotation.Yaw / 10430.2192;
    // Rotate it through TrailOffset.Z
    Alpha += (TrailOffset.Z / 180 * Pi);
    if (Alpha > 2 * Pi)
      Alpha -= 2 * Pi;
    // Calculate cylinder co'ordinates
    X = TrailOffset.X * Cos(Alpha);
    Y = TrailOffset.X * Sin(Alpha);
    Offset.X = X;
    Offset.Y = Y;
    Offset.Z = TrailOffset.Y;
    SetLocation(Owner.Location + Offset);
  }
  else
    SetLocation(Owner.Location);
  SetRotation(Owner.Rotation);

  // Spawn additional trails as necessary
  if (Pos < MaxTrails && Next == None)
  {
    Next = Spawn(TrailerClass, self,, Location, Rotation);
    Next.Pos = Pos + 1;
  }
}

// Handle updating of trail location
simulated function Tick(float DeltaTime)
{
  // Destroy if there's no owner
  if (Owner == None)
    Destroy();

  // First trail should tell next trail to update & so on
  if (Pos > 0)
    return;

  cntr += DeltaTime;
  // Lag location update by lagBy ticks
  if (cntr >= lagBy)
  {
    cntr = 0.0;
    Update();
  }
}

defaultproperties
{
      pos=0
      MaxTrails=4
      Next=None
      lagBy=0.200000
      cntr=0.000000
      TrailerClass=Class'UTron.Trailer'
      TrailOffset=(X=0.000000,Y=0.000000,Z=0.000000)
      bNetTemporary=False
}

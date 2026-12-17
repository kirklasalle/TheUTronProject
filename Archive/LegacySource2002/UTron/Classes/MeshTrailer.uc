// ====================================================================
//  Class:  UTron.MeshTrailer
//  Parent: UTron.Trailer
//
//  <Enter a description here>
// ====================================================================

// Motion trails for something with a mesh
class MeshTrailer extends Trailer;
#exec OBJ LOAD FILE=..\Textures\AlfaFX.utx

simulated function PostBeginPlay()
{
  // Set mesh & anims
  Mesh = Owner.Mesh;
  AnimFrame = Owner.AnimFrame;
  AnimSequence = Owner.AnimSequence;
  AnimRate = Owner.AnimRate;
  TweenRate = Owner.TweenRate;
  AnimMinRate = Owner.AnimMinRate;
  AnimLast = Owner.AnimLast;
  bAnimLoop = Owner.bAnimLoop;
  bAnimFinished = Owner.bAnimFinished;

  Super.PostBeginPlay();
}

// Update the trailer
simulated function Update()
{
  local vector Offset;
  local float Alpha, X, Y;

  // Update animation
  AnimFrame = Owner.AnimFrame;
  AnimSequence = Owner.AnimSequence;
  AnimRate = Owner.AnimRate;
  TweenRate = Owner.TweenRate;
  AnimMinRate = Owner.AnimMinRate;
  AnimLast = Owner.AnimLast;
  bAnimLoop = Owner.bAnimLoop;
  bAnimFinished = Owner.bAnimFinished;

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

defaultproperties
{
      lagBy=0.100000
      TrailerClass=Class'UTron.MeshTrailer'
      DrawType=DT_Mesh
      Skin=FireTexture'AlfaFX.Lion3'
}

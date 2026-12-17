// By Mr.Self-Destruct
class MoveableViewPlayer extends TournamentPlayer;

// Variables for moveable view
var int CRadius, CElevation;
var float CAngle;

// Exec functions to move the camera

// Move camera up
exec function CUp()
{
  CElevation += 2;
  if (CElevation > 200)
    CElevation = 200;
}

// Move camera down
exec function CDown()
{
  CElevation -= 2;
  if (CElevation < -200)
    CElevation = -200;
}

// Rotate camera clockwise
exec function CRotC()
{
  CAngle += 0.0698;
  if (CAngle > 2 * Pi)
    CAngle -= 2 * Pi;
}

// Rotate camera anti-clockwise
exec function CRotAC()
{
  CAngle -= 0.0698;
  if (CAngle < 0)
    CAngle += 2 * Pi;
}

// Move camera closer
exec function CCloser()
{
  CRadius -= 2;
  if (CRadius < 0)
    CRadius = 0;
}

// Move camera further away
exec function CFurther()
{
  CRadius += 2;
  if (CRadius > 200)
    CRadius = 200;
}

// Reset camera to its original position
exec function CReset()
{
  CRadius = default.CRadius;
  CAngle = default.CAngle;
  CElevation = default.CElevation;
}

// Neat new behind view...can be rotated in a cynlinder around the player
function CalcBehindView(out vector CameraLocation, out rotator CameraRotation, float Dist)
{
  local float Alpha, X, Y;
  local vector HitLocation, HitNormal;

  // Convert ViewRotation.Yaw into radians
  Alpha = ViewRotation.Yaw / 10430.2192;
  // Rotate it through CAngle
  Alpha += CAngle;
  if (Alpha > 2 * Pi)
    Alpha -= 2 * Pi;
  // Calculate co'ordinates for camera
  X = CRadius * Cos(Alpha);
  Y = CRadius * Sin(Alpha);
  // Set camera location
  CameraLocation.Z += CElevation;
  CameraLocation.X += X;
  CameraLocation.Y += Y;
  // Trace to camera location to find if there is an obstruction
  if (Trace(HitLocation, HitNormal, CameraLocation, Location) != None)
    CameraLocation = HitLocation + HitNormal;
  // Set camera rotation to face player
  CameraRotation = rotator(Location - CameraLocation);
}

defaultproperties
{
      CRadius=60
      CElevation=40
      CAngle=0.000000
}

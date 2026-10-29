// ====================================================================
//  Class:  UTron.UTronRADAR_HUD
//  Parent: Botpack.ChallengeTeamHUD
//
//  <Enter a description here>
// ====================================================================

class UTronRADAR_HUD extends UTronHUD;

	
/*
Simulated function Tick(float DeltaTime)
{
	local Pawn p;
	local vector X, Y, Z, v1, v2, delX, delZ, delY;
	
	foreach RadiusActors( class'Pawn', p, 3000.0, PlayerOwner.Location )

	{

	delX = p.Location.X - PlayerOwner.Location.X; 
	// Change in X from Player to target

	delY = p.Location.Y - PlayerOwner.Location.Y; 
	// Change in Y from Player to target

	delZ = p.Location.Z - PlayerOwner.Location.Z; 
	// Change in Elevation from Player 

	r = Sqrt(Square(delX) + Square(delY)); 
	// Dist. from Player to target

	t = Atan( (delY)/(delX) ); 
	// Direction of target

	r /= 85; 
	// Scale actual distance down for display of radar screen

	t -= (2*Pi) * (PlayerOwner.Rotation.Yaw/65535.0) - (0.5 * Pi); 
	// This compensates for the players rotation.

	if( delX >= 0 ) // If target is to the right or ahead
	Canvas.SetPos( radarX - (r * cos(t)) , radarY - (r * sin(t)) );

	if( delX < 0 ) // else its to the left
	Canvas.SetPos( radarX + (r * cos(t)) , radarY + (r * sin(t)) );

	//...
	//YourDisplayFunct();
	//...
	}
	

}
*/	

defaultproperties
{
}

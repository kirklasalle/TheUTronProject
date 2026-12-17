// ====================================================================
//  Class:  UTron.IdentityDisc
//  Parent: UTron.UTronTournamentPickup
//
//  <Enter a description here>
// ====================================================================

class IdentityDisc extends TournamentPickup;


function PickupFunction(Pawn Other)
{
	local Inventory I;
	 
	if ( I != None )
	{
		I.Mesh = Owner.Mesh;
		I.DrawScale = Owner.Drawscale;
		I.Fatness = Owner.Drawscale + 20;
		
	}
}

defaultproperties
{
}

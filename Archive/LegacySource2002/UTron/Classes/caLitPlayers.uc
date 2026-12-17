//=============================================================================
// caLitPlayers - lights up players so they are easier to identify
//		    - will use red/blue for teamgames, default for none teamgames
//=============================================================================
class caLitPlayers expands Mutator;


//=======================================
//Found this code and modifed it for UTron
//can't find the Author... Just for the Record, I've already
//coded this once before, why I have this here... laziness really ;-)
//pawn hue colors for remaining teams

function ModifyPlayer(Pawn Other)
{
	local Weapon newWeapon;
	
	Other.AmbientGlow = 120;
	Other.LightEffect=LE_NonIncidence;
	Other.LightType=LT_Steady;
	Other.LightRadius=10;
	Other.LightSaturation=0;
	Other.LightBrightness=255;
	Other.LightHue = 35; //New default hue

	if (Level.Game.bTeamGame)
	{
		if (Other.PlayerReplicationInfo.Team == 0)
			Other.LightHue = 0;
		else if (Other.PlayerReplicationInfo.Team == 1)
			Other.LightHue = 170;
		else if (Other.PlayerReplicationInfo.Team == 2)
			Other.LightHue = 100;
		else if (Other.PlayerReplicationInfo.Team == 3)
			Other.LightHue = 35;
		else if (Other.PlayerReplicationInfo.Team == 4)
			Other.LightHue = 200;
	}


	Super.ModifyPlayer(Other);
}

defaultproperties
{
}

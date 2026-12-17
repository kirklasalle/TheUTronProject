//=============================================================================
// TeamChangeWRI.
//
// This is the WRI that will open the TeamChange window.  It's main function is
// to setup a link between the WRI and the window.  The reason is to demonstrate
// how to allow your windows to validate information over the server.
//
// It then provides 2 functions to communicate between the client and the server.
// in this case, it asks the server to change the player's team and then acts on
// the response.
//
// This example is for demonstration purposes only.
//=============================================================================
class TeamChangeWRI expands WindowReplicationInfo;

replication
{

	// Functions that Server calls on the Client

	reliable if ( Role == ROLE_Authority)
		ProcessTeamChange;

	// Function the Client calls on the Server

	reliable if ( Role <ROLE_Authority )
		MenuChangeTeam;

}

// We need to override the SetupWindow function so that we can create
// the link between the UWindow and the WRI.   All WRI's automatically
// have access to the UWindow via the "TheWindow" member.  This step
// Allows the UWindow to have access to the WRI.

// The WRI will act as the communication link between the client and
// the server.

simulated function bool SetupWindow ()
{
	if ( Super.SetupWindow() )
	{
		// Set up the Link by pointing the UWindow to the WRI

		TeamChangeClient(TheWindow).MyWRI = Self;
	}

}

// ProcessTeamChange - This client-side function determines what we
// should do depending on the result of the server's attempt to change
// the teams.  In our  example, we simply close the window if the team
// change was allowed.

simulated function ProcessTeamChange(bool WasOk)
{

	// Check the results and act

	if (WasOk)
		TeamChangeClient(TheWindow).Close();

}

// MenuChangeTeam - This server-side function is called from the client's side of
// the WRI.  It asks the server to allow the player to change teams.  It then passes
// the results back to the client.

// This is only for demonstration ONLY and changes the player's team without
// restarting him.  In the real world this is bad, but this is an example.

function MenuChangeTeam(int NewTeam)
{
	local bool Ok;

	// Ask the server to change teams.

	Ok = Level.Game.ChangeTeam(Pawn(Owner),NewTeam);

	ProcessTeamChange(Ok);	// Send the results to the client
}

defaultproperties
{
      WindowClass=Class'UTron.TeamChangeClient'
      WinWidth=256
      WinHeight=256
}

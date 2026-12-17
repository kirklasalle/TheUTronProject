//=============================================================================
// TeamChangeMutator
//
// This example shows up to bring up a UWindow in a mutator using the
// WindowReplicationInfo class (WRI).
//
// This example is for demonstration purposes only.
//=============================================================================
class TeamChangeMutator expands Mutator;

var bool bInitialized;

// PostBeginPlay - Important mutator stuff :)

function PostBeginPlay()
{
	if (bInitialized)
		return;

	bInitialized = True;
}

// Mutate - In our example, we create a WRI (which creates our window)
// when the MUTATE ChangeTeam command is sent.

function Mutate(string MutateString, PlayerPawn Sender)
{

	local TeamChangeWRI WRI;
	local bool Ok;

	if (MutateString ~= "ChangeTeam")
	{

		// Check to see if a TeamChangeWRI for this player
		// already exists.

		ok = true;
		foreach AllActors(class 'TeamChangeWRI',WRI)
		{
			if (PlayerPawn(WRI.Owner) == Sender)
				Ok = false;
		}

		if (Ok)	// If there isn't a TeamChangeWRI, continue
		{

			// We open the window simply be spawning the TeamChangeWRI.  Make
			// sure you spawn it at the player's (Sender) location and that
			// you set the WRI's owner to the player.

			WRI = Spawn(class 'TeamChangeWRI',Sender,,Sender.Location);
			if (WRI==None)
			{
				Log("#### -- ServerRequestOpenWindow:: Fail:: Could not spawn WRI");
				return;
			}

			// That's in.. in 2 ticks, the window will appear.
		}
	}

	if ( NextMutator != None )
		NextMutator.Mutate(MutateString, Sender);
}

defaultproperties
{
      bInitialized=False
}

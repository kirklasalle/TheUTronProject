class BloodNotify extends SpawnNotify;

simulated event Actor
SpawnNotification(Actor A)
{
	local int i;

	if (A.IsA('Blood2') || A.IsA('UT_Blood2') || A.IsA('BloodSplat') || A.IsA('UT_BloodPuff'))
	{
		A.bHidden = true;
		for (i = 0; i < 8; i++)
			Spawn(class'DIGHitSpark',,,A.Location);
	}
	else if (A.IsA('UT_BloodPuff'))
	{
		A.bHidden = true;
	}
	else if (A.IsA('BloodSplat'))
	{
		A.bHidden = true;
	}
	else if (A.IsA('Carcass'))
	{
		A.bHidden = true;
	}

	//----------------------------
	//Test for recognizer carcass
	else if ( (A.IsA('Carcass')) && (A.IsA('RecognizerScripted')) ||
            (A.IsA('RecognizerBot')) || (A.IsA('RecoPawn')) ||
            (A.IsA('Recovader')) )
	{
		A.bHidden = false;
		return A;

	}
	//----------------------------

	else if (A.IsA('Pawn'))
	{
		Spawn(class'DIGHealthSparker',A);

	}

	return A;
}

/*  REFERENCE
function bool CheckReplacement(Actor Other,out byte bSuperRelevant)
{
	local int i;

	if (bUseDIGEffect && Other.IsA('Carcass'))
		return false;
	else if (bUseHitSparks && (Other.IsA('Blood2') || Other.IsA('UT_Blood2'))) {
//		for (i = 0; i < 3; i++)
//			Spawn(class'DIGSpark',,,Other.Location);
		return false;
	}
	else if (bUseHitSparks && Other.IsA('UT_BloodPuff'))
		return false;
	else if (bUseHealthSparks && Other.IsA('Pawn')) {
		Spawn(class'DIGHealthSparker',Other);
		return true;
	}
	else
		return true;
}
*/

defaultproperties
{
}

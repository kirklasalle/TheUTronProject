// ====================================================================
//  Class:  UTron.UTronRecoMasterChunk
//  Parent: Botpack.TBossMasterChunk
//
//  <Enter a description here>
// ====================================================================

class UTronRecoMasterChunk extends UTMasterCreatureChunk;

simulated function ClientExtraChunks()
{
	local carcass carc;
	local UT_bloodburst b;
	local PlayerPawn P;

	If ( Level.NetMode == NM_DedicatedServer )
		return;
	if ( class'GameInfo'.Default.bLowGore )
	{
		Destroy();
		return;
	}

	b = Spawn(class 'UT_BloodBurst');//'DIGIEffect'
	if ( bGreenBlood )
		b.GreenBlood();
	b.RemoteRole = ROLE_None;

	//if ( (CarcassAnim != 'Dead4') && (CarcassAnim != 'Dead5') )
	//{
		carc = Spawn(class'UT_BossHead');
		if ( carc != None )
			carc.Initfor(self);
	//}

	if ( CarcassAnim != 'Dead5' )//none?
	{
		if ( Level.bHighDetailMode && !Level.bDropDetail )
		{
			if ( FRand() < 0.3 )
			{
				carc = Spawn(class 'UTLiver');//1
				if (carc != None)
					carc.Initfor(self);
			}
			else if ( FRand() < 0.5 )
			{
				carc = Spawn(class 'UTStomach');//2
				if (carc != None)
					carc.Initfor(self);
			}
			else
			{
				carc = Spawn(class 'UTHeart');//3
				if (carc != None)
					carc.Initfor(self);
			}
			if ( FRand() < 0.5 )
			{
				carc = Spawn(class 'UT_MaleFoot');//4
				if (carc != None)
					carc.Initfor(self);
			}
		}
		carc = Spawn(class 'UT_MaleTorso');//5
		if (carc != None)
			carc.Initfor(self);
		carc = Spawn(class 'UT_BossArm');//6
		if (carc != None)
			carc.Initfor(self);
	}
	if ( !Level.bDropDetail )
	{
		carc = Spawn(class 'UT_MaleFoot');//7
		if (carc != None)
			carc.Initfor(self);
	}
	carc = Spawn(class 'UT_BossThigh');//8
	if (carc != None)
		carc.Initfor(self);
}

defaultproperties
{
}

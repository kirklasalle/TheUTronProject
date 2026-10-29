class UTronDDAPRI extends UTronPRI;

enum DDARole
{
	DDA_Disc,
	DDA_LightCycle,
	DDA_Tank,
	DDA_JaiLai,
	DDA_Wait,
	DDA_None,
};

var DDARole myDDARole;

replication
{
	reliable if ( Role == ROLE_Authority )
		myDDARole;
}

defaultproperties
{
      myDDARole=DDA_Disc
}

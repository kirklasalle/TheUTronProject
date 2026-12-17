// ====================================================================
//  Class:  UTron.UTronItemMessagePlus
//  Parent: UTron.UTronLocalMessagePlus
//
//  <Enter a description here>
// ====================================================================


class UTronItemMessagePlus extends UTronLocalMessagePlus;
// Switch 0: Expire Message
//	OptionalObject is a Pickup

static function string GetString(
	optional int Switch,
	optional PlayerReplicationInfo RelatedPRI_1, 
	optional PlayerReplicationInfo RelatedPRI_2,
	optional Object OptionalObject
	)
{
	switch (Switch)
	{
		case 0:
			if (OptionalObject != None)
			{
				return Class<Pickup>(OptionalObject).Default.ExpireMessage;
			}
			break;
	}
	return "";
}

defaultproperties
{
      bCenter=True
}

class EMSMutator extends Mutator;

function PreBeginPlay()
{
  log("******************************************************mutator " $self $"attempting to register");
  level.Game.registerdamagemutator(self);
  log("************************************EMSMutator has been added********************************" );
}

function bool CheckReplacement(Actor Other, out byte bSuperRelevant)
{
        if( UT_ShieldBelt(Other) != None )
	{
		ReplaceWith( Other, "UTron.EMS" );
		return false;
	}

	bSuperRelevant = 0;
	return true;
}

function Mutate(string MutateString, PlayerPawn Sender)
{
	local Inventory I;
	local EMS ems;
        log("Entered Mutate!!");

                log( "**************************************************Looking for EMS" );
		ems = EMS(Sender.FindInventoryType( class'EMS' ));
		if ( ems != None && MutateString ~= "toggleEMS")
		{
			ems.bActive = !ems.bActive;
                        log("******************************************bActive has just been toggled to "$ems.bActive );
			if( ems.bActive )
			{
	                        Sender.ClientMessage( "EMS has just been toggled ON!" );
				//there's no real good reason to delete our effect, so we'll just hid it
				if( ems.MyEffect != None ) //unhide MyEffect
				{
					I = Pawn(Owner).FindInventoryType(class'UT_Invisibility');
					if ( I != None )
						ems.MyEffect.bHidden = true;
					else
						ems.MyEffect.bHidden = false;
				}
					
			} else {
				Sender.ClientMessage("EMS has just been toggled OFF!" );
				ems.MyEffect.bHidden = true;
			}
		} else if ( NextMutator != None ) {
			NextMutator.Mutate(MutateString, Sender);
		}
}

defaultproperties
{
}

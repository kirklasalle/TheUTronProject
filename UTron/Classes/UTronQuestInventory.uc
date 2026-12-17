// ====================================================================
//  UTron.UTronQuestInventory
//  Per-player travel-persistent quest tracker for UTron Redigitized (v2.0).
//  Survives seamless level & I/O Port transitions across sectors.
// ====================================================================
class UTronQuestInventory extends Inventory;

var() travel string ActiveQuestID;
var() travel string ActiveQuestTitle;
var() travel string ActiveQuestObjective;
var() travel name ActiveTargetTag;
var() travel int CompletedQuestMask;
var() travel int TotalQuestsCompleted;

replication
{
    reliable if (bNetOwner && Role == ROLE_Authority)
        ActiveQuestID, ActiveQuestTitle, ActiveQuestObjective, TotalQuestsCompleted;
}

function GiveTo(Pawn Other)
{
    Super.GiveTo(Other);
    bHeldItem = True;
}

defaultproperties
{
    bDisplayableInv=False
    bAmbientGlow=False
    RemoteRole=ROLE_SimulatedProxy
}

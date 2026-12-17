// ====================================================================
//  UTron.UTronQuestTrigger
//  Map-placeable & runtime-spawnable objective trigger for UTron Redigitized.
// ====================================================================
class UTronQuestTrigger extends Triggers;

var() name ObjectiveTag;
var() string PromptMessage;

function Touch(Actor Other)
{
    local Pawn P;
    local UTronQuestManager QM;

    P = Pawn(Other);
    if (P == None || !P.bIsPlayer || P.Health <= 0)
        return;

    foreach AllActors(class'UTron.UTronQuestManager', QM)
    {
        if (ObjectiveTag != '')
            QM.NotifyObjectiveReached(P, ObjectiveTag);
        else if (Tag != '')
            QM.NotifyObjectiveReached(P, Tag);
        break;
    }
}

function Trigger(Actor Other, Pawn EventInstigator)
{
    local UTronQuestManager QM;

    if (EventInstigator == None)
        return;

    foreach AllActors(class'UTron.UTronQuestManager', QM)
    {
        if (ObjectiveTag != '')
            QM.NotifyObjectiveReached(EventInstigator, ObjectiveTag);
        else if (Tag != '')
            QM.NotifyObjectiveReached(EventInstigator, Tag);
        break;
    }
}

defaultproperties
{
    CollisionRadius=96.000000
    CollisionHeight=80.000000
    bCollideActors=True
}

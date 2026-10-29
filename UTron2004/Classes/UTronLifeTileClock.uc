//=============================================================================
// UTronLifeTileClock
// Pulse generator and master tick bus for Robin Bussell's Living Grid
// cellular automata in Unreal Tournament 2004.
// Emits periodic trigger pulses every SleepTime interval (default: 400ms).
//=============================================================================
class UTronLifeTileClock extends Actor
    placeable;

var() float SleepTime;
var() name GridTargetEvent;

auto state Active
{
Begin:
    Sleep(SleepTime);
    TriggerEvent(GridTargetEvent, self, None);
    Sleep(0.05); // Phase 2 evaluation pulse
    TriggerEvent(GridTargetEvent, self, None);
    GotoState('Active');
}

defaultproperties
{
    SleepTime=0.450000
    GridTargetEvent="LifeTilePulse"
    bHidden=True
    bNoDelete=True
    bStatic=False
}

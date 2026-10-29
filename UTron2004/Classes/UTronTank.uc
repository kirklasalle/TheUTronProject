//=============================================================================
// UTronTank
// Digitized heavy tank of the MCP Military Garrison.
// Armed with rotating turret and heavy high-yield plasma mortar.
//=============================================================================
class UTronTank extends ONSHoverTank
    config(User);

defaultproperties
{
    VehicleNameString="UTron Digitized Tank"
    VehiclePositionString="in a Digitized Tank"
    VehicleDescription="Heavy combat tank deployed by Commander Sark's garrison. Features impenetrable geometric hull plating and a colossal plasma cannon capable of vaporizing enemy grid runners."
    Health=1200
    HealthMax=1200
    AmbientGlow=255
    bUnlit=True
    bDynamicLight=True
    LightBrightness=255.000000
    LightHue=20
    LightRadius=20.000000
    TPCamDistance=750.000000
    TPCamLookat=(X=0.000000,Y=0.000000,Z=120.000000)
    TPCamWorldOffset=(X=0.000000,Y=0.000000,Z=250.000000)
}

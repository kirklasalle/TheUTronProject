// ====================================================================
//  UTronBrowser.UTronBrowserUpdateServerLink
//  Clean-room MIT offline-safe update link stub (no plaintext HTTP fetch).
// ====================================================================
class UTronBrowserUpdateServerLink extends UTBrowserUpdateServerLink
    config(UTronProject);

function QueryUpdateServer()
{
    // Disabled legacy plaintext HTTP fetch to defunct 2002 domains (SEC-07).
}

defaultproperties
{
    UpdateServerAddress=""
    UpdateServerTimeout=5
}

// ====================================================================
//  UTronBrowser.UTronBrowserMainWindow
//  Clean-room MIT Server Browser window for The UTron Project (v2.0)
//  Queries OldUnreal & 333networks master servers via UBrowser.
// ====================================================================
class UTronBrowserMainWindow extends UBrowserMainWindow;

defaultproperties
{
    WindowTitle="UTron Grid Server Browser"
    ClientClass=Class'UTronBrowser.UTronBrowserMainClientWindow'
}

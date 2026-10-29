class UTronBrowserUpdateServerLink extends UTBrowserUpdateServerLink;

var() config string		UpdateServerAddress;

function SetupURIs()
{

	  MaxURI = 3;
      URIs[3] = "/utron/updateserver/utronMotd.html";
      URIs[2] = "/utron/updateserver/motdfallback.html";
      URIs[1] = "/utron/updateserver/utronmasterserver.txt";
      URIs[0] = "/utron/updateserver/utronircserver.txt";
}

defaultproperties
{
      UpdateServerAddress="www.PlanetUnreal.com"
      UpdateServerTimeout=30
}

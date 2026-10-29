//-----------------------------------------------------------
//
// Copyright (C) 2002  Mr.Mitchell for Esc (esconline.org).
//
// This program is free software; you can redistribute it and/or
// modify it under the terms of the GNU General Public License
// as published by the Free Software Foundation; either version 2
// of the License, or (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program; if not, write to the Free Software
// Foundation, Inc., 59 Temple Place - Suite 330, Boston, MA  02111-1307, USA.
//
//-----------------------------------------------------------
//
//  The serverlink for the UBrowser.
//  This allows us to only get Esc servers, so we won't
//  have to wait until UT gets all servers.
//
//-----------------------------------------------------------

class UTronBrowserGSpyLink extends UBrowserGSpyLink;

var string GameType;

// States
state FoundSecretState
{
Begin:
      Enable('Tick');
      SendBufferedData("\\list\\\\gamename\\"$GameName$"\\gametype\\"$GameType$"\\final\\");
      WaitFor("ip\\", 30, NextIP);
}

defaultproperties
{
      GameType=""
      TimeOutError="No UTron servers are available"
}

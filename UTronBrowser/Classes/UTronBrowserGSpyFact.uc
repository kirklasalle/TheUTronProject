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
//  The listfactory for the UBrowser.
//  This allows us to only get Esc servers, so we won't
//  have to wait until UT gets all servers.
//
//-----------------------------------------------------------

class UTronBrowserGSpyFact extends UBrowserGSpyFact;

var() config string            GameMode;
var() config string            GameType;
var() config float            Ping;
var() config bool            bCompatibleServersOnly;
var() config int            MinPlayers;
var() config int            MaxPing;

function Query(optional bool bBySuperset, optional bool bInitial)
{
      Super(UBrowserServerListFactory).Query(bBySuperset, bInitial);

      Link = GetPlayerOwner().GetEntryLevel().Spawn(class'UTronBrowserGSpyLink');
      UTronBrowserGSpyLink(Link).GameType = GameType;
      Link.MasterServerAddress = MasterServerAddress;
      Link.MasterServerTCPPort = MasterServerTCPPort;
      Link.Region = Region;
      Link.MasterServerTimeout = MasterServerTimeout;
      Link.GameName = GameName;
      Link.OwnerFactory = Self;
      Link.Start();
}

defaultproperties
{
      GameMode=""
      GameType=""
      Ping=0.000000
      bCompatibleServersOnly=False
      MinPlayers=0
      MaxPing=0
}

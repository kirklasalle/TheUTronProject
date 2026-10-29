//---------------------------------------------------------
// class that handles breeding, fitness selection etc of GP
// trees
//-----------------------------------------------------------

class GPMaster extends Info config(Genes);
// todo.. forget about subclass stuff, too complicated... define it all here!

struct fitnessstats    // need to replace this with an object so it can be redifined in subclasses
                       // for different tasks
  {
   var   int gameswonVbots;
   var   int gameslostVbots;
   var   int GameswonVhumans;
   var   int GameslostVhumans;
   var float timespentplaying;
  };


struct gene
  {
    var string code;
    var int PoolIdx;
    var int trials;  // number of times this has been tested in this run
    var float rank; // not sure if I need this yet
    var fitnessstats stats;
  };

var config gene pool[600]; // persistant code and stats database
var class statclass;
var gene newpool;
var int maxdepth,toggler;
var config int totaltrials,PoolPtr,generations;
var() int trials_per_generation;

/*
function postbeginplay()
{
 local gpnode root1, root2;
 local string string1, string2;
 local gene g1,g2,g3,g4;
 local GPInfo GPI;

 /* test routines */
 /*
 // grab a couple of genes from pool
 pullgene(GPI);
 g1.code=gpi.code;
 pullgene(gpi);
 g2.code = gpi.code ;

 log("tree1 string ="@g1.code);
 log("tree2 string ="@g2.code);

 // now try crossover

 crossover(g1,g2,g3,g4);
 log("crossed over tree3 = "$g3.code);
 log("crossed over tree4 = "$g4.code);
  */
 // breednewpool();
}
*/

function float eval( gene g1)
{
// evaluate fitness of gene
// submitted.
// define in subclass

local float result;
local  float playedVhumans, playedVbots;

playedVhumans = g1.stats.GameswonVhumans + g1.stats.GameslostVhumans;
playedvbots = g1.stats.gameswonVbots + g1.stats.gameslostVbots;
if( playedVhumans ==0 ) playedVHumans=1;   // to avoid divide by zeros
if( playedVbots ==0) playedVbots=1;

result = (g1.stats.gameswonVbots / playedvbots) + 2 * (g1.stats.gameswonVhumans / playedVhumans) ;
g1.rank=result;

return(result);
}


function swap( int idx1, int idx2)
{
 // swap over two genes in pool
 // define in subclass
 local gene temp;

 temp=pool[idx1];
 pool[idx1]=pool[idx2];
 pool[idx2]=temp;
 pool[idx1].PoolIdx=idx1;
 pool[idx2].PoolIdx=idx2;
}

function initfitstats( out gene g)
{
 g.stats.gameswonVbots =0;
 g.stats.gameslostVbots=0;
 g.stats.GameswonVhumans=0;
 g.stats.GameslostVhumans=0;
 g.stats.timespentplaying=0;
}

function addfitstats( GPInfo GPI )
{
  // merges fitness stats from gene returning from trial
  // with those in pool
  // define in subclass
  pool[GPI.id].stats.gameswonVbots += GPI.gameswonvbots;
  pool[GPI.id].stats.gameslostVbots += GPI.gameslostVbots;
  pool[GPI.id].stats.GameswonVhumans += GPI.gameswonVhumans;
  pool[GPI.id].stats.GameslostVhumans += GPI.GameslostVhumans;

}


function PullGene(out gpinfo result)
{
// grab a gene from the pool

 local gpnode root1;
 Local int idx;
 //log(" *GPM* pullgene called with gpi = "$result);
 // alternate between next gene from pool and random gene
 if(toggler ==0) idx = rand(600);
 else
   {
     idx = poolptr;
     poolptr ++;
     if (poolptr ==600) poolptr=0;
   }
 toggler = 1-toggler;

 result.initialise();
 if( pool[idx].code == "" )
   {
     // grow random tree to fill empty pool position
     root1=spawn(class'gpnode');
     root1.RandomGrow(0,maxdepth);
     root1.WriteToString(result.code);
     //if(rand(20) < 1) result.code="<K0.975102ALK1.000000"; //fudge in some spirals for now
     //log(" GPM new code generated = "$result.code);
     root1.prune();
     pool[idx].PoolIdx = idx;
     pool[idx].trials=0;
     pool[idx].code=result.code;
     root1.Destroy();
   }


 result.code=pool[idx].code;
 //result.code="<K0.975102ALK1.000000"; // debug only.. delete me!
 result.ID=idx;
 saveconfig();

}

function returngene( GPinfo incoming, string returned_code)
{
 // maybe some sort of hash function for indexing genes later ?
 addfitstats(incoming);
 pool[incoming.id].trials ++;
 pool[incoming.id].rank=eval(pool[incoming.id]);
 pool[incoming.id].code=returned_code; //returned code includes profile data gathered during run
 totaltrials++;
 log(" *GPM* Totaltrials = "$totaltrials$" last rank = "$pool[incoming.id].rank$" ID = "$incoming.ID);
 if(totaltrials % Trials_per_generation==0)
     breednewpool();
 saveconfig();
}


function breednewpool()
{
  local gene breeders[16];
  local int i,j;
  // take the top performers and breed a new generation from them
  // first sort them in order of performance
  sortgenes();
  // keep top fifteen performers
  for(i=0;i<16;i++) breeders[i]=pool[i];

  // breed (crossover) the top sixteen against each other in all perms... twice
  for(i=0;i<16;i++)
    for(j=0;j<16;j+=2)
        crossover(breeders[i],breeders[j],pool[16+j+i*16],pool[j+17+i*16]);
  for(i=0;i<15;i++)
    for(j=0;j<15;j+=2)
        crossover(breeders[i],breeders[j],pool[272+j+i*16],pool[273+j+i*16]);


  // throw in a few mutations  each too
  for(i=1;i<16;i++)
    {
     pool[512+i]=mutate(breeders[i]);
     pool[528+i]=mutate(breeders[i]);
     pool[544+i]=mutate(breeders[i]);
     pool[560+i]=mutate(breeders[i]);
    }
//  that makes 576 by my reckoning... blank the code of the lowest performers so they
// get new random code next time
    for(i=576;i<600;i++)
      {
        pool[i].code="";
        initfitstats(pool[i]);
      }

    generations ++;
    saveconfig();
}

function sortgenes()
{
  // yeah, I know, bubblesorts are just sooooo n000b :-)
  local int i,j;

  for(i=0;i<599;i++)
    for(j=0;j<(599-i);J++)
        if(eval(pool[i+1]) > eval(pool[i])) swap(i,i+1);

}

function crossover( gene g1, gene g2, out gene g3, out gene g4)
{
local int n1,n2,nb1,nb2;
local int nc1,nc2;
local string s1,s2;
local gpnode root1,root2,root3,root4,sub1,sub2, node1, node2;

// build up trees to work with
log(" crossover: building trees ");
root1=spawn(class'gpnode');
root2=spawn(class'gpnode');

log("code string1 ="$g1.code);
log("code string2 ="$g2.code);
root1.ReadFromString(g1.code);
root2.ReadFromString(g2.code);

// count nodes in candidates
root1.CountNodes(nc1);
root2.CountNodes(nc2);

log(" crossover: nodes counted in tree 1 = "$nc1);
log(" crossover: nodes counted in tree 2 = "$nc2);
// select a coupleof nodes at random

n1 = rand(nc1-1)+2;

n2 = rand(nc2-1)+2;

log(" Crossover point 1 = "$n1);
log(" CRossover point 2 = "$n2);

node1 = root1.findnode(n1);
node2 = root2.findnode(n2);

log(" crossover node on tree1 = "$node1);
log(" crossover node on tree2 = "$node2);
//swap over subtrees

node1.parent.children[node1.childnum]=node2;
node2.parent.children[node2.childnum]=node1;

// write out new strings
root1.WriteToString(s1);
root2.WriteToString(s2);

log(" after crossover tree1 ="$s1);
log(" after crossover tree2 ="$s2);

// kill orphans


root1.prune(); root1.destroy();
root2.prune(); root2.Destroy();

// initialise new stats blocks.
initfitstats(g3);
initfitstats(g4);

// assign new code strings

g3.code=s1;
g4.code=s2;
// the end!
}

function gene mutate( gene g1)
{
 // chose a node at random and replace with new random subtree

 local int numnodes, nodenum,i;
 local gpnode root1,target;
 local gene result;
 Local string s1;


 initfitstats(result);

 // grow tree from gene
 root1=spawn(class'gpnode');
 log(" mutate called, original string ="$g1.code);
 root1.ReadFromString(g1.code);

 // find out how many nodes are in the tree we're mutating

 root1.countnodes(numnodes);
 nodenum=rand(numnodes-1)+2;
 //log(" node number ="$nodenum);
 // get reference to target node

 target=root1.findnode(nodenum);

 log("target node ="$target);
 // clear subtree
 target.prune();

 // grow new subtree
 target.RandomGrow(target.depth,maxdepth);

 // write out new tree
root1.WriteToString(result.code);
 log("new code ="$result.code);
// clean up

root1.prune();
root1.Destroy();

return(result);
}

defaultproperties
{
      Pool(0)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(1)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(2)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(3)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(4)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(5)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(6)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(7)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(8)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(9)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(10)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(11)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(12)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(13)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(14)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(15)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(16)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(17)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(18)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(19)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(20)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(21)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(22)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(23)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(24)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(25)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(26)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(27)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(28)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(29)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(30)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(31)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(32)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(33)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(34)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(35)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(36)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(37)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(38)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(39)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(40)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(41)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(42)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(43)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(44)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(45)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(46)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(47)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(48)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(49)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(50)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(51)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(52)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(53)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(54)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(55)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(56)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(57)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(58)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(59)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(60)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(61)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(62)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(63)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(64)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(65)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(66)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(67)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(68)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(69)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(70)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(71)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(72)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(73)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(74)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(75)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(76)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(77)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(78)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(79)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(80)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(81)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(82)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(83)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(84)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(85)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(86)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(87)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(88)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(89)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(90)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(91)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(92)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(93)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(94)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(95)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(96)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(97)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(98)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(99)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(100)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(101)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(102)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(103)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(104)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(105)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(106)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(107)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(108)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(109)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(110)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(111)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(112)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(113)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(114)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(115)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(116)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(117)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(118)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(119)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(120)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(121)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(122)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(123)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(124)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(125)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(126)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(127)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(128)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(129)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(130)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(131)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(132)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(133)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(134)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(135)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(136)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(137)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(138)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(139)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(140)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(141)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(142)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(143)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(144)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(145)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(146)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(147)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(148)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(149)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(150)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(151)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(152)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(153)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(154)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(155)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(156)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(157)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(158)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(159)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(160)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(161)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(162)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(163)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(164)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(165)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(166)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(167)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(168)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(169)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(170)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(171)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(172)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(173)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(174)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(175)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(176)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(177)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(178)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(179)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(180)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(181)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(182)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(183)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(184)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(185)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(186)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(187)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(188)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(189)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(190)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(191)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(192)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(193)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(194)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(195)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(196)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(197)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(198)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(199)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(200)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(201)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(202)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(203)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(204)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(205)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(206)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(207)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(208)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(209)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(210)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(211)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(212)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(213)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(214)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(215)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(216)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(217)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(218)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(219)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(220)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(221)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(222)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(223)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(224)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(225)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(226)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(227)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(228)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(229)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(230)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(231)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(232)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(233)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(234)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(235)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(236)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(237)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(238)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(239)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(240)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(241)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(242)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(243)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(244)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(245)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(246)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(247)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(248)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(249)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(250)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(251)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(252)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(253)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(254)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(255)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(256)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(257)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(258)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(259)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(260)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(261)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(262)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(263)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(264)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(265)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(266)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(267)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(268)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(269)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(270)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(271)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(272)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(273)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(274)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(275)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(276)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(277)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(278)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(279)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(280)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(281)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(282)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(283)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(284)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(285)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(286)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(287)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(288)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(289)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(290)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(291)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(292)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(293)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(294)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(295)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(296)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(297)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(298)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(299)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(300)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(301)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(302)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(303)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(304)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(305)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(306)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(307)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(308)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(309)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(310)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(311)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(312)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(313)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(314)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(315)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(316)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(317)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(318)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(319)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(320)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(321)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(322)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(323)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(324)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(325)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(326)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(327)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(328)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(329)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(330)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(331)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(332)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(333)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(334)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(335)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(336)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(337)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(338)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(339)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(340)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(341)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(342)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(343)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(344)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(345)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(346)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(347)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(348)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(349)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(350)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(351)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(352)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(353)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(354)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(355)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(356)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(357)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(358)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(359)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(360)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(361)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(362)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(363)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(364)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(365)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(366)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(367)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(368)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(369)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(370)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(371)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(372)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(373)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(374)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(375)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(376)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(377)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(378)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(379)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(380)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(381)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(382)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(383)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(384)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(385)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(386)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(387)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(388)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(389)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(390)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(391)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(392)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(393)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(394)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(395)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(396)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(397)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(398)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(399)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(400)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(401)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(402)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(403)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(404)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(405)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(406)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(407)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(408)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(409)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(410)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(411)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(412)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(413)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(414)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(415)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(416)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(417)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(418)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(419)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(420)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(421)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(422)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(423)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(424)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(425)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(426)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(427)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(428)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(429)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(430)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(431)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(432)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(433)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(434)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(435)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(436)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(437)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(438)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(439)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(440)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(441)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(442)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(443)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(444)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(445)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(446)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(447)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(448)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(449)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(450)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(451)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(452)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(453)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(454)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(455)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(456)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(457)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(458)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(459)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(460)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(461)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(462)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(463)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(464)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(465)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(466)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(467)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(468)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(469)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(470)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(471)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(472)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(473)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(474)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(475)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(476)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(477)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(478)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(479)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(480)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(481)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(482)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(483)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(484)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(485)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(486)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(487)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(488)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(489)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(490)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(491)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(492)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(493)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(494)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(495)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(496)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(497)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(498)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(499)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(500)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(501)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(502)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(503)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(504)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(505)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(506)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(507)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(508)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(509)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(510)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(511)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(512)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(513)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(514)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(515)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(516)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(517)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(518)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(519)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(520)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(521)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(522)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(523)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(524)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(525)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(526)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(527)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(528)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(529)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(530)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(531)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(532)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(533)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(534)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(535)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(536)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(537)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(538)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(539)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(540)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(541)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(542)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(543)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(544)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(545)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(546)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(547)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(548)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(549)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(550)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(551)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(552)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(553)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(554)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(555)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(556)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(557)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(558)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(559)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(560)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(561)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(562)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(563)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(564)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(565)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(566)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(567)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(568)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(569)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(570)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(571)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(572)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(573)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(574)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(575)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(576)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(577)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(578)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(579)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(580)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(581)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(582)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(583)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(584)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(585)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(586)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(587)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(588)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(589)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(590)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(591)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(592)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(593)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(594)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(595)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(596)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(597)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(598)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      Pool(599)=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      statclass=None
      newpool=(Code="",PoolIdx=0,trials=0,rank=0.000000,Stats=(gameswonVbots=0,gameslostVbots=0,gameswonVhumans=0,GameslostVhumans=0,timespentplaying=0.000000))
      maxdepth=7
      toggler=0
      totaltrials=0
      PoolPtr=0
      generations=0
      trials_per_generation=2400
}

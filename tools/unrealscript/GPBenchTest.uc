class GPBenchTest extends Mutator;

var int Checks, Failures;

function Check(bool bPassed, string Description)
{
    Checks++;
    if (!bPassed)
    {
        Failures++;
        Log("[GP BENCH] FAIL: " $ Description);
    }
}

function PostBeginPlay()
{
    Super.PostBeginPlay();
    SetTimer(0.5, False);
}

function Timer()
{
    local GPBenchMaster GPM;
    local GPnode Root, Parsed;
    local string Code, Tmp, RoundTrip, CodeA, CodeB, MutCode;
    local string SampleCodes[16];
    local int I, NodeCount;
    local float EvalVal;

    GPM = Spawn(class'UTronRDBench.GPBenchMaster');
    Check(GPM != None, "spawn GPBenchMaster");
    if (GPM == None)
    {
        Log("[GP BENCH] RESULT: FAIL; could not spawn GPBenchMaster");
        return;
    }

    GPM.maxdepth = 4;

    // 1. RandomGrow + WriteToString + ReadFromString round-trip parity (16 genomes)
    for (I = 0; I < 16; I++)
    {
        Root = Spawn(class'UTron.GPnode');
        Check(Root != None, "spawn GPnode root " $ I);
        if (Root != None)
        {
            Root.mypawn = Self;
            Root.RandomGrow(0, 4);
            Code = "";
            Root.WriteToString(Code);
            Root.prune();
            Root.Destroy();

            Parsed = Spawn(class'UTron.GPnode');
            if (Parsed != None)
            {
                Parsed.mypawn = Self;
                Tmp = Code;
                Parsed.ReadFromString(Tmp);
                RoundTrip = "";
                Parsed.WriteToString(RoundTrip);
                Check(Code != "" && RoundTrip == Code, "genome round-trip " $ I);
                SampleCodes[I] = Code;
                Parsed.prune();
                Parsed.Destroy();
            }
        }
    }

    // 2. sortgenes() monotonic fitness ordering across 16 synthetic pool entries
    GPM.SeedSyntheticPool(SampleCodes);
    GPM.sortgenes();
    for (I = 0; I < 15; I++)
    {
        Check(GPM.IsEntryMonotonic(I), "sortgenes monotonic order at " $ I);
    }

    // 3. Crossover and mutation produce valid parseable trees
    for (I = 0; I < 8; I++)
    {
        GPM.CrossoverPair(I, (I + 1) % 16, CodeA, CodeB);
        Parsed = Spawn(class'UTron.GPnode');
        if (Parsed != None)
        {
            Tmp = CodeA;
            Parsed.ReadFromString(Tmp);
            NodeCount = 0;
            Parsed.countnodes(NodeCount);
            Check(CodeA != "" && NodeCount >= 1, "crossover child A valid " $ I);
            Parsed.prune();
            Parsed.Destroy();
        }
        Parsed = Spawn(class'UTron.GPnode');
        if (Parsed != None)
        {
            Tmp = CodeB;
            Parsed.ReadFromString(Tmp);
            NodeCount = 0;
            Parsed.countnodes(NodeCount);
            Check(CodeB != "" && NodeCount >= 1, "crossover child B valid " $ I);
            Parsed.prune();
            Parsed.Destroy();
        }

        MutCode = GPM.MutateEntry(I);
        Parsed = Spawn(class'UTron.GPnode');
        if (Parsed != None)
        {
            Tmp = MutCode;
            Parsed.ReadFromString(Tmp);
            NodeCount = 0;
            Parsed.countnodes(NodeCount);
            Check(MutCode != "" && NodeCount >= 1, "mutated child valid " $ I);
            Parsed.prune();
            Parsed.Destroy();
        }
    }

    // 4. Evaluate tree 10 times with actor sensor context
    Root = Spawn(class'UTron.GPnode');
    if (Root != None)
    {
        Root.mypawn = Self;
        Tmp = SampleCodes[0];
        Root.ReadFromString(Tmp);
        for (I = 0; I < 10; I++)
            EvalVal = Root.evaluate();
        Check(Root.calls == 10, "tree evaluated 10 times");
        Root.prune();
        Root.Destroy();
    }

    GPM.Destroy();

    if (Failures == 0)
        Log("[GP BENCH] RESULT: PASS; checks=" $ Checks $ "; failures=0");
    else
        Log("[GP BENCH] RESULT: FAIL; checks=" $ Checks $ "; failures=" $ Failures);
}

class GPBenchMaster extends GPMaster;

function SeedSyntheticPool(out string SampleCodes[16])
{
    local int I;
    for (I = 0; I < 600; I++)
    {
        pool[I].code = "";
        initfitstats(pool[I]);
        pool[I].rank = 0.0;
        pool[I].PoolIdx = I;
    }
    for (I = 0; I < 16; I++)
    {
        pool[I].code = SampleCodes[I];
        pool[I].stats.gameswonVbots = (I * 7) % 13;
        pool[I].stats.gameslostVbots = 5;
        pool[I].stats.GameswonVhumans = (I * 3) % 5;
        pool[I].stats.GameslostVhumans = 2;
        pool[I].stats.timespentplaying = float(I) * 12.5;
    }
}

function bool IsEntryMonotonic(int I)
{
    return (eval(pool[I]) >= eval(pool[I + 1]));
}

function CrossoverPair(int IdxA, int IdxB, out string CodeA, out string CodeB)
{
    local gene ChildA, ChildB;
    crossover(pool[IdxA], pool[IdxB], ChildA, ChildB);
    CodeA = ChildA.code;
    CodeB = ChildB.code;
}

function string MutateEntry(int Idx)
{
    local gene Mutated;
    Mutated = mutate(pool[Idx]);
    return Mutated.code;
}

namespace Test {
    [Test]
    void Example(Tests::Context@ ctx) {
        ctx.AssertTrue(true);
    }

    [Test]
    void PatchesExist(Tests::Context@ ctx) {
        for (uint i = 0; i < Patches::patches.Length; i++) {
            ctx.AssertNotSame(Patches::patches[i].ptr, 0x0);
        }
    }
}

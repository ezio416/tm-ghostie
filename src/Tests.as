namespace Test {
    [Test]
    void Example(Tests::Context@ ctx) {
        ctx.AssertTrue(true);
    }

    [Test]
    void HooksExist(Tests::Context@ ctx) {
        for (uint i = 0; i < Events::Hooks::hooks.Length; i++) {
            ctx.AssertNotSame(Events::Hooks::hooks[i].ptr, NULL);
        }
    }

    [Test]
    void PatchesExist(Tests::Context@ ctx) {
        for (uint i = 0; i < Patches::patches.Length; i++) {
            ctx.AssertNotSame(Patches::patches[i].ptr, NULL);
        }
    }
}

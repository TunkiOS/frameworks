import Testing
import QuartzCorePrivate

@Test func springsAndStruts() {
    let both = autoresizedAxis(origin: 10.0, extent: 30, oldSize: 100, newSize: 160, mask: 3)
    #expect(both.origin == 50 && both.extent == 50)
    let all = autoresizedAxis(origin: 10.0, extent: 30, oldSize: 100, newSize: 160, mask: 7)
    #expect(all.origin == 30 && all.extent == 50)
    #expect(cornerCurveExpansionFactor("circular") == 1)
    #expect(cornerCurveExpansionFactor("continuous") == 1.528665)
}

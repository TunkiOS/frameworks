import Testing
@testable import VideoToolboxPrivate

@Test func unavailableProcessorsTakeNothing() {
    let limits = FrameProcessorLimits.unavailable
    #expect(!limits.isSupported)
    #expect(limits.revisions.isEmpty && limits.scaleFactors.isEmpty)
    for side in [0, 1, 1280, .max] { #expect(!limits.accepts(.init(width: side, height: side))) }
}

@Test func limitsBoundSizesRevisionsAndScales() {
    let limits = FrameProcessorLimits(
        minimum: .init(width: 96, height: 64), maximum: .init(width: 1280, height: 720), pixelFormats: [0x34323076], scaleFactors: [1, 2]
    )
    #expect(limits.isSupported)
    #expect(limits.accepts(.init(width: 96, height: 64)))
    #expect(limits.accepts(.init(width: 1280, height: 720), scaleFactor: 2))
    #expect(!limits.accepts(.init(width: 95, height: 64)))
    #expect(!limits.accepts(.init(width: 96, height: 63)))
    #expect(!limits.accepts(.init(width: 1281, height: 720)))
    #expect(!limits.accepts(.init(width: 1280, height: 721)))
    #expect(!limits.accepts(.init(width: 640, height: 360), revision: 2))
    #expect(!limits.accepts(.init(width: 640, height: 360), scaleFactor: 3))
}

@Test func aLimitWithoutAMinimumStillNeedsPixels() {
    let limits = FrameProcessorLimits(minimum: .init(width: 0, height: 0), maximum: .init(width: 8192, height: 4320), pixelFormats: [1])
    #expect(!limits.accepts(.init(width: 0, height: 0)))
    #expect(!limits.accepts(.init(width: -1, height: 5)))
    #expect(limits.accepts(.init(width: 1, height: 1)))
}

@Test func sizesScaleToWholePixels() {
    let size = FrameProcessorLimits.Size(width: 641, height: 361)
    #expect(size.scaled(by: 1.5) == .init(width: 961, height: 541))
    #expect(size.scaled(by: 2) == .init(width: 1282, height: 722))
    for factor in [-1, .nan, .infinity, 1e300] { #expect(size.scaled(by: factor) == .init(width: 0, height: 0)) }
}

@Test func eachPhaseHasADestination() {
    #expect(FrameParameterRules.matches(phaseCount: 2, destinationCount: 2))
    #expect(!FrameParameterRules.matches(phaseCount: 2, destinationCount: 1))
    #expect(!FrameParameterRules.matches(phaseCount: 1, destinationCount: 2))
    #expect(!FrameParameterRules.matches(phaseCount: 0, destinationCount: 0))
}

@Test func referencesShareTheSourcesFormat() {
    #expect(FrameParameterRules.sharesFormat(source: 1, references: []))
    #expect(FrameParameterRules.sharesFormat(source: 1, references: [1, nil]))
    #expect(!FrameParameterRules.sharesFormat(source: 1, references: [nil, 2]))
}

@Test func strengthsHaveRanges() {
    #expect([0, 1, 100, 101, -1].map(FrameParameterRules.isBlurStrength) == [false, true, true, false, false])
    #expect([0, 0.5, 1, 1.01, -0.01, .nan].map(FrameParameterRules.isFilterStrength) == [true, true, true, false, false, false])
}

@Test func sessionsNeverStart() {
    let session = FrameProcessorSession()
    #expect(throws: FrameProcessorFailure.initializationFailed) { try session.start() }
    #expect(throws: FrameProcessorFailure.sessionNotStarted) { try session.process() }
    session.end()
    #expect(FrameProcessorFailure.initializationFailed.rawValue == -19736)
    #expect(FrameProcessorFailure.sessionNotStarted.rawValue == -19732)
    #expect(FrameProcessorFailure.assetDownloadFailed.rawValue == -19743)
}

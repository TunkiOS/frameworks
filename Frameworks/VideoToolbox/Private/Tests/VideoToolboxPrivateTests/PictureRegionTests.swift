import Testing
@testable import VideoToolboxPrivate

private func layout(_ mode: ScalingMode, from: (Int, Int) = (128, 64), to: (Int, Int) = (64, 64), format: PictureFormat = .bgra8,
                    _ change: (inout TransferOptions) -> Void = { _ in }) -> TransferLayout {
    var options = TransferOptions()
    options.mode = mode
    change(&options)
    let source = ScratchPicture(width: from.0, height: from.1, format: format, color: PictureColor())
    let destination = ScratchPicture(width: to.0, height: to.1, format: format, color: PictureColor())
    return source.withPicture { source in
        destination.withPicture { TransferLayout(source: source, destination: $0, options: options) }
    }
}

// The expected places were observed with VTPixelTransferSession on macOS 27.0.1.

@Test func normalStretchesAllOfThePicture() {
    let made = layout(.normal) {
        $0.sourceAperture = CleanAperture(width: 64, height: 32)
        $0.destinationAperture = CleanAperture(width: 32, height: 32)
    }
    #expect(made.source == PictureRegion(width: 128, height: 64))
    #expect(made.target == PictureRegion(width: 64, height: 64))
}

@Test func letterboxKeepsProportions() {
    #expect(layout(.letterbox).target == PictureRegion(y: 16, width: 64, height: 32))
    #expect(layout(.letterbox, to: (100, 100)).target == PictureRegion(y: 25, width: 100, height: 50))
    #expect(layout(.letterbox, from: (64, 128)).target == PictureRegion(x: 16, width: 32, height: 64))
    #expect(layout(.letterbox) { $0.destinationAperture = CleanAperture(width: 32, height: 32) }.target
        == PictureRegion(x: 16, y: 24, width: 32, height: 16))
}

@Test func trimFillsTheDestination() {
    #expect(layout(.trim).source == PictureRegion(x: 32, width: 64, height: 64))
    #expect(layout(.trim).target == PictureRegion(width: 64, height: 64))
    #expect(layout(.trim, to: (256, 64)).source == PictureRegion(y: 16, width: 128, height: 32))
    #expect(layout(.trim) { $0.sourceAperture = CleanAperture(width: 64, height: 32) }.source
        == PictureRegion(x: 48, y: 16, width: 32, height: 32))
}

@Test func cropStretchesTheApertureToTheAperture() {
    let made = layout(.crop) {
        $0.sourceAperture = CleanAperture(width: 64, height: 32, horizontalOffset: 8, verticalOffset: 4)
        $0.destinationAperture = CleanAperture(width: 32, height: 32, horizontalOffset: 4, verticalOffset: 2)
    }
    #expect(made.source == PictureRegion(x: 40, y: 20, width: 64, height: 32))
    #expect(made.target == PictureRegion(x: 20, y: 18, width: 32, height: 32))
}

@Test func pixelShapesMatterOnlyWhenTheDestinationHasOne() {
    let wide = PixelAspectRatio(horizontal: 2, vertical: 1), square = PixelAspectRatio(horizontal: 1, vertical: 1)
    #expect(layout(.letterbox) { $0.sourceAspect = wide }.target == PictureRegion(y: 16, width: 64, height: 32))
    #expect(layout(.letterbox) { $0.destinationAspect = wide }.target == PictureRegion(width: 64, height: 64))
    #expect(layout(.trim) { $0.destinationAspect = wide }.source == PictureRegion(width: 128, height: 64))
    #expect(layout(.trim, to: (128, 64)) { $0.sourceAspect = wide; $0.destinationAspect = square }.source
        == PictureRegion(x: 32, width: 64, height: 64))
    #expect(layout(.letterbox, to: (128, 64)) { $0.sourceAspect = wide; $0.destinationAspect = square }.target
        == PictureRegion(y: 16, width: 128, height: 32))
}

@Test func regionsBeginOnChromaSamples() {
    #expect(layout(.letterbox, from: (16, 4), to: (8, 8)).target == PictureRegion(y: 3, width: 8, height: 2))
    #expect(layout(.letterbox, from: (16, 4), to: (8, 8), format: .biplanar420).target == PictureRegion(y: 2, width: 8, height: 2))
}

@Test func aperturesOutsideThePictureAreCutToIt() {
    let made = layout(.crop) { $0.sourceAperture = CleanAperture(width: 400, height: 10, horizontalOffset: 90, verticalOffset: 500) }
    #expect(made.source == PictureRegion(y: 63, width: 128, height: 1))
    #expect(CleanAperture(width: 0, height: 5) == nil)
    #expect(CleanAperture(width: .nan, height: 5) == nil)
    #expect(CleanAperture(width: .infinity, height: 5) == nil)
}

@Test func stretchingChangesThePixelsShape() {
    #expect(PixelAspectRatio(horizontal: 2, vertical: 1)?.stretched(from: (128, 64), to: (64, 64)) == PixelAspectRatio(horizontal: 4, vertical: 1))
    #expect(PixelAspectRatio(horizontal: 4, vertical: 3)?.stretched(from: (128, 64), to: (64, 64)) == PixelAspectRatio(horizontal: 8, vertical: 3))
    #expect(PixelAspectRatio(horizontal: 0, vertical: 3) == nil)
}

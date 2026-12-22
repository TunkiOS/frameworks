import Testing
@testable import VideoToolboxPrivate

@Test func decoderSpecificInfoIsFoundInAnElementaryStreamDescriptor() {
    // ISO/IEC 14496-1: ES_Descriptor, DecoderConfigDescriptor, DecoderSpecificInfo, with a length of one byte and of four.
    let configuration: [UInt8] = [0x04, 20, 0x20, 0x11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x05, 0x80, 0x80, 0x80, 3, 1, 2, 3]
    let plain: [UInt8] = [0, 0, 0, 0, 0x03, 26, 0, 1, 0] + configuration
    #expect(CodedVideoFormat(codec: 0, width: 1, height: 1, atom: "esds", payload: plain).configuration == [1, 2, 3])
    // With a stream it depends on, a URL and a clock's stream.
    let optional: [UInt8] = [0, 0, 0, 0, 0x03, 33, 0, 1, 0xE0, 0, 9, 2, 65, 66, 0, 8] + configuration
    #expect(CodedVideoFormat(codec: 0, width: 1, height: 1, atom: "esds", payload: optional).configuration == [1, 2, 3])
    for length in 0..<plain.count {
        #expect(CodedVideoFormat(codec: 0, width: 1, height: 1, atom: "esds", payload: Array(plain.prefix(length))).configuration.isEmpty)
    }
    #expect(CodedVideoFormat(codec: 0, width: 1, height: 1, atom: "avcC", payload: [1, 2]).configuration == [1, 2])
}

@Test func decodingContinuesWithTheSameCodecAndSize() {
    let format = CodedVideoFormat(codec: 1, width: 64, height: 32, configuration: [1])
    #expect(format.canContinue(with: format))
    #expect(format.canContinue(with: CodedVideoFormat(codec: 1, width: 64, height: 32, configuration: [2])))
    #expect(!format.canContinue(with: CodedVideoFormat(codec: 1, width: 64, height: 32)))
    #expect(!format.canContinue(with: CodedVideoFormat(codec: 2, width: 64, height: 32, configuration: [1])))
    #expect(!format.canContinue(with: CodedVideoFormat(codec: 1, width: 128, height: 32, configuration: [1])))
}

@Test func frameSelectionsTakeTheirPictures() {
    #expect(FrameSelection.all.includes(isSync: false, isDroppable: true))
    #expect(FrameSelection.nonDroppable.includes(isSync: false, isDroppable: false))
    #expect(!FrameSelection.nonDroppable.includes(isSync: false, isDroppable: true))
    #expect(FrameSelection.key.includes(isSync: true, isDroppable: false))
    #expect(!FrameSelection.intra.includes(isSync: false, isDroppable: false))
}

@Test func undescribedVideoHasItsSizesColor() {
    func color(_ width: Int, _ height: Int) -> [UInt8] {
        let color = PictureColor().describingVideo(width: width, height: height)
        return [color.primaries, color.transferFunction, color.matrix]
    }
    #expect(color(64, 32) == [6, 1, 6])
    #expect(color(640, 574) == [6, 1, 6])
    #expect(color(704, 576) == [5, 1, 6])
    #expect(color(706, 480) == [1, 1, 1])
    #expect(color(480, 720) == [1, 1, 1])
    #expect(PictureColor(matrix: 1).describingVideo(width: 64, height: 32).matrix == 6)
    let described = PictureColor(primaries: 9, transferFunction: 16, matrix: 9)
    #expect(described.describingVideo(width: 64, height: 32) == described)
}

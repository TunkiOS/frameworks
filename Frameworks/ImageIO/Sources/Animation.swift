import CoreGraphics
import Foundation
import ImageIOPrivate

/// The numbers of `CGImageAnimationStatus`, and the one for a file that can't be opened.
private enum AnimationStatus { static let parameterError: Int32 = -22140, corruptImage: Int32 = -22141, badFile: Int32 = -50 }

/// Shows the images of a file one after the other, on the main run loop. The timer keeps it until the last.
private final class Animation {
    typealias Block = @convention(block) (Int, CGImage, UnsafeMutablePointer<Bool>) -> Void

    private let source: ImageSource, block: Block, delays: [Double], count: Int
    private var index: Int
    /// How many images are still to be shown; nil when there is no end.
    private var left: Int?

    init(_ source: ImageSource, _ block: @escaping Block, start: Int, loops: Double) {
        (self.source, self.block, index, count) = (source, block, start, source.count)
        delays = (0..<source.count).map { index in
            let groups = source.frame(at: index)?.properties
            return (groups?["{GIF}"] ?? groups?["{PNG}"])?["DelayTime"]?.number ?? 0.1
        }
        // QUIRK: how often the file says it is shown doesn't count, only the option does, and no time at all is once. Observed on macOS 27.0;
        // the public test pins it.
        left = loops.isFinite && loops < 1e9 ? max(1, Int(loops)) * count : nil
    }

    /// Shows an image and waits for the next.
    func show() {
        guard let image = source.image(at: index, ["kCGImageSourceShouldCache": count <= 64]) else { return }
        var stops = false
        block(index, image, &stops)
        left = left.map { $0 - 1 }
        guard !stops, left != 0, count > 1 else { return }
        wait(max(0.01, delays[index]))
        index = (index + 1) % count
    }

    func wait(_ delay: Double) {
        let timer = Timer(timeInterval: delay, repeats: false) { _ in self.show() }
        RunLoop.main.add(timer, forMode: .common)
    }
}

private func animate(_ source: ImageSource, _ options: NSDictionary?, _ block: @escaping Animation.Block) -> Int32 {
    // A file of one image is an animation only when its kind is always one.
    guard let type = source.identifier, type == ImageFormat.gif || (type == ImageFormat.png && source.count > 1), source.count > 0,
          !(0..<source.count).contains(where: { source.frame(at: $0)?.shape == nil }) else { return AnimationStatus.corruptImage }
    let start = options?.number("StartIndex").map { Int(max(-1, min(1e9, $0))) } ?? 0
    guard (0..<source.count).contains(start) else { return AnimationStatus.parameterError }
    let animation = Animation(source, block, start: start, loops: options?.number("LoopCount") ?? .infinity)
    // QUIRK: a single image is shown before the function returns, the first of many after it. Observed on macOS 27.0; the public test pins it.
    if source.count == 1 { animation.show() } else { animation.wait(0) }
    return 0
}

@_cdecl("CGAnimateImageAtURLWithBlock")
public func animateURL(_ url: NSURL, _ options: NSDictionary?, _ block: @escaping @convention(block) (Int, CGImage, UnsafeMutablePointer<Bool>) -> Void) -> Int32 {
    guard let data = try? Data(contentsOf: url as URL) else { return AnimationStatus.badFile }
    return animate(ImageSource(data: data, options: nil), options, block)
}

@_cdecl("CGAnimateImageDataWithBlock")
public func animateData(_ data: NSData, _ options: NSDictionary?, _ block: @escaping @convention(block) (Int, CGImage, UnsafeMutablePointer<Bool>) -> Void) -> Int32 {
    animate(ImageSource(data: data as Data, options: nil), options, block)
}

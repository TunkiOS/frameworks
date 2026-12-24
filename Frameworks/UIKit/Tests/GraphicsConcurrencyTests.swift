import Foundation
import UIKit

// Paths and renderers carry no main-actor isolation: code on any thread may
// make and fill paths and render images, each thread with a current context
// of its own. Observed on Mac Catalyst 27.0 with the system's UIKit, where the
// same code compiles in Swift 6 mode outside the main actor and renders the
// same pixels.

/// What the threads of one round produced, kept under a lock.
private final class Collected<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [Value] = []

    func add(_ value: Value) { lock.withLock { values.append(value) } }
    var all: [Value] { lock.withLock { values } }
}

/// The red component of an image's center pixel, from 0 to 255.
private func centerRed(of image: UIImage) -> Int? {
    guard let cgImage = image.cgImage, let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
    var pixel: UInt32 = 0
    guard let context = CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
    let width = CGFloat(cgImage.width), height = CGFloat(cgImage.height)
    context.draw(cgImage, in: CGRect(x: -(width / 2).rounded(.down), y: -(height / 2).rounded(.down), width: width, height: height))
    return Int(pixel & 0xff)
}

/// Runs an asynchronous body on the shared pool and waits for its result.
private func waited<Value>(_ body: @escaping @Sendable () async -> Value) -> Value {
    let result = Collected<Value>()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        result.add(await body())
        done.signal()
    }
    done.wait()
    return result.all[0]
}

func runGraphicsConcurrencyTests() {
    let screenScale = MainActor.assumeIsolated { UIScreen.main.scale }

    check(UIGraphicsImageRendererFormat().scale == screenScale, "a new format has the screen's scale")
    let (defaultScale, width, drewInCurrent, noneAfter) = waited { await renderAwayFromMainActor() }
    check(defaultScale == screenScale, "a format made away from the main thread has the screen's scale")
    check(width == 4, "an image renders away from the main thread at the format's scale")
    check(drewInCurrent, "the drawing code's context is current on the thread that renders")
    check(noneAfter, "no context is current once the rendering thread's image is made")

    // Each thread has its own current context: one rendering here leaves another thread with none.
    let seen = Collected<Bool>()
    _ = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in
        let other = Thread { seen.add(UIGraphicsGetCurrentContext() == nil) }
        other.start()
        while !other.isFinished { usleep(1000) }
        seen.add(UIGraphicsGetCurrentContext() != nil)
    }
    check(seen.all == [true, true], "a thread sees none of the contexts another thread renders in")

    // Many threads render at once, each with its own color, and each image has its own thread's color.
    for _ in 0..<5 {
        let reds = Collected<(Int, Int?)>()
        DispatchQueue.concurrentPerform(iterations: 64) { index in
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            format.opaque = true
            let level = index % 4
            let image = UIGraphicsImageRenderer(size: CGSize(width: 3, height: 3), format: format).image { _ in
                UIColor(red: CGFloat(level) / 3, green: 0, blue: 0, alpha: 1).setFill()
                UIBezierPath(ovalIn: CGRect(x: 0, y: 0, width: 3, height: 3)).fill()
                UIRectFill(CGRect(x: 1, y: 1, width: 1, height: 1))
            }
            reds.add((level, centerRed(of: image)))
        }
        let expected = [0, 0x55, 0xaa, 0xff]
        check(reds.all.count == 64 && reds.all.allSatisfy { expected[$0.0] == $0.1 },
              "every image rendered at once has its own thread's color")
    }

    // Many threads nest image contexts at once; each ends with none of its own and none of another's.
    let nested = Collected<Bool>()
    DispatchQueue.concurrentPerform(iterations: 32) { index in
        UIGraphicsBeginImageContextWithOptions(CGSize(width: 2, height: 2), false, 1)
        let outer = UIGraphicsGetCurrentContext()
        let inner = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in
            nested.add(UIGraphicsGetCurrentContext() !== outer)
        }
        nested.add(UIGraphicsGetCurrentContext() === outer && inner.size == CGSize(width: 1, height: 1))
        UIGraphicsEndImageContext()
        nested.add(UIGraphicsGetCurrentContext() == nil)
    }
    check(nested.all.count == 96 && nested.all.allSatisfy { $0 }, "each thread's contexts nest on a stack of its own")

    // The older image context functions work away from the main thread; scale 0 is the screen's.
    let (made, scale) = waited { () -> (Bool, CGFloat) in
        UIGraphicsBeginImageContextWithOptions(CGSize(width: 2, height: 2), false, 0)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return (image != nil, image?.scale ?? 0)
    }
    check(made && scale == screenScale, "an image context away from the main thread takes the screen's scale")

    // A PDF renders away from the main thread.
    let pdfSizes = Collected<Int>()
    DispatchQueue.concurrentPerform(iterations: 8) { _ in
        let data = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 100, height: 100)).pdfData { context in
            context.beginPage()
            UIBezierPath(rect: CGRect(x: 1, y: 1, width: 5, height: 5)).fill()
        }
        pdfSizes.add(data.count)
    }
    check(pdfSizes.all.count == 8 && pdfSizes.all.allSatisfy { $0 > 0 }, "PDFs render on many threads at once")

    let (startsEmpty, page, hasPDFFormat, bytes) = waited { await renderPDFAwayFromMainActor() }
    check(startsEmpty, "a PDF format made away from the main thread has no document information")
    check(page == CGSize(width: 40, height: 30), "a PDF page begun away from the main thread has the renderer's bounds")
    check(hasPDFFormat, "a PDF renderer's context has a PDF format away from the main thread")
    check(bytes > 0, "a PDF renders from a nonisolated function")
}

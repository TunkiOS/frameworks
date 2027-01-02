import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

// Where a view's content goes in its bounds, for each `UIViewContentMode`:
// scale to fill 0, aspect fit 1, aspect fill 2, redraw 3, center 4, top 5,
// bottom 6, left 7, right 8, top left 9, top right 10, bottom left 11,
// bottom right 12.

public enum ContentMode {
    /// The rectangle content of a size takes in bounds. Redraw stretches as scale to fill does.
    public static func rect(mode: Int, content: CGSize, in bounds: CGRect) -> CGRect {
        let w = Double(content.width), h = Double(content.height)
        let bw = Double(bounds.width), bh = Double(bounds.height)
        let x0 = Double(bounds.minX), y0 = Double(bounds.minY)
        switch mode {
        case 1, 2:
            guard w > 0, h > 0 else { return bounds }
            let scale = mode == 1 ? min(bw / w, bh / h) : max(bw / w, bh / h)
            let sw = w * scale, sh = h * scale
            return CGRect(x: x0 + (bw - sw) / 2, y: y0 + (bh - sh) / 2, width: sw, height: sh)
        case 4...12:
            let left = x0, centerX = x0 + (bw - w) / 2, right = x0 + bw - w
            let top = y0, centerY = y0 + (bh - h) / 2, bottom = y0 + bh - h
            let place: (Double, Double)
            switch mode {
            case 5: place = (centerX, top)
            case 6: place = (centerX, bottom)
            case 7: place = (left, centerY)
            case 8: place = (right, centerY)
            case 9: place = (left, top)
            case 10: place = (right, top)
            case 11: place = (left, bottom)
            case 12: place = (right, bottom)
            default: place = (centerX, centerY)
            }
            return CGRect(x: place.0, y: place.1, width: w, height: h)
        default:
            return bounds
        }
    }

    /// The layer's contents gravity for a mode, or nil for redraw, which leaves the gravity as it was.
    ///
    /// QUIRK: the vertical half of a gravity is turned over (top left is
    /// `bottomLeft`, bottom is `top`), the layer's y axis running the other
    /// way from the view's. Observed by reading `contentsGravity` after
    /// setting each mode on Mac Catalyst 27.0; pinned by `contentModeGravity`
    /// in UIKitPrivateTests.
    public static func gravity(mode: Int) -> String? {
        switch mode {
        case 0: return "resize"
        case 1: return "resizeAspect"
        case 2: return "resizeAspectFill"
        case 3: return nil
        case 4: return "center"
        case 5: return "bottom"
        case 6: return "top"
        case 7: return "left"
        case 8: return "right"
        case 9: return "bottomLeft"
        case 10: return "bottomRight"
        case 11: return "topLeft"
        case 12: return "topRight"
        default: return "resize"
        }
    }

    /// The mode a view reports: the one it was given, or where its layer has been given another gravity since, the mode
    /// that goes with that.
    public static func mode(given: Int, layerGravity: String) -> Int {
        guard let gravity = gravity(mode: given), gravity != layerGravity else { return given }
        return (0...12).first { self.gravity(mode: $0) == layerGravity } ?? given
    }
}

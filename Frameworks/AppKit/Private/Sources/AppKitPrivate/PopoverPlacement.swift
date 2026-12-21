// Where a popover's window goes for content of a size: against the rectangle
// it points at, on the edge preferred or, where the screen has no room there,
// the one across from it or another; moved along that side to stay on the
// screen; and with the arrow's tip at the rectangle's middle as far as the
// rounded corners allow. Screen coordinates, y upwards.

public enum PopoverPlacement {
    /// The room around the content for the arrow and the shadow.
    public static let margin = 13.0
    /// The corners' radius.
    public static let radius = 10.0
    /// Half the arrow's width where it leaves the side.
    public static let arrowHalfWidth = 13.0

    /// The window's frame, the `NSRectEdge` of the window the arrow is on (min x 0, min y 1, max x 2, max y 3), and
    /// the arrow tip's distance along that side from the window's left or bottom.
    public struct Result: Equatable {
        public var frame: PlacementRect
        public var arrowEdge: Int
        public var tip: Double
    }

    /// Places content of a size against an anchor on the screen. `preferredEdge` is the anchor's edge in its view's
    /// coordinates, which run downwards when the view is flipped.
    public static func place(content: (width: Double, height: Double), anchor: PlacementRect, preferredEdge: Int, flipped: Bool,
                             screen: PlacementRect) -> Result {
        var edge = preferredEdge
        // A flipped view's min y is its top, which is max y on the screen.
        if flipped, edge == 1 || edge == 3 { edge = 4 - edge }
        let width = content.width + 2 * margin, height = content.height + 2 * margin
        func frame(_ edge: Int) -> PlacementRect {
            switch edge {
            case 0: PlacementRect(x: anchor.minX - width, y: anchor.midY - height / 2, width: width, height: height)
            case 2: PlacementRect(x: anchor.maxX, y: anchor.midY - height / 2, width: width, height: height)
            case 3: PlacementRect(x: anchor.midX - width / 2, y: anchor.maxY, width: width, height: height)
            default: PlacementRect(x: anchor.midX - width / 2, y: anchor.minY - height, width: width, height: height)
            }
        }
        /// Along the side it's on, it can move to stay on the screen.
        func fits(_ edge: Int) -> Bool {
            let rect = frame(edge)
            return edge == 0 || edge == 2 ? rect.minX >= screen.minX && rect.maxX <= screen.maxX : rect.minY >= screen.minY && rect.maxY <= screen.maxY
        }
        edge = [edge, (edge + 2) % 4, (edge + 1) % 4, (edge + 3) % 4].first(where: fits) ?? edge
        var place = frame(edge)
        place.x = max(screen.minX - margin, min(place.minX, screen.maxX + margin - place.width))
        place.y = max(screen.minY - margin, min(place.minY, screen.maxY + margin - place.height))
        place.x = place.x.rounded(.down)
        place.y = place.y.rounded(.down)
        let sideways = edge == 0 || edge == 2
        let length = sideways ? place.height : place.width
        let end = margin + radius + arrowHalfWidth
        let tip = sideways ? anchor.midY - place.minY : anchor.midX - place.minX
        return Result(frame: place, arrowEdge: (edge + 2) % 4, tip: max(end, min(tip, length - end)))
    }
}

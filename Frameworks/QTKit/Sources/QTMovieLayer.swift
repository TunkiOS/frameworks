import AppKit
import QTKitPrivate
import QuartzCore

/// A layer whose contents are a movie's picture.
@objc @implementation
extension QTMovieLayer {
    @nonobjc fileprivate final var shown: QTMovie?
    @nonobjc fileprivate final var token: Int?

    public override init() { super.init() }

    /// A copy that Core Animation makes to show a moment of an animation. It knows the movie,
    /// but doesn't follow it.
    public override init(layer: Any) {
        super.init(layer: layer)
        shown = (layer as? QTMovieLayer)?.shown
    }

    public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// A layer that shows a movie, which starts playing.
    @objc(layerWithMovie:)
    class func layer(with movie: QTMovie) -> Any? { self.init(movie: movie) }

    /// Shows a movie, and plays it from its start at its own rate, as documented. One that is
    /// still being read plays once it is there.
    @objc(initWithMovie:)
    convenience init?(movie: QTMovie) {
        self.init()
        setMovie(movie)
        if movie.model.loadState == .loading {
            movie.autoplay()
        } else {
            movie.model.goToStart()
            movie.model.rate = 1
        }
    }

    deinit { if let token { shown?.model.removeObserver(token) } }

    /// Shows another movie, or none. This doesn't start or stop either.
    func setMovie(_ movie: QTMovie?) {
        guard movie !== shown else { return }
        if let token { shown?.model.removeObserver(token) }
        (shown, token) = (movie, nil)
        token = movie?.model.addObserver { [weak self] event in
            guard event == .pictureChanged || event == .loadStateChanged else { return }
            if Thread.isMainThread { self?.showPicture() } else { DispatchQueue.main.async { self?.showPicture() } }
        }
        showPicture()
    }

    /// The movie the layer shows.
    func movie() -> QTMovie? { shown }
}

extension QTMovieLayer {
    /// Makes the movie's picture the contents, at once rather than fading to it.
    @nonobjc fileprivate final func showPicture() {
        let picture = shown.flatMap { $0.model.hasVideo ? try? $0.model.currentPicture() : nil }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        contents = picture?.cgImage
        CATransaction.commit()
    }
}

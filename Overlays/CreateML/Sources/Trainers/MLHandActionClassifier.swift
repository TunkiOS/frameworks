// MLHandActionClassifier: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import TabularData

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandActionClassifier {
    /// A model parameters.
    public struct ModelParameters {
        /// The validation.
        public var validation: MLHandActionClassifier.ModelParameters.ValidationData
        /// The batch size.
        public var batchSize: Int
        /// The maximum iterations.
        public var maximumIterations: Int
        /// The prediction window size.
        public var predictionWindowSize: Int
        /// The augmentation options.
        public var augmentationOptions: MLHandActionClassifier.VideoAugmentationOptions
        /// The algorithm.
        public var algorithm: MLHandActionClassifier.ModelParameters.ModelAlgorithmType
        /// The target frame rate.
        public var targetFrameRate: Double
        /// Creates an instance from the given values.
        public init(validation: MLHandActionClassifier.ModelParameters.ValidationData = .split(strategy: .automatic), batchSize: Int = MLHandActionClassifier.__Defaults.batchSize, maximumIterations: Int = MLHandActionClassifier.__Defaults.maximumIterations, predictionWindowSize: Int = MLHandActionClassifier.__Defaults.predictionWindowSize, augmentationOptions: MLHandActionClassifier.VideoAugmentationOptions = [], algorithm: MLHandActionClassifier.ModelParameters.ModelAlgorithmType = .gcn, targetFrameRate: Double = MLHandActionClassifier.__Defaults.targetFrameRate) {
            self.validation = validation
            self.batchSize = batchSize
            self.maximumIterations = maximumIterations
            self.predictionWindowSize = predictionWindowSize
            self.augmentationOptions = augmentationOptions
            self.algorithm = algorithm
            self.targetFrameRate = targetFrameRate
        }
        /// A model algorithm type enumeration.
        public enum ModelAlgorithmType : Equatable, Sendable {
            /// The gcn case.
            case gcn
        }
        /// A validation data enumeration.
        public enum ValidationData {
            /// The split case.
            case split(strategy: MLSplitStrategy)
            /// The data source case.
            case dataSource(MLHandActionClassifier.DataSource)
            /// The none case.
            case none
        }
    }
}

@available(*, unavailable)
extension MLHandActionClassifier.ModelParameters : Sendable {
}

@available(*, unavailable)
extension MLHandActionClassifier.ModelParameters.ValidationData : Sendable {
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandActionClassifier.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(validation: \(String(describing: validation)), batchSize: \(String(describing: batchSize)), maximumIterations: \(String(describing: maximumIterations)), predictionWindowSize: \(String(describing: predictionWindowSize)), augmentationOptions: \(String(describing: augmentationOptions)), algorithm: \(String(describing: algorithm)), targetFrameRate: \(String(describing: targetFrameRate)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(validation: \(String(describing: validation)), batchSize: \(String(describing: batchSize)), maximumIterations: \(String(describing: maximumIterations)), predictionWindowSize: \(String(describing: predictionWindowSize)), augmentationOptions: \(String(describing: augmentationOptions)), algorithm: \(String(describing: algorithm)), targetFrameRate: \(String(describing: targetFrameRate)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandActionClassifier {
    /// A defaults.
    public struct __Defaults : Sendable {
        /// The batch size.
        public static var batchSize: Int { 32 }
        /// The maximum iterations.
        public static var maximumIterations: Int { 80 }
        /// The prediction window size.
        public static var predictionWindowSize: Int { 60 }
        /// The session id column name.
        public static var sessionIdColumnName: String { "sessionId" }
        /// The feature column name.
        public static var featureColumnName: String { "poses" }
        /// The label column name.
        public static var labelColumnName: String { "label" }
        /// The video column name.
        public static var videoColumnName: String { "video" }
        /// The start time column name.
        public static var startTimeColumnName: String { "startTime" }
        /// The end time column name.
        public static var endTimeColumnName: String { "endTime" }
        /// The target frame rate.
        public static var targetFrameRate: Double { 30 }
    }
}

/// A hand action classifier.
@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
public struct MLHandActionClassifier {
    /// The default session parameters.
    public static var _defaultSessionParameters: MLTrainingSessionParameters { MLTrainingSessionParameters() }
    /// The model.
    public var model: MLModel
    /// The model parameters.
    public let modelParameters: MLHandActionClassifier.ModelParameters
    /// The training metrics.
    public var trainingMetrics: MLClassifierMetrics
    /// The validation metrics.
    public var validationMetrics: MLClassifierMetrics
    /// A prediction.
    public struct Prediction : Sendable {
        /// The frame range.
        public var frameRange: Range<Int>
        /// The results.
        public var results: [(label: String, confidence: Double)]
    }
    /// Creates an instance from the given values.
    public init(trainingData: MLHandActionClassifier.DataSource, parameters: MLHandActionClassifier.ModelParameters = ModelParameters()) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    public static func train(trainingData: MLHandActionClassifier.DataSource, parameters: MLHandActionClassifier.ModelParameters = ModelParameters(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLHandActionClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    public static func makeTrainingSession(trainingData: MLHandActionClassifier.DataSource, parameters: MLHandActionClassifier.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLHandActionClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLHandActionClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    public static func resume(_ session: MLTrainingSession<MLHandActionClassifier>) throws -> MLJob<MLHandActionClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Prediction.
    public func prediction(from video: URL) throws -> [MLHandActionClassifier.Prediction] {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    public func predictions(from videos: [URL]) throws -> [[MLHandActionClassifier.Prediction]] {
        throw unavailable("Running \(Self.self)")
    }
    /// Evaluation.
    public func evaluation(on annotatedVideos: MLHandActionClassifier.DataSource) throws -> MLClassifierMetrics {
        throw unavailable("Running \(Self.self)")
    }
    /// Write.
    public func write(to fileURL: URL, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    public func write(toFile path: String, metadata: MLModelMetadata? = nil) throws {
        throw unavailable("Exporting \(Self.self)")
    }
}

@available(*, unavailable)
extension MLHandActionClassifier : Sendable {
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandActionClassifier : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandActionClassifier {
    /// A video augmentation options.
    public struct VideoAugmentationOptions : OptionSet, Codable, Sendable {
        /// The raw value.
        public let rawValue: Int
        /// The horizontally flip.
        public static var horizontallyFlip: MLHandActionClassifier.VideoAugmentationOptions { MLHandActionClassifier.VideoAugmentationOptions(rawValue: 1 << 0) }
        /// The rotate.
        public static var rotate: MLHandActionClassifier.VideoAugmentationOptions { MLHandActionClassifier.VideoAugmentationOptions(rawValue: 1 << 1) }
        /// The translate.
        public static var translate: MLHandActionClassifier.VideoAugmentationOptions { MLHandActionClassifier.VideoAugmentationOptions(rawValue: 1 << 2) }
        /// The scale.
        public static var scale: MLHandActionClassifier.VideoAugmentationOptions { MLHandActionClassifier.VideoAugmentationOptions(rawValue: 1 << 3) }
        /// The interpolate frames.
        public static var interpolateFrames: MLHandActionClassifier.VideoAugmentationOptions { MLHandActionClassifier.VideoAugmentationOptions(rawValue: 1 << 4) }
        /// The drop frames.
        public static var dropFrames: MLHandActionClassifier.VideoAugmentationOptions { MLHandActionClassifier.VideoAugmentationOptions(rawValue: 1 << 5) }
        /// Creates an instance from the given values.
        public init(rawValue: Int) {
            self.rawValue = rawValue
        }
        /// An alias for the array literal element type.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias ArrayLiteralElement = MLHandActionClassifier.VideoAugmentationOptions
        /// An alias for the element type.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias Element = MLHandActionClassifier.VideoAugmentationOptions
        /// An alias for the raw value type.
        @available(macOS 12.0, iOS 15.0, *)
        @available(tvOS, unavailable)
        public typealias RawValue = Int
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandActionClassifier {
    /// A data source enumeration.
    public enum DataSource {
        /// The directory with videos and annotation, annotation file: url, video column: string case.
        case directoryWithVideosAndAnnotation(at: URL, annotationFile: URL, videoColumn: String, labelColumn: String, startTimeColumn: String? = nil, endTimeColumn: String? = nil)
        /// The labeled directories case.
        case labeledDirectories(at: URL)
        /// The labeled files case.
        case labeledFiles(at: URL)
        /// The labeled keypoints data, session id column: string = __defaults.session id column name, label column: string = __defaults.label column name case.
        @available(macOS, introduced: 12.0, deprecated: 14.0)
        @available(iOS, introduced: 15.0, deprecated: 17.0)
        @available(tvOS, unavailable)
        case labeledKeypointsData(table: MLDataTable, sessionIdColumn: String = __Defaults.sessionIdColumnName, labelColumn: String = __Defaults.labelColumnName, featureColumn: String = __Defaults.featureColumnName)
        /// The labeled video data, video column: string = __defaults.video column name, label column: string = __defaults.label column name case.
        @available(macOS, introduced: 12.0, deprecated: 14.0)
        @available(iOS, introduced: 15.0, deprecated: 17.0)
        @available(tvOS, unavailable)
        case labeledVideoData(table: MLDataTable, videoColumn: String = __Defaults.videoColumnName, labelColumn: String = __Defaults.labelColumnName, startTimeColumn: String? = nil, endTimeColumn: String? = nil)
        /// The labeled keypoints data frame, session id column: string = __defaults.session id column name, label column: string = __defaults.label column name case.
        case labeledKeypointsDataFrame(DataFrame, sessionIdColumn: String = __Defaults.sessionIdColumnName, labelColumn: String = __Defaults.labelColumnName, featureColumn: String = __Defaults.featureColumnName)
        /// The labeled video data frame, video column: string = __defaults.video column name, label column: string = __defaults.label column name case.
        case labeledVideoDataFrame(DataFrame, videoColumn: String = __Defaults.videoColumnName, labelColumn: String = __Defaults.labelColumnName, startTimeColumn: String? = nil, endTimeColumn: String? = nil)
        /// Gather annotated file names.
        @available(macOS 14.0, iOS 17.0, *)
        @available(tvOS, unavailable)
        public func gatherAnnotatedFileNames() throws -> DataFrame? {
            try media.annotatedTable().map(makeDataFrame)
        }
        /// Videos with annotations.
        @available(macOS, introduced: 12.0, deprecated: 14.0, message: "Use gatherAnnotatedFileNames()")
        @available(iOS, introduced: 15.0, deprecated: 17.0, message: "Use gatherAnnotatedFileNames()")
        @available(tvOS, unavailable)
        public func videosWithAnnotations() throws -> MLDataTable {
            guard let table = try media.annotatedTable() else {
                throw MLCreateError.generic(reason: "A data source of keypoints has no videos.")
            }
            return table
        }
        /// Extract keypoints.
        @available(macOS 14.0, iOS 17.0, *)
        @available(tvOS, unavailable)
        public func extractKeypoints(targetFrameRate: Double = MLHandActionClassifier.__Defaults.targetFrameRate) throws -> DataFrame {
            throw Examples.featuresUnavailable("hand pose keypoints from videos")
        }
        /// Keypoints with annotations.
        @available(macOS, introduced: 12.0, deprecated: 14.0, message: "Use extractKeypoints(targetFrameRate:)")
        @available(iOS, introduced: 15.0, deprecated: 17.0, message: "Use extractKeypoints(targetFrameRate:)")
        @available(tvOS, unavailable)
        public func keypointsWithAnnotations(targetFrameRate: Double = MLHandActionClassifier.__Defaults.targetFrameRate) throws -> MLDataTable {
            throw Examples.featuresUnavailable("hand pose keypoints from videos")
        }
        /// Stratified split.
        @available(macOS, introduced: 12.0, deprecated: 14.0, message: "Use DataFrame.stratifiedSplit(on:by:)")
        @available(iOS, introduced: 15.0, deprecated: 17.0, message: "Use DataFrame.stratifiedSplit(on:by:)")
        @available(tvOS, unavailable)
        public func stratifiedSplit(proportions: [Double], seed: Int = timestampSeed(), labelColumn: String) throws -> MLDataTable {
            try media.stratifiedSplit(proportions: proportions, seed: seed, labelColumn: labelColumn)
        }
    }
}

@available(*, unavailable)
extension MLHandActionClassifier.DataSource : Sendable {
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandActionClassifier.DataSource {
    /// Labeled media.
    public func labeledMedia() throws -> [String : [URL]] {
        try media.labeledMedia()
    }
}

@available(macOS 12.0, iOS 15.0, *)
@available(tvOS, unavailable)
extension MLHandActionClassifier.ModelParameters.ModelAlgorithmType : Hashable {}

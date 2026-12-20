// MLActionClassifier: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import TabularData

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActionClassifier {
    /// A video augmentation options.
    public struct VideoAugmentationOptions : OptionSet, Codable, Sendable {
        /// The raw value.
        public let rawValue: Int
        /// The horizontal flip.
        public static var horizontalFlip: MLActionClassifier.VideoAugmentationOptions { MLActionClassifier.VideoAugmentationOptions(rawValue: 1 << 0) }
        /// Creates an instance from the given values.
        public init(rawValue: Int) {
            self.rawValue = rawValue
        }
        /// An alias for the array literal element type.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public typealias ArrayLiteralElement = MLActionClassifier.VideoAugmentationOptions
        /// An alias for the element type.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public typealias Element = MLActionClassifier.VideoAugmentationOptions
        /// An alias for the raw value type.
        @available(macOS 11.0, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public typealias RawValue = Int
    }
}

/// An action classifier.
@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
public struct MLActionClassifier : Sendable {
    /// The default session parameters.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static var _defaultSessionParameters: MLTrainingSessionParameters { MLTrainingSessionParameters() }
    /// The model.
    public var model: MLModel {
        get {
            unreachableTrainer(Self.self)
        }
    }
    nonisolated(unsafe) public let modelParameters: MLActionClassifier.ModelParameters
    /// The training metrics.
    public var trainingMetrics: MLClassifierMetrics {
        get {
            .init(error: trainingUnavailable(Self.self))
        }
    }
    /// The validation metrics.
    public var validationMetrics: MLClassifierMetrics {
        get {
            .init(error: trainingUnavailable(Self.self))
        }
    }
    /// A prediction.
    public struct Prediction : Sendable {
        /// The frame range.
        public var frameRange: Range<Int>
        /// The results.
        public var results: [(label: String, confidence: Double)]
    }
    /// Creates an instance from the given values.
    public init(trainingData: MLActionClassifier.DataSource, parameters: MLActionClassifier.ModelParameters = ModelParameters()) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    public static func train(trainingData: MLActionClassifier.DataSource, parameters: MLActionClassifier.ModelParameters = ModelParameters(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLActionClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    public static func makeTrainingSession(trainingData: MLActionClassifier.DataSource, parameters: MLActionClassifier.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLActionClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLActionClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    public static func resume(_ session: MLTrainingSession<MLActionClassifier>) throws -> MLJob<MLActionClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Prediction.
    public func prediction(from video: URL) throws -> [MLActionClassifier.Prediction] {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    public func predictions(from videos: [URL]) throws -> [[MLActionClassifier.Prediction]] {
        throw unavailable("Running \(Self.self)")
    }
    /// Evaluation.
    public func evaluation(on annotatedVideos: MLActionClassifier.DataSource) throws -> MLClassifierMetrics {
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

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActionClassifier : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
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

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActionClassifier {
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

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActionClassifier {
    /// A model parameters.
    public struct ModelParameters {
        /// The validation.
        public var validation: MLActionClassifier.ModelParameters.ValidationData
        /// The batch size.
        public var batchSize: Int
        /// The maximum iterations.
        public var maximumIterations: Int
        /// The prediction window size.
        public var predictionWindowSize: Int
        /// The augmentation options.
        public var augmentationOptions: MLActionClassifier.VideoAugmentationOptions
        /// The algorithm.
        public var algorithm: MLActionClassifier.ModelParameters.ModelAlgorithmType
        /// The target frame rate.
        public var targetFrameRate: Double
        /// Creates an instance from the given values.
        public init(validation: MLActionClassifier.ModelParameters.ValidationData = .split(strategy: .automatic), batchSize: Int = MLActionClassifier.__Defaults.batchSize, maximumIterations: Int = MLActionClassifier.__Defaults.maximumIterations, predictionWindowSize: Int = MLActionClassifier.__Defaults.predictionWindowSize, augmentationOptions: MLActionClassifier.VideoAugmentationOptions = [.horizontalFlip], algorithm: MLActionClassifier.ModelParameters.ModelAlgorithmType = .stgcn, targetFrameRate: Double = MLActionClassifier.__Defaults.targetFrameRate) {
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
            /// The stgcn case.
            case stgcn
        }
        /// A validation data enumeration.
        public enum ValidationData {
            /// The split case.
            case split(strategy: MLSplitStrategy)
            /// The data source case.
            case dataSource(MLActionClassifier.DataSource)
            /// The none case.
            case none
        }
    }
}

@available(*, unavailable)
extension MLActionClassifier.ModelParameters : Sendable {
}

@available(*, unavailable)
extension MLActionClassifier.ModelParameters.ValidationData : Sendable {
}

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActionClassifier.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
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

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActionClassifier {
    /// A data source enumeration.
    public enum DataSource {
        /// The directory with videos and annotation, annotation file: url, video column: string case.
        case directoryWithVideosAndAnnotation(at: URL, annotationFile: URL, videoColumn: String, labelColumn: String, startTimeColumn: String? = nil, endTimeColumn: String? = nil)
        /// The labeled directories case.
        case labeledDirectories(at: URL)
        /// The labeled files case.
        case labeledFiles(at: URL)
        /// The labeled keypoints data, session id column: string = __defaults.session id column name, label column: string = __defaults.label column name case.
        @available(macOS, introduced: 11.0, deprecated: 14.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case labeledKeypointsData(table: MLDataTable, sessionIdColumn: String = __Defaults.sessionIdColumnName, labelColumn: String = __Defaults.labelColumnName, featureColumn: String = __Defaults.featureColumnName)
        /// The labeled video data, video column: string = __defaults.video column name, label column: string = __defaults.label column name case.
        @available(macOS, introduced: 11.0, deprecated: 14.0)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case labeledVideoData(table: MLDataTable, videoColumn: String = __Defaults.videoColumnName, labelColumn: String = __Defaults.labelColumnName, startTimeColumn: String? = nil, endTimeColumn: String? = nil)
        /// The labeled keypoints data frame, session id column: string = __defaults.session id column name, label column: string = __defaults.label column name case.
        @available(macOS 12, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case labeledKeypointsDataFrame(DataFrame, sessionIdColumn: String = __Defaults.sessionIdColumnName, labelColumn: String = __Defaults.labelColumnName, featureColumn: String = __Defaults.featureColumnName)
        /// The labeled video data frame, video column: string = __defaults.video column name, label column: string = __defaults.label column name case.
        @available(macOS 12, *)
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        case labeledVideoDataFrame(DataFrame, videoColumn: String = __Defaults.videoColumnName, labelColumn: String = __Defaults.labelColumnName, startTimeColumn: String? = nil, endTimeColumn: String? = nil)
        /// Gather annotated file names.
        @available(macOS 14.0, iOS 17.0, *)
        @available(tvOS, unavailable)
        public func gatherAnnotatedFileNames() throws -> DataFrame? {
            try media.annotatedTable().map(makeDataFrame)
        }
        /// Videos with annotations.
        @available(macOS, introduced: 11.0, deprecated: 14.0, message: "Use gatherAnnotatedFileNames()")
        @available(iOS, unavailable)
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
            throw Examples.featuresUnavailable("body pose keypoints from videos")
        }
        /// Keypoints with annotations.
        @available(macOS, introduced: 11.0, deprecated: 14.0, message: "Use extractKeypoints(targetFrameRate:)")
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public func keypointsWithAnnotations(targetFrameRate: Double = MLActionClassifier.__Defaults.targetFrameRate) throws -> MLDataTable {
            throw Examples.featuresUnavailable("body pose keypoints from videos")
        }
        /// Stratified split.
        @available(macOS, introduced: 11.0, deprecated: 14.0, message: "Use DataFrame.stratifiedSplit(on:by:)")
        @available(iOS, unavailable)
        @available(tvOS, unavailable)
        public func stratifiedSplit(proportions: [Double], seed: Int = timestampSeed(), labelColumn: String) throws -> MLDataTable {
            try media.stratifiedSplit(proportions: proportions, seed: seed, labelColumn: labelColumn)
        }
    }
}

@available(*, unavailable)
extension MLActionClassifier.DataSource : Sendable {
}

@available(macOS 11.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActionClassifier.ModelParameters.ModelAlgorithmType : Hashable {}

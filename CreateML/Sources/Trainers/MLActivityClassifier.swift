// MLActivityClassifier: its parameters, data sources and options, which work,
// and its training, prediction and export, which need Apple's private
// engine and throw MLCreateError.generic saying so (see README.md). Its
// instance members are never reached: no instance can be made.

import CoreML
import Foundation
import TabularData

/// An activity classifier.
@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
public struct MLActivityClassifier : Sendable {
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
        set {
            _ = newValue
        }
    }
    nonisolated(unsafe) public let modelParameters: MLActivityClassifier.ModelParameters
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
    /// The label column.
    public var labelColumn: String
    /// The feature columns.
    public var featureColumns: [String]
    /// The recording file column.
    public var recordingFileColumn: String
    /// Creates an instance from the given values.
    public init(trainingData: MLActivityClassifier.DataSource, featureColumns: [String], labelColumn: String? = nil, recordingFileColumn: String? = nil, parameters: MLActivityClassifier.ModelParameters = ModelParameters(validationData: nil)) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS, introduced: 10.15, deprecated: 14.0, message: "Use init(trainingData:parameters:)")
    public init(trainingData: MLDataTable, featureColumns: [String], labelColumn: String, recordingFileColumn: String, parameters: MLActivityClassifier.ModelParameters = ModelParameters(validationData: nil)) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Creates an instance from the given values.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public init(checkpoint: MLCheckpoint) throws {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func train(trainingData: MLActivityClassifier.DataSource, featureColumns: [String], labelColumn: String, recordingFileColumn: String, parameters: MLActivityClassifier.ModelParameters = ModelParameters(validationData: nil), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLActivityClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Train.
    @available(macOS, introduced: 11.0, deprecated: 14.0, message: "Use train(trainingData:parameters:sessionParameters:)")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func train(trainingData: MLDataTable, featureColumns: [String], labelColumn: String, recordingFileColumn: String, parameters: MLActivityClassifier.ModelParameters = ModelParameters(validationData: nil), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLJob<MLActivityClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    @available(macOS 14.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func makeTrainingSession(trainingData: MLActivityClassifier.DataSource, featureColumns: [String], labelColumn: String, recordingFileColumn: String, parameters: MLActivityClassifier.ModelParameters = .init(), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLActivityClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Make training session.
    @available(macOS, introduced: 11.0, deprecated: 14.0, message: "Use makeTrainingSession(trainingData:parameters:sessionParameters:")
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func makeTrainingSession(trainingData: MLDataTable, featureColumns: [String], labelColumn: String, recordingFileColumn: String, parameters: MLActivityClassifier.ModelParameters = ModelParameters(validationData: nil), sessionParameters: MLTrainingSessionParameters = _defaultSessionParameters) throws -> MLTrainingSession<MLActivityClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Restore training session.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func restoreTrainingSession(sessionParameters: MLTrainingSessionParameters) throws -> MLTrainingSession<MLActivityClassifier> {
        throw trainingUnavailable(Self.self)
    }
    /// Resume.
    @available(macOS 11.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public static func resume(_ session: MLTrainingSession<MLActivityClassifier>) throws -> MLJob<MLActivityClassifier> {
        throw trainingUnavailable(Self.self)
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier : CustomStringConvertible {
    /// The description.
    public var description: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier : CustomDebugStringConvertible {
    /// The debug description.
    public var debugDescription: String {
        get {
            "\(Self.self): not trained. \(trainingUnavailable(Self.self).failureReason ?? "")"
        }
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier : CustomPlaygroundDisplayConvertible {
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier {
    /// Predictions.
    @available(macOS 13.0, *)
    @available(iOS, unavailable)
    @available(tvOS, unavailable)
    public func predictions(from data: DataFrame, perWindowPrediction: Bool? = false) throws -> [String] {
        throw unavailable("Running \(Self.self)")
    }
    /// Predictions.
    @available(macOS, introduced: 10.15, deprecated: 14.0)
    public func predictions(from data: MLDataTable, perWindowPrediction: Bool? = false) throws -> [String] {
        throw unavailable("Running \(Self.self)")
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier {
    /// A data source enumeration.
    public enum DataSource {
        /// The labeled directories case.
        case labeledDirectories(at: URL)
        /// The directory with data and annotation, annotation file name: string, time stamp column: string case.
        case directoryWithDataAndAnnotation(at: URL, annotationFileName: String, timeStampColumn: String, labelStartTimeColumn: String, labelEndTimeColumn: String)
        /// The data frame case.
        @available(macOS 14.0, *)
        case dataFrame(DataFrame)
        /// Gather annotated features.
        @available(macOS 14.0, *)
        public func gatherAnnotatedFeatures(featureColumns: [String], labelColumn: String = "label", recordingFileColumn: String? = nil) throws -> DataFrame {
            makeDataFrame(try sensorTable(featureColumns: featureColumns, labelColumn: labelColumn, recordingFileColumn: recordingFileColumn ?? "recording"))
        }
        /// Labeled sensor data.
        @available(macOS, introduced: 10.15, deprecated: 14.0, message: "Use gatherAnnotatedFeatures(featureColumns:labelColumn:recordingFileColumn:)")
        public func labeledSensorData(featureColumns: [String], labelColumn: String? = nil, recordingFileColumn: String? = nil) throws -> MLDataTable {
            try sensorTable(featureColumns: featureColumns, labelColumn: labelColumn ?? "label", recordingFileColumn: recordingFileColumn ?? "recording")
        }
        /// Stratified split.
        @available(macOS, introduced: 10.15, deprecated: 14.0, message: "Use DataFrame.stratifiedSplit(on:by:).")
        public func stratifiedSplit(proportions: [Double], seed: Int = timestampSeed(), featureColumns: [String], labelColumn: String, recordingFileColumn: String) throws -> MLDataTable {
            let table = try sensorTable(featureColumns: featureColumns, labelColumn: labelColumn, recordingFileColumn: recordingFileColumn)
            return try table.stratifiedSplitBySequence(proportions: proportions, by: recordingFileColumn, on: labelColumn, seed: seed)
        }
    }
}

@available(*, unavailable)
extension MLActivityClassifier.DataSource : Sendable {
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier {
    /// A model parameters.
    public struct ModelParameters {
        /// The validation data.
        @available(macOS, introduced: 10.15, deprecated: 14.0, message: "Use validationDataSource")
        public var validationData: MLDataTable?
        /// The validation.
        @available(macOS 14.0, *)
        public var validation: MLActivityClassifier.ModelParameters.Validation {
            get {
                _validation
            }
            set {
                _validation = newValue
            }
        }
        /// The maximum iterations.
        public var maximumIterations: Int?
        /// The batch size.
        public var batchSize: Int?
        /// The prediction window size.
        public var predictionWindowSize: Int?
        /// Creates an instance from the given values.
        @available(macOS 14.0, *)
        public init(validation: MLActivityClassifier.ModelParameters.Validation = .split(strategy: .automatic), batchSize: Int? = 32, maximumIterations: Int? = 10, predictionWindowSize: Int? = 100) {
            self.batchSize = batchSize
            self.maximumIterations = maximumIterations
            self.predictionWindowSize = predictionWindowSize
            self.validation = validation
        }
        /// Creates an instance from the given values.
        public init(validationData: MLActivityClassifier.DataSource, batchSize: Int? = 32, maximumIterations: Int? = 10, predictionWindowSize: Int? = 100) {
            self.validationData = nil
            self.batchSize = batchSize
            self.maximumIterations = maximumIterations
            self.predictionWindowSize = predictionWindowSize
            self.validation = .dataSource(validationData)
        }
        /// Creates an instance from the given values.
        @available(macOS, introduced: 10.15, deprecated: 14.0)
        public init(validationData: MLDataTable?, batchSize: Int? = 32, maximumIterations: Int? = 10, predictionWindowSize: Int? = 100) {
            self.validationData = validationData
            self.batchSize = batchSize
            self.maximumIterations = maximumIterations
            self.predictionWindowSize = predictionWindowSize
        }
        var _validation: MLActivityClassifier.ModelParameters.Validation = .split(strategy: .automatic)
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier.ModelParameters : CustomStringConvertible, CustomDebugStringConvertible, CustomPlaygroundDisplayConvertible {
    /// The description.
    public var description: String {
        get {
            "ModelParameters(validationData: \(String(describing: validationData)), maximumIterations: \(String(describing: maximumIterations)), batchSize: \(String(describing: batchSize)), predictionWindowSize: \(String(describing: predictionWindowSize)), validation: \(String(describing: validation)))"
        }
    }
    /// The debug description.
    public var debugDescription: String {
        get {
            "ModelParameters(validationData: \(String(describing: validationData)), maximumIterations: \(String(describing: maximumIterations)), batchSize: \(String(describing: batchSize)), predictionWindowSize: \(String(describing: predictionWindowSize)), validation: \(String(describing: validation)))"
        }
    }
    /// The playground description.
    public var playgroundDescription: Any {
        get {
            description
        }
    }
}

@available(*, unavailable)
extension MLActivityClassifier.ModelParameters : Sendable {
}

@available(macOS 14.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier.ModelParameters {
    /// A validation enumeration.
    public enum Validation {
        /// The split case.
        case split(strategy: MLSplitStrategy)
        /// The data source case.
        case dataSource(MLActivityClassifier.DataSource)
        /// The none case.
        case none
    }
}

@available(*, unavailable)
extension MLActivityClassifier.ModelParameters.Validation : Sendable {
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier {
    /// Evaluation.
    @available(macOS, introduced: 10.15, deprecated: 14.0)
    public func evaluation(on testingData: MLDataTable, featureColumns: [String], labelColumn: String, recordingFileColumn: String) -> MLClassifierMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
    /// Evaluation.
    public func evaluation(on testingData: MLActivityClassifier.DataSource, featureColumns: [String], labelColumn: String? = nil, recordingFileColumn: String? = nil) -> MLClassifierMetrics {
        .init(error: unavailable("Evaluating \(Self.self)"))
    }
}

@available(macOS 10.15, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
extension MLActivityClassifier {
    /// Write.
    public func write(to fileURL: URL, metadata: MLModelMetadata? = MLModelMetadata()) throws {
        throw unavailable("Exporting \(Self.self)")
    }
    /// Write.
    public func write(toFile path: String, metadata: MLModelMetadata? = MLModelMetadata()) throws {
        throw unavailable("Exporting \(Self.self)")
    }
}

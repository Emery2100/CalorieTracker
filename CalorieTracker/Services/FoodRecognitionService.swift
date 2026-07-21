//
//  FoodRecognitionService.swift
//  CalorieTracker
//
//  Created by David Emery on 7/21/26.
//

import Foundation
import UIKit
import Vision
import CoreImage

final class FoodRecognitionService {

    enum RecognitionError: LocalizedError {
        case invalidImage
        case noResults
        case analysisFailed

        var errorDescription: String? {
            switch self {
            case .invalidImage:
                return "The selected image could not be analyzed."

            case .noResults:
                return "No food could be recognized."

            case .analysisFailed:
                return "The food photo could not be analyzed."
            }
        }
    }

    func recognizeFood(
        in image: UIImage
    ) async throws -> [FoodRecognitionResult] {
        guard let cgImage = createCGImage(from: image) else {
            throw RecognitionError.invalidImage
        }

        return try await withCheckedThrowingContinuation {
            continuation in

            let request = VNClassifyImageRequest {
                request,
                error in

                if error != nil {
                    continuation.resume(
                        throwing: RecognitionError.analysisFailed
                    )
                    return
                }

                guard let observations =
                        request.results as? [VNClassificationObservation],
                      !observations.isEmpty else {
                    continuation.resume(
                        throwing: RecognitionError.noResults
                    )
                    return
                }

                let results = observations
                    .filter { $0.confidence >= 0.05 }
                    .prefix(5)
                    .map { observation in
                        FoodRecognitionResult(
                            name: self.cleanLabel(
                                observation.identifier
                            ),
                            confidence: observation.confidence
                        )
                    }

                guard !results.isEmpty else {
                    continuation.resume(
                        throwing: RecognitionError.noResults
                    )
                    return
                }

                continuation.resume(
                    returning: Array(results)
                )
            }

            let handler = VNImageRequestHandler(
                cgImage: cgImage,
                orientation: image.cgImageOrientation,
                options: [:]
            )

            do {
                try handler.perform([request])
            } catch {
                continuation.resume(
                    throwing: RecognitionError.analysisFailed
                )
            }
        }
    }

    private func createCGImage(
        from image: UIImage
    ) -> CGImage? {
        if let cgImage = image.cgImage {
            return cgImage
        }

        guard let ciImage = image.ciImage else {
            return nil
        }

        return CIContext().createCGImage(
            ciImage,
            from: ciImage.extent
        )
    }

    private func cleanLabel(
        _ label: String
    ) -> String {
        let firstLabel = label
            .components(separatedBy: ",")
            .first ?? label

        return firstLabel
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }
}

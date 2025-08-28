//
//  ReplicateVideoGenerator.swift
//  StoryTV
//
//  Swift implementation for Replicate Seedance-1-Pro API
//  Model: bytedance/seedance-1-pro
//  Documentation: https://replicate.com/bytedance/seedance-1-pro/api
//

import Foundation
import UIKit

// MARK: - Data Models

struct ReplicatePrediction: Codable {
    let id: String
    let version: String
    let status: PredictionStatus
    let input: PredictionInput?
    let output: String?
    let error: String?
    let logs: String?
    let metrics: PredictionMetrics?
    let createdAt: String?
    let startedAt: String?
    let completedAt: String?
    let urls: PredictionURLs?
    
    enum CodingKeys: String, CodingKey {
        case id, version, status, input, output, error, logs, metrics
        case createdAt = "created_at"
        case startedAt = "started_at"
        case completedAt = "completed_at"
        case urls
    }
}

enum PredictionStatus: String, Codable {
    case starting
    case processing
    case succeeded
    case failed
    case canceled
}

struct PredictionInput: Codable {
    let prompt: String
    let seed: Int?
    let duration: Double?
    let numInferenceSteps: Int?
    let guidanceScale: Double?
    
    enum CodingKeys: String, CodingKey {
        case prompt, seed, duration
        case numInferenceSteps = "num_inference_steps"
        case guidanceScale = "guidance_scale"
    }
}

struct PredictionMetrics: Codable {
    let predictTime: Double?
    
    enum CodingKeys: String, CodingKey {
        case predictTime = "predict_time"
    }
}

struct PredictionURLs: Codable {
    let get: String
    let cancel: String
}

struct CreatePredictionRequest: Codable {
    let version: String
    let input: CreatePredictionInput
    let webhook: String?
    let webhookEventsFilter: [String]?
    
    enum CodingKeys: String, CodingKey {
        case version, input, webhook
        case webhookEventsFilter = "webhook_events_filter"
    }
}

struct CreatePredictionInput: Codable {
    let prompt: String
    let seed: Int?
    let duration: Double?
    let numInferenceSteps: Int?
    let guidanceScale: Double?
    
    enum CodingKeys: String, CodingKey {
        case prompt
        case seed
        case duration
        case numInferenceSteps = "num_inference_steps"
        case guidanceScale = "guidance_scale"
    }
    
    init(prompt: String, 
         seed: Int? = nil,
         duration: Double? = 5.0,
         numInferenceSteps: Int? = 30,
         guidanceScale: Double? = 5.0) {
        self.prompt = prompt
        self.seed = seed ?? Int.random(in: 0...1000000)
        self.duration = duration
        self.numInferenceSteps = numInferenceSteps
        self.guidanceScale = guidanceScale
    }
}

// MARK: - Video Generator Class

class ReplicateVideoGenerator {
    
    // MARK: - Properties
    
    private let apiURL = "https://api.replicate.com/v1"
    // Latest Seedance-1-Pro model version as of Aug 2025
    private let modelVersion = "a3e7aeb2a93dab967879c7f6f0045ab088c1bc88f4bf1a47e858c592ec56f8ce"
    private let modelIdentifier = "bytedance/seedance-1-pro"
    private var apiToken: String
    
    private let session: URLSession
    private let decoder = JSONDecoder()
    private let encoder = JSONEncoder()
    
    // Polling configuration
    private let pollingInterval: TimeInterval = 3.0
    private let maxPollingAttempts = 100 // ~5 minutes
    
    // MARK: - Initialization
    
    init(apiToken: String) {
        self.apiToken = apiToken
        
        // Configure URLSession
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 300 // 5 minutes
        self.session = URLSession(configuration: config)
    }
    
    // MARK: - Public Methods
    
    /// Generate a video from a text prompt
    func generateVideo(
        prompt: String,
        duration: Double = 5.0,
        completion: @escaping (Result<String, VideoGenerationError>) -> Void
    ) {
        // Enhance prompt for better results
        let enhancedPrompt = enhancePrompt(prompt)
        
        // Create prediction input
        let input = CreatePredictionInput(
            prompt: enhancedPrompt,
            duration: duration,
            numInferenceSteps: 30,
            guidanceScale: 5.0
        )
        
        // Start prediction
        createPrediction(input: input) { [weak self] result in
            switch result {
            case .success(let prediction):
                print("✅ Prediction created: \(prediction.id)")
                // Start polling for completion
                self?.pollPrediction(id: prediction.id, attempts: 0, completion: completion)
                
            case .failure(let error):
                print("❌ Failed to create prediction: \(error)")
                completion(.failure(error))
            }
        }
    }
    
    /// Cancel a running prediction
    func cancelPrediction(id: String, completion: @escaping (Result<Void, VideoGenerationError>) -> Void) {
        let url = URL(string: "\(apiURL)/predictions/\(id)/cancel")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiToken)", forHTTPHeaderField: "Authorization")
        
        session.dataTask(with: request) { _, response, error in
            if let error = error {
                completion(.failure(.networkError(error)))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(.invalidResponse))
                return
            }
            
            if httpResponse.statusCode == 200 {
                completion(.success(()))
            } else {
                completion(.failure(.apiError("Failed to cancel: HTTP \(httpResponse.statusCode)")))
            }
        }.resume()
    }
    
    // MARK: - Private Methods
    
    private func createPrediction(
        input: CreatePredictionInput,
        completion: @escaping (Result<ReplicatePrediction, VideoGenerationError>) -> Void
    ) {
        let url = URL(string: "\(apiURL)/predictions")!
        
        let requestBody = CreatePredictionRequest(
            version: modelVersion,
            input: input,
            webhook: nil,
            webhookEventsFilter: nil
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try encoder.encode(requestBody)
        } catch {
            completion(.failure(.encodingError(error)))
            return
        }
        
        // Log request details
        print("📡 Creating prediction with Seedance-1-Pro")
        print("   Prompt: \(input.prompt)")
        print("   Duration: \(input.duration ?? 5.0) seconds")
        
        session.dataTask(with: request) { [weak self] data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(.networkError(error)))
                }
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    completion(.failure(.invalidResponse))
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }
            
            // Log response
            print("📡 API Response: \(httpResponse.statusCode)")
            
            if httpResponse.statusCode == 201 || httpResponse.statusCode == 200 {
                do {
                    let prediction = try self?.decoder.decode(ReplicatePrediction.self, from: data)
                    DispatchQueue.main.async {
                        completion(.success(prediction!))
                    }
                } catch {
                    print("❌ Decoding error: \(error)")
                    if let jsonString = String(data: data, encoding: .utf8) {
                        print("Raw response: \(jsonString)")
                    }
                    DispatchQueue.main.async {
                        completion(.failure(.decodingError(error)))
                    }
                }
            } else {
                // Handle API errors
                if let errorData = try? self?.decoder.decode([String: String].self, from: data),
                   let detail = errorData["detail"] {
                    DispatchQueue.main.async {
                        completion(.failure(.apiError(detail)))
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(.apiError("HTTP \(httpResponse.statusCode)")))
                    }
                }
            }
        }.resume()
    }
    
    private func pollPrediction(
        id: String,
        attempts: Int,
        completion: @escaping (Result<String, VideoGenerationError>) -> Void
    ) {
        // Check max attempts
        if attempts >= maxPollingAttempts {
            completion(.failure(.timeout))
            return
        }
        
        let url = URL(string: "\(apiURL)/predictions/\(id)")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(apiToken)", forHTTPHeaderField: "Authorization")
        
        session.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(.networkError(error)))
                }
                return
            }
            
            guard let data = data,
                  let prediction = try? self.decoder.decode(ReplicatePrediction.self, from: data) else {
                DispatchQueue.main.async {
                    completion(.failure(.invalidResponse))
                }
                return
            }
            
            // Log status
            let progress = min(90, 10 + (attempts * 2))
            print("🔄 Status: \(prediction.status.rawValue) - Progress: \(progress)%")
            
            switch prediction.status {
            case .succeeded:
                if let output = prediction.output {
                    print("✅ Video ready: \(output)")
                    DispatchQueue.main.async {
                        completion(.success(output))
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(.noOutput))
                    }
                }
                
            case .failed:
                let error = prediction.error ?? "Unknown error"
                print("❌ Generation failed: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(.generationFailed(error)))
                }
                
            case .canceled:
                DispatchQueue.main.async {
                    completion(.failure(.canceled))
                }
                
            case .starting, .processing:
                // Continue polling after delay
                DispatchQueue.global().asyncAfter(deadline: .now() + self.pollingInterval) {
                    self.pollPrediction(id: id, attempts: attempts + 1, completion: completion)
                }
            }
        }.resume()
    }
    
    private func enhancePrompt(_ prompt: String) -> String {
        // Add style and quality enhancements for Seedance-1-Pro
        let enhancements = [
            "high quality",
            "smooth motion",
            "professional animation",
            "4K resolution",
            "cinematic"
        ]
        
        // Add random enhancement for variety
        let randomEnhancement = enhancements.randomElement() ?? ""
        
        // Construct enhanced prompt
        return "\(prompt), \(randomEnhancement)"
    }
}

// MARK: - Error Types

enum VideoGenerationError: LocalizedError {
    case networkError(Error)
    case apiError(String)
    case invalidResponse
    case noData
    case encodingError(Error)
    case decodingError(Error)
    case timeout
    case canceled
    case generationFailed(String)
    case noOutput
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .apiError(let message):
            return "API error: \(message)"
        case .invalidResponse:
            return "Invalid response from server"
        case .noData:
            return "No data received"
        case .encodingError(let error):
            return "Encoding error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .timeout:
            return "Video generation timed out"
        case .canceled:
            return "Video generation was canceled"
        case .generationFailed(let reason):
            return "Generation failed: \(reason)"
        case .noOutput:
            return "No video output received"
        }
    }
}

// MARK: - Usage Example

/*
// Initialize the generator with your API key
let generator = ReplicateVideoGenerator(apiToken: "YOUR_REPLICATE_API_KEY")

// Generate a video
generator.generateVideo(
    prompt: "A magical cartoon character dancing in a fantasy forest",
    duration: 5.0
) { result in
    switch result {
    case .success(let videoURL):
        print("Video generated successfully: \(videoURL)")
        // Download or display the video
        
    case .failure(let error):
        print("Failed to generate video: \(error.localizedDescription)")
        // Handle error
    }
}
*/
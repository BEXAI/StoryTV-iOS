//
//  APIConfiguration.swift
//  StoryTV
//
//  Secure API configuration for Replicate Seedance-1-Pro
//

import Foundation

// MARK: - API Configuration

struct APIConfiguration {
    
    // MARK: - Singleton
    static let shared = APIConfiguration()
    
    // MARK: - API Credentials
    // NOTE: For production, store in Keychain or environment configuration
    // This is for development/testing only
    private let replicateAPIKey: String = {
        // Check for environment variable first
        if let envKey = ProcessInfo.processInfo.environment["REPLICATE_API_KEY"] {
            return envKey
        }
        
        // Fallback to hardcoded key (for development only)
        // TODO: Replace with Keychain storage for production
        return "YOUR_REPLICATE_API_KEY_HERE"
    }()
    
    // MARK: - API Endpoints
    let replicateBaseURL = "https://api.replicate.com/v1"
    
    // MARK: - Model Configuration
    let seedanceModelOwner = "bytedance"
    let seedanceModelName = "seedance-1-pro"
    let seedanceModelVersion = "a3e7aeb2a93dab967879c7f6f0045ab088c1bc88f4bf1a47e858c592ec56f8ce"
    
    // MARK: - Generation Defaults
    struct GenerationDefaults {
        static let duration: Double = 5.0
        static let numInferenceSteps: Int = 30
        static let guidanceScale: Double = 5.0
        static let maxPollingAttempts: Int = 60
        static let pollingInterval: TimeInterval = 5.0
    }
    
    // MARK: - Private Initialization
    private init() {}
    
    // MARK: - Public Methods
    
    /// Get the API key (validates it exists)
    func getAPIKey() throws -> String {
        guard !replicateAPIKey.isEmpty && 
              replicateAPIKey != "YOUR_REPLICATE_API_KEY_HERE" else {
            throw APIError.missingAPIKey
        }
        return replicateAPIKey
    }
    
    /// Get authorization header value
    func getAuthorizationHeader() throws -> String {
        let apiKey = try getAPIKey()
        return "Bearer \(apiKey)"
    }
    
    /// Get the full model identifier
    var modelIdentifier: String {
        return "\(seedanceModelOwner)/\(seedanceModelName)"
    }
    
    /// Get the predictions endpoint
    var predictionsEndpoint: String {
        return "\(replicateBaseURL)/predictions"
    }
    
    /// Get model-specific predictions endpoint
    var modelPredictionsEndpoint: String {
        return "\(replicateBaseURL)/models/\(modelIdentifier)/predictions"
    }
}

// MARK: - API Errors

enum APIError: LocalizedError {
    case missingAPIKey
    case invalidAPIKey
    case networkError(Error)
    case invalidResponse
    case rateLimitExceeded
    case quotaExceeded
    case serverError(String)
    
    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Replicate API key not configured. Please set REPLICATE_API_KEY environment variable."
        case .invalidAPIKey:
            return "Invalid Replicate API key. Please check your configuration."
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from Replicate API"
        case .rateLimitExceeded:
            return "API rate limit exceeded. Please try again later."
        case .quotaExceeded:
            return "API quota exceeded. Please check your Replicate account."
        case .serverError(let message):
            return "Server error: \(message)"
        }
    }
}

// MARK: - Keychain Helper (for production)

class KeychainHelper {
    
    static let shared = KeychainHelper()
    private init() {}
    
    private let serviceName = "com.storytv.api"
    private let accountName = "replicate_api_key"
    
    /// Save API key to Keychain
    func saveAPIKey(_ apiKey: String) -> Bool {
        guard let data = apiKey.data(using: .utf8) else { return false }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountName,
            kSecValueData as String: data
        ]
        
        // Delete any existing item
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    /// Retrieve API key from Keychain
    func getAPIKey() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountName,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let apiKey = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return apiKey
    }
    
    /// Delete API key from Keychain
    func deleteAPIKey() -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: accountName
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}

// MARK: - Usage Example

/*
// Initialize video generator with configuration
do {
    let apiKey = try APIConfiguration.shared.getAPIKey()
    let generator = ReplicateVideoGenerator(apiToken: apiKey)
    
    // Generate video
    generator.generateVideo(
        prompt: "A magical cartoon character in a fantasy world",
        duration: 5.0
    ) { result in
        switch result {
        case .success(let videoURL):
            print("Video generated: \(videoURL)")
        case .failure(let error):
            print("Error: \(error)")
        }
    }
} catch {
    print("Configuration error: \(error)")
}

// For production: Store API key securely in Keychain
let keychain = KeychainHelper.shared
keychain.saveAPIKey("your_api_key_here")

// Retrieve from Keychain
if let apiKey = keychain.getAPIKey() {
    print("API key retrieved from Keychain")
}
*/
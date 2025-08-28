//
//  VideoGeneratorTest.swift
//  StoryTV
//
//  Test implementation for Seedance-1-Pro video generation
//

import UIKit

class VideoGeneratorTest {
    
    private let generator: ReplicateVideoGenerator
    
    init() {
        // Initialize with your API key
        // IMPORTANT: Replace with your actual API key or use environment variable
        let apiKey = ProcessInfo.processInfo.environment["REPLICATE_API_KEY"] ?? "YOUR_API_KEY_HERE"
        self.generator = ReplicateVideoGenerator(apiToken: apiKey)
    }
    
    /// Test basic video generation
    func testBasicGeneration() {
        print("🧪 Testing basic video generation...")
        
        let prompts = [
            "A cheerful cartoon rabbit hopping through a meadow filled with colorful flowers",
            "An animated superhero flying through a futuristic city at sunset",
            "A magical fairy dancing in an enchanted forest with glowing particles",
            "A cute robot exploring an alien planet with purple skies",
            "A brave knight riding a dragon over medieval castles"
        ]
        
        let randomPrompt = prompts.randomElement() ?? prompts[0]
        print("📝 Using prompt: \(randomPrompt)")
        
        generator.generateVideo(
            prompt: randomPrompt,
            duration: 5.0
        ) { result in
            switch result {
            case .success(let videoURL):
                print("✅ Video generated successfully!")
                print("🎥 Video URL: \(videoURL)")
                print("📱 You can now display this video in your app")
                
                // Display the video in the app
                self.displayVideo(url: videoURL)
                
            case .failure(let error):
                print("❌ Video generation failed")
                print("Error: \(error.localizedDescription)")
                
                // Handle specific errors
                self.handleError(error)
            }
        }
    }
    
    /// Test with cinematic prompts
    func testCinematicGeneration() {
        print("🎬 Testing cinematic video generation...")
        
        let cinematicPrompt = """
        [Establishing shot] A majestic castle on a cliff at dawn.
        [Smooth camera movement] The camera slowly zooms towards the castle gates.
        [Professional lighting] Golden hour sunlight illuminates the stone walls.
        High quality animation, 4K resolution, cinematic composition.
        """
        
        generator.generateVideo(
            prompt: cinematicPrompt,
            duration: 5.0
        ) { result in
            switch result {
            case .success(let videoURL):
                print("✅ Cinematic video generated: \(videoURL)")
                self.displayVideo(url: videoURL)
                
            case .failure(let error):
                print("❌ Failed: \(error)")
            }
        }
    }
    
    /// Display video in the app
    private func displayVideo(url: String) {
        guard let videoURL = URL(string: url) else {
            print("❌ Invalid video URL")
            return
        }
        
        DispatchQueue.main.async {
            // Get the top view controller
            guard let window = UIApplication.shared.windows.first,
                  let rootVC = window.rootViewController else {
                print("❌ Could not find root view controller")
                return
            }
            
            // Create video player view controller
            let playerVC = VideoPlayerViewController(videoURL: videoURL)
            
            // Present modally
            rootVC.present(playerVC, animated: true) {
                print("📱 Video player presented")
            }
        }
    }
    
    /// Handle generation errors
    private func handleError(_ error: VideoGenerationError) {
        switch error {
        case .networkError(let networkError):
            print("🌐 Network issue: \(networkError.localizedDescription)")
            print("💡 Check your internet connection")
            
        case .apiError(let message):
            print("🔑 API error: \(message)")
            if message.contains("401") || message.contains("403") {
                print("💡 Check your API key is valid")
            } else if message.contains("429") {
                print("💡 Rate limit exceeded - wait a moment")
            }
            
        case .timeout:
            print("⏱️ Generation timed out")
            print("💡 Try a simpler prompt or shorter duration")
            
        case .generationFailed(let reason):
            print("🚫 Generation failed: \(reason)")
            print("💡 Try a different prompt")
            
        default:
            print("❓ Unexpected error: \(error)")
        }
    }
}

// MARK: - Video Player View Controller

class VideoPlayerViewController: UIViewController {
    
    private let videoURL: URL
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    
    init(videoURL: URL) {
        self.videoURL = videoURL
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
        setupPlayer()
        addCloseButton()
    }
    
    private func setupPlayer() {
        // Create player
        player = AVPlayer(url: videoURL)
        
        // Create player layer
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.frame = view.bounds
        playerLayer?.videoGravity = .resizeAspect
        
        if let playerLayer = playerLayer {
            view.layer.addSublayer(playerLayer)
        }
        
        // Start playing
        player?.play()
        
        // Loop video
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerDidFinishPlaying),
            name: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem
        )
    }
    
    @objc private func playerDidFinishPlaying() {
        // Restart video
        player?.seek(to: .zero)
        player?.play()
    }
    
    private func addCloseButton() {
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("Close", for: .normal)
        closeButton.setTitleColor(.white, for: .normal)
        closeButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        closeButton.layer.cornerRadius = 8
        closeButton.contentEdgeInsets = UIEdgeInsets(top: 10, left: 20, bottom: 10, right: 20)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        
        view.addSubview(closeButton)
        
        NSLayoutConstraint.activate([
            closeButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            closeButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }
    
    @objc private func closeTapped() {
        player?.pause()
        dismiss(animated: true)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = view.bounds
    }
}

// MARK: - Usage in WebViewController

extension WebViewController {
    
    /// Handle video generation request from JavaScript
    func generateVideoFromJS(prompt: String, callbackId: String) {
        print("📱 iOS: Received video generation request")
        print("📝 Prompt: \(prompt)")
        
        // Initialize generator with your API key
        let apiKey = ProcessInfo.processInfo.environment["REPLICATE_API_KEY"] ?? "YOUR_API_KEY_HERE"
        let generator = ReplicateVideoGenerator(apiToken: apiKey)
        
        // Generate video
        generator.generateVideo(prompt: prompt, duration: 5.0) { [weak self] result in
            switch result {
            case .success(let videoURL):
                // Send success response to JavaScript
                let response: [String: Any] = [
                    "success": true,
                    "videoURL": videoURL,
                    "message": "Video generated successfully"
                ]
                self?.sendResponse(callbackId: callbackId, data: response)
                
            case .failure(let error):
                // Send error response to JavaScript
                let response: [String: Any] = [
                    "success": false,
                    "error": error.localizedDescription
                ]
                self?.sendResponse(callbackId: callbackId, data: response)
            }
        }
    }
}

// MARK: - Import Required Frameworks

import AVFoundation
import AVKit
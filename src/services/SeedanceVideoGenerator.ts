/**
 * Seedance-1-Pro Video Generator for StoryTV iOS
 * Model: bytedance/seedance-1-pro
 * Documentation: https://replicate.com/bytedance/seedance-1-pro
 */

// Install: npm install replicate
// Usage: Set REPLICATE_API_TOKEN environment variable

interface SeedanceInput {
    prompt: string;
    seed?: number;
    duration?: number;
    num_inference_steps?: number;
    guidance_scale?: number;
}

interface PredictionResponse {
    id: string;
    model: string;
    version: string;
    status: 'starting' | 'processing' | 'succeeded' | 'failed' | 'canceled';
    input: SeedanceInput;
    output?: string;
    error?: string;
    logs?: string;
    metrics?: {
        predict_time?: number;
    };
    created_at: string;
    started_at?: string;
    completed_at?: string;
    urls: {
        get: string;
        cancel: string;
    };
}

export class SeedanceVideoGenerator {
    private readonly apiUrl = 'https://api.replicate.com/v1';
    private readonly modelOwner = 'bytedance';
    private readonly modelName = 'seedance-1-pro';
    private readonly modelVersion = 'latest'; // Will use the latest version
    private apiToken: string;

    constructor(apiToken?: string) {
        this.apiToken = apiToken || process.env.REPLICATE_API_TOKEN || '';
        
        if (!this.apiToken) {
            console.error('❌ REPLICATE_API_TOKEN not set. Please configure your API key.');
        }
    }

    /**
     * Generate a video using Seedance-1-Pro
     * @param prompt - Text description of the video to generate
     * @param options - Optional generation parameters
     * @returns Promise with video URL
     */
    async generateVideo(
        prompt: string,
        options: Partial<SeedanceInput> = {}
    ): Promise<string> {
        try {
            console.log('🎬 Starting Seedance-1-Pro video generation');
            console.log('📝 Prompt:', prompt);

            // Create prediction
            const prediction = await this.createPrediction({
                prompt,
                seed: options.seed || Math.floor(Math.random() * 1000000),
                duration: options.duration || 5.0,
                num_inference_steps: options.num_inference_steps || 30,
                guidance_scale: options.guidance_scale || 5.0
            });

            console.log('✅ Prediction created:', prediction.id);

            // Poll for completion
            const result = await this.pollPrediction(prediction.id);
            
            if (result.status === 'succeeded' && result.output) {
                console.log('🎥 Video ready:', result.output);
                return result.output;
            } else {
                throw new Error(result.error || 'Video generation failed');
            }

        } catch (error) {
            console.error('❌ Video generation error:', error);
            throw error;
        }
    }

    /**
     * Create a new prediction
     */
    private async createPrediction(input: SeedanceInput): Promise<PredictionResponse> {
        const response = await fetch(`${this.apiUrl}/models/${this.modelOwner}/${this.modelName}/predictions`, {
            method: 'POST',
            headers: {
                'Authorization': `Bearer ${this.apiToken}`,
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({ input })
        });

        if (!response.ok) {
            const error = await response.text();
            throw new Error(`API Error (${response.status}): ${error}`);
        }

        return await response.json();
    }

    /**
     * Poll prediction status until completion
     */
    private async pollPrediction(
        predictionId: string,
        maxAttempts: number = 60,
        intervalMs: number = 5000
    ): Promise<PredictionResponse> {
        let attempts = 0;

        while (attempts < maxAttempts) {
            const response = await fetch(`${this.apiUrl}/predictions/${predictionId}`, {
                headers: {
                    'Authorization': `Bearer ${this.apiToken}`,
                }
            });

            if (!response.ok) {
                throw new Error(`Failed to get prediction status: ${response.statusText}`);
            }

            const prediction: PredictionResponse = await response.json();
            
            // Log progress
            const progress = Math.min(90, 10 + (attempts * 1.5));
            console.log(`⏳ Status: ${prediction.status} - Progress: ${Math.round(progress)}%`);

            // Check completion states
            if (prediction.status === 'succeeded') {
                return prediction;
            } else if (prediction.status === 'failed' || prediction.status === 'canceled') {
                throw new Error(prediction.error || `Prediction ${prediction.status}`);
            }

            // Wait before next poll
            await new Promise(resolve => setTimeout(resolve, intervalMs));
            attempts++;
        }

        throw new Error('Video generation timed out after 5 minutes');
    }

    /**
     * Generate video with enhanced prompt
     */
    async generateEnhancedVideo(prompt: string): Promise<string> {
        // Enhance prompt with cinematic descriptions
        const enhancedPrompt = this.enhancePrompt(prompt);
        
        return this.generateVideo(enhancedPrompt, {
            duration: 5.0,
            num_inference_steps: 30,
            guidance_scale: 5.0
        });
    }

    /**
     * Enhance prompt for better video generation
     */
    private enhancePrompt(prompt: string): string {
        const cinematicEnhancements = [
            '[Cinematic shot]',
            '[Smooth camera movement]',
            '[Professional lighting]',
            '[High quality animation]',
            '[4K resolution]'
        ];

        // Add random cinematic enhancement
        const enhancement = cinematicEnhancements[Math.floor(Math.random() * cinematicEnhancements.length)];
        
        // Return enhanced prompt
        return `${prompt}. ${enhancement}`;
    }

    /**
     * Alternative: Use with wait preference for synchronous generation
     */
    async generateVideoSync(prompt: string): Promise<string> {
        const response = await fetch(`${this.apiUrl}/models/${this.modelOwner}/${this.modelName}/predictions`, {
            method: 'POST',
            headers: {
                'Authorization': `Bearer ${this.apiToken}`,
                'Content-Type': 'application/json',
                'Prefer': 'wait=60' // Wait up to 60 seconds for completion
            },
            body: JSON.stringify({
                input: {
                    prompt,
                    duration: 5.0,
                    num_inference_steps: 30,
                    guidance_scale: 5.0
                }
            })
        });

        if (!response.ok) {
            const error = await response.text();
            throw new Error(`API Error (${response.status}): ${error}`);
        }

        const result: PredictionResponse = await response.json();
        
        if (result.status === 'succeeded' && result.output) {
            return result.output;
        } else {
            throw new Error(result.error || 'Video generation failed');
        }
    }

    /**
     * Download video to local file (Node.js only)
     */
    async downloadVideo(videoUrl: string, outputPath: string): Promise<void> {
        const response = await fetch(videoUrl);
        
        if (!response.ok) {
            throw new Error(`Failed to download video: ${response.statusText}`);
        }

        const buffer = await response.arrayBuffer();
        
        // For Node.js environment
        if (typeof window === 'undefined') {
            const { writeFile } = await import('fs/promises');
            await writeFile(outputPath, Buffer.from(buffer));
            console.log(`✅ Video saved to ${outputPath}`);
        } else {
            // For browser environment - trigger download
            const blob = new Blob([buffer], { type: 'video/mp4' });
            const url = URL.createObjectURL(blob);
            const a = document.createElement('a');
            a.href = url;
            a.download = outputPath;
            a.click();
            URL.revokeObjectURL(url);
            console.log(`✅ Video download initiated`);
        }
    }
}

// Example usage
/*
// Using environment variable
const generator = new SeedanceVideoGenerator();

// Or with explicit API key
const generator = new SeedanceVideoGenerator('r8_YOUR_API_KEY_HERE');

// Generate a video
try {
    const videoUrl = await generator.generateVideo(
        "A magical cartoon character dancing in a fantasy forest",
        {
            duration: 5.0,
            seed: 42
        }
    );
    
    console.log('Video URL:', videoUrl);
    
    // Download the video
    await generator.downloadVideo(videoUrl, 'output.mp4');
    
} catch (error) {
    console.error('Failed to generate video:', error);
}
*/

// For use with Replicate SDK (recommended)
/*
import Replicate from "replicate";

const replicate = new Replicate({
    auth: process.env.REPLICATE_API_TOKEN,
});

const output = await replicate.run(
    "bytedance/seedance-1-pro",
    {
        input: {
            prompt: "A magical cartoon character dancing in a fantasy forest"
        }
    }
);

console.log(output);
*/
/**
 * StoryTV.ai iOS Main Entry Point
 * AI-powered video generation for iOS WebView
 */

class StoryTVApp {
    // API Configuration - Set via environment or build config
    private readonly REPLICATE_API_URL = 'https://api.replicate.com/v1';
    private readonly REPLICATE_API_TOKEN = process.env.REPLICATE_API_KEY || 'YOUR_API_KEY_HERE';
    private readonly REPLICATE_MODEL_VERSION = '5fe042776269a7262e69b14f0b835b88b8e5eff9f990cadf31b8f984ed0419ad';

    constructor() {
        console.log('🚀 StoryTV.ai iOS initialized');
        this.init();
    }

    private init(): void {
        if (!this.REPLICATE_API_TOKEN || this.REPLICATE_API_TOKEN === 'YOUR_API_KEY_HERE') {
            console.error('❌ Replicate API key not configured. See API_CONFIGURATION.md');
        } else {
            console.log('✅ API configured and ready');
        }
    }
}

// Initialize app
const app = new StoryTVApp();
(window as any).StoryTVApp = app;

export default StoryTVApp;

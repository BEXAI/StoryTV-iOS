# StoryTV iOS - API Configuration Guide

## Overview
This guide explains how to configure the StoryTV iOS app with your Replicate API key for video generation.

## Setting Up Your API Key

### 1. Get a Replicate API Key
1. Sign up at [Replicate.com](https://replicate.com)
2. Go to your [Account Settings](https://replicate.com/account/api-tokens)
3. Create a new API token
4. Copy the token (starts with `r8_`)

### 2. Configure the iOS App

#### Option A: Environment Variable (Recommended for Development)
Create a `.env` file in the project root:
```bash
cp .env.example .env
```

Edit `.env` and add your key:
```
REPLICATE_API_KEY=your_api_key_here
```

#### Option B: Direct Configuration (For Production Build)
Update the API key in the source code before building:

1. Edit `src/main.ts`:
```typescript
private readonly REPLICATE_API_TOKEN = 'your_api_key_here';
```

2. Edit `xcode/StoryTV/WebApp/index.html`:
```javascript
this.REPLICATE_API_TOKEN = 'your_api_key_here';
```

### 3. Rebuild the App
After configuring your API key:
```bash
npm run build:ios
```

Then open in Xcode and run on your device.

## Security Considerations

### For Development
- Use environment variables to keep keys out of source control
- Never commit `.env` files to git

### For Production
- Consider implementing a backend proxy service
- Store API keys in iOS Keychain for native apps
- Use environment-specific build configurations

## API Usage & Costs

### Replicate Pricing
- Each 10-second video: ~$0.12-0.20
- Billing: Pay-as-you-go
- Monitor usage: [Replicate Dashboard](https://replicate.com/account/billing)

### Model Configuration
The app uses Seedance-1-Pro model:
- Model Version: `5fe042776269a7262e69b14f0b835b88b8e5eff9f990cadf31b8f984ed0419ad`
- Output: 10-second, 1080p videos
- Format: MP4 with H.264 encoding

## Troubleshooting

### API Key Not Working
1. Verify the key starts with `r8_`
2. Check for extra spaces or characters
3. Ensure your Replicate account has credits
4. Test the key at [Replicate API Explorer](https://replicate.com/docs/reference/http)

### Build Issues
1. Clear the build cache: `npm run clean`
2. Reinstall dependencies: `npm install`
3. Rebuild: `npm run build:ios`

### Network Errors
1. Check internet connection
2. Verify firewall settings allow HTTPS to api.replicate.com
3. Test with a simple curl command:
```bash
curl -H "Authorization: Token your_api_key_here" \
     https://api.replicate.com/v1/models
```

## Support

For additional help:
- [Replicate Documentation](https://replicate.com/docs)
- [GitHub Issues](https://github.com/BEXAI/StoryTV-iOS/issues)
- [Replicate Discord](https://discord.gg/replicate)

---

*Last Updated: August 28, 2025*
# Cloudinary Setup Instructions

## Free Tier Benefits
- 25 GB storage
- 25 GB monthly bandwidth
- Unlimited API requests
- No credit card required for free tier

## Setup Steps

1. **Sign up for free**: https://cloudinary.com/users/register/free

2. **Get your Cloud Name**:
   - After signing up, go to Dashboard
   - Copy your "Cloud Name"

3. **Create Upload Preset**:
   - Go to Settings → Upload
   - Scroll to "Upload presets"
   - Click "Add upload preset"
   - Name: `gamified_learning`
   - Signing Mode: **Unsigned** (important!)
   - Save

4. **Update cloudinary_service.dart**:
   - Open [lib/services/cloudinary_service.dart](lib/services/cloudinary_service.dart)
   - Replace `your-cloud-name` with your actual Cloud Name:
     ```dart
     const String CLOUDINARY_CLOUD_NAME = 'your-cloud-name';
     ```

5. **Verify Upload Preset name matches**:
   - Line with `CLOUDINARY_UPLOAD_PRESET` should match the preset name you created
   - Default: `'gamified_learning'`

6. **Hot reload and test upload**:
   - Once configured, uploads will work immediately
   - Images will be stored in Cloudinary
   - Firestore will store the Cloudinary URLs

## Troubleshooting

**Error: "upload_preset not found"**
- Check preset name in cloudinary_service.dart matches exactly what you created
- Preset must be set to "Unsigned"

**Error: "Invalid cloud_name"**
- Verify CLOUDINARY_CLOUD_NAME is correctly set in cloudinary_service.dart

**Uploads still slow?**
- Cloudinary is slower than Firebase Storage but still reasonable (~2-5 seconds for images)
- Free tier has rate limits but should be fine for development

## Production Notes
- Always set upload preset to "Unsigned" for client-side uploads
- Add folder tags to organize uploads (done automatically)
- Consider enabling transformations for image optimization

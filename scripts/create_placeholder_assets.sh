#!/bin/bash
# =============================================================================
# Creates placeholder asset files so the project builds without real images.
# Replace all generated images with your real brand assets before publishing.
# Requires: ImageMagick (brew install imagemagick OR apt install imagemagick)
# =============================================================================

set -e
echo "Creating placeholder assets..."

mkdir -p assets/images assets/fonts assets/lottie

# Check for ImageMagick
if command -v convert &> /dev/null; then
  # App icon 1024x1024
  convert -size 1024x1024 \
    gradient:'#1565C0-#7C3AED' \
    -gravity Center \
    -font DejaVu-Sans-Bold -pointsize 120 -fill white \
    -annotate 0 "R" \
    assets/images/app_icon.png
  echo "✅ Generated: assets/images/app_icon.png"

  # App icon foreground (for adaptive icon)
  convert -size 1024x1024 \
    xc:transparent \
    -gravity Center \
    -font DejaVu-Sans-Bold -pointsize 180 -fill white \
    -annotate 0 "R" \
    assets/images/app_icon_foreground.png
  echo "✅ Generated: assets/images/app_icon_foreground.png"

  # Splash logo
  convert -size 512x512 \
    gradient:'#1565C0-#7C3AED' \
    -gravity Center \
    -font DejaVu-Sans-Bold -pointsize 100 -fill white \
    -annotate 0 "RightPDF" \
    assets/images/splash_logo.png
  echo "✅ Generated: assets/images/splash_logo.png"

  # Feature graphic for Play Store (1024x500)
  convert -size 1024x500 \
    gradient:'#1565C0-#7C3AED' \
    -gravity Center \
    -font DejaVu-Sans-Bold -pointsize 80 -fill white \
    -annotate 0 "RightPDF AI Converter" \
    assets/images/feature_graphic.png
  echo "✅ Generated: assets/images/feature_graphic.png (upload to Play Console)"

  # Mipmap icons
  for dir in mipmap-mdpi mipmap-hdpi mipmap-xhdpi mipmap-xxhdpi mipmap-xxxhdpi; do
    case $dir in
      mipmap-mdpi)    SIZE=48 ;;
      mipmap-hdpi)    SIZE=72 ;;
      mipmap-xhdpi)   SIZE=96 ;;
      mipmap-xxhdpi)  SIZE=144 ;;
      mipmap-xxxhdpi) SIZE=192 ;;
    esac
    OUT="android/app/src/main/res/$dir"
    mkdir -p "$OUT"
    convert -size ${SIZE}x${SIZE} gradient:'#1565C0-#7C3AED' \
      -gravity Center -font DejaVu-Sans-Bold -pointsize $((SIZE/3)) -fill white \
      -annotate 0 "R" "$OUT/ic_launcher.png"
    convert -size ${SIZE}x${SIZE} gradient:'#1565C0-#7C3AED' \
      -gravity Center -font DejaVu-Sans-Bold -pointsize $((SIZE/3)) -fill white \
      -annotate 0 "R" "$OUT/ic_launcher_round.png"
    echo "✅ Generated: $OUT/ic_launcher*.png (${SIZE}px)"
  done

else
  # Fallback: create minimal 1x1 PNG placeholders
  echo "⚠️  ImageMagick not found. Creating 1x1 placeholder PNGs."
  echo "   Install ImageMagick to generate proper icons: brew install imagemagick"
  
  # Base64-encoded minimal 1x1 blue PNG
  BLUE_PNG="iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg=="
  
  for f in app_icon app_icon_foreground splash_logo feature_graphic; do
    echo $BLUE_PNG | base64 -d > assets/images/$f.png
    echo "  ✅ Created placeholder: assets/images/$f.png"
  done

  for dir in mipmap-mdpi mipmap-hdpi mipmap-xhdpi mipmap-xxhdpi mipmap-xxxhdpi; do
    OUT="android/app/src/main/res/$dir"
    mkdir -p "$OUT"
    echo $BLUE_PNG | base64 -d > "$OUT/ic_launcher.png"
    echo $BLUE_PNG | base64 -d > "$OUT/ic_launcher_round.png"
    echo "  ✅ Created placeholder: $OUT/ic_launcher*.png"
  done
fi

# Create empty Poppins font placeholders (flutter_native_splash needs them declared in pubspec)
# Download real fonts from: https://fonts.google.com/specimen/Poppins
for weight in Regular Medium SemiBold Bold; do
  if [ ! -f "assets/fonts/Poppins-$weight.ttf" ]; then
    touch "assets/fonts/Poppins-$weight.ttf"
    echo "  ⚠️  Placeholder: assets/fonts/Poppins-$weight.ttf (download real font from fonts.google.com)"
  fi
done

echo ""
echo "✅ Placeholder assets created!"
echo "⚠️  IMPORTANT: Replace all placeholders with real brand assets before Play Store submission."
echo ""
echo "Real assets needed:"
echo "  assets/images/app_icon.png          (1024x1024, your app icon)"
echo "  assets/images/app_icon_foreground.png (for adaptive icons)"
echo "  assets/images/splash_logo.png       (for splash screen)"
echo "  assets/images/feature_graphic.png   (1024x500, Play Store feature graphic)"
echo "  assets/fonts/Poppins-*.ttf          (download from fonts.google.com)"
echo "  Mipmap icons in android/app/src/main/res/mipmap-*/"

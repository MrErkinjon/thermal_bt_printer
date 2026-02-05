import 'dart:typed_data';
import 'package:image/image.dart' as img;

class ImageUtils {
  /// Converts an image to a monochrome bitmap using Floyd-Steinberg dithering.
  /// This is CPU intensive and should run in an Isolate.
  static img.Image ditherImage(img.Image input) {
    // 1. Convert to grayscale first
    final grayscale = img.grayscale(input);

    final width = grayscale.width;
    final height = grayscale.height;

    // We can't modify pixels in-place easily with the new image library logic sometimes,
    // but let's try standard FS algorithm.
    // 4.x version of 'image' package treats images as a buffer.

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final pixel = grayscale.getPixel(x, y);
        // Luminance is roughly the generic value in grayscale
        // In image v4, we use getLuminance usually or just the channel.
        // Let's assume r=g=b.
        final oldPixel = pixel.r;
        final newPixel = oldPixel < 128 ? 0 : 255;

        grayscale.setPixelRgb(x, y, newPixel, newPixel, newPixel);

        final quantError = oldPixel - newPixel;

        // Distribution
        if (x + 1 < width) _addError(grayscale, x + 1, y, quantError * 7 / 16);
        if (x - 1 >= 0 && y + 1 < height)
          _addError(grayscale, x - 1, y + 1, quantError * 3 / 16);
        if (y + 1 < height) _addError(grayscale, x, y + 1, quantError * 5 / 16);
        if (x + 1 < width && y + 1 < height)
          _addError(grayscale, x + 1, y + 1, quantError * 1 / 16);
      }
    }
    return grayscale;
  }

  static void _addError(img.Image image, int x, int y, double error) {
    if (x >= 0 && x < image.width && y >= 0 && y < image.height) {
      final pixel = image.getPixel(x, y);
      final current = pixel.r;
      var newVal = (current + error).round().clamp(0, 255);
      image.setPixelRgb(x, y, newVal, newVal, newVal);
    }
  }

  /// Converts the monochrome image to ESC/POS raster bit image format (GS v 0).
  static List<int> toRasterFormat(img.Image image) {
    final width = image.width;
    final height = image.height;
    final xL = (width + 7) ~/ 8; // bytes per row
    final List<int> data = [];

    // Header: GS v 0 m xL xH yL yH
    // m=0 (density normal)
    data.addAll([0x1D, 0x76, 0x30, 0]);
    data.addAll([xL % 256, xL ~/ 256]);
    data.addAll([height % 256, height ~/ 256]);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x += 8) {
        int byte = 0;
        for (int b = 0; b < 8; b++) {
          if (x + b < width) {
            final pixel = image.getPixel(x + b, y);
            // Black (0) is printed, White (255) is not.
            // In thermal printing, 1 = dot (black), 0 = no dot (white).
            // But our image has 0=black, 255=white.
            // So if pixel < 128 (dark), set bit to 1.
            if (pixel.r < 128) {
              byte |= (1 << (7 - b));
            }
          }
        }
        data.add(byte);
      }
    }
    return data;
  }
}

import 'package:image/image.dart' as imgLib;
void main() {
   final img = imgLib.Image(width: 100, height: 100);
   final cropped = imgLib.copyCrop(img, x: 10, y: 10, width: 50, height: 50);
}

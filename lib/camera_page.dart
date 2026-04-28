import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:permission_handler/permission_handler.dart';
import 'package:image/image.dart' as imgLib;
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'services/photo_service.dart';
import 'l10n/localization.dart';

final xFileProvider = StateProvider((ref) => XFile(''));

enum EnumCameraDescription { front, back }

class ProfileScreen extends StatefulHookConsumerWidget {
  const ProfileScreen({super.key});
  static const routeName = 'profile-screen';

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final xFileState = ref.watch(xFileProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: Center(child: kIsWeb ? Image.network(xFileState.path) : Image.file(File(xFileState.path))),
    );
  }
}

class TakePhotoWithCamera extends StatefulWidget {
  @override
  _TakePhotoWithCameraState createState() => _TakePhotoWithCameraState();
}

class _TakePhotoWithCameraState extends State<TakePhotoWithCamera> {
  late CameraController _controller;
  late List<CameraDescription> _cameras;
  bool _isCameraInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    _controller = CameraController(_cameras[0], ResolutionPreset.veryHigh, enableAudio: false);
    await _controller.initialize();
    setState(() {
      _isCameraInitialized = true;
    });
  }


  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Take Photo')),
      body: _isCameraInitialized
          ? Stack(
        children: [
          CameraPreview(_controller),
          Positioned(
            top: 100,
            left: 100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const Positioned(
            bottom: 50,
            left: 50,
            child: Text(
              'Align the object within the frame',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ],
      )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
class CameraPage extends StatefulWidget {
  final String? existingImageUrl;
  final String? caseId;
  final String? doctorId;
  final int? imageIndex;

  const CameraPage({Key? key, this.existingImageUrl, this.caseId, this.doctorId, this.imageIndex}) : super(key: key);

  @override
  _CameraPageState createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late CameraController controller;
  bool isPermissionGranted = false;
  bool isCameraInitialized = false;
  bool isImageCaptured = false;
  XFile? capturedImage;
  Uint8List? croppedBytes;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final cameraStatus = await Permission.camera.status;
    if (cameraStatus.isGranted) {
      setState(() => isPermissionGranted = true);
      _initializeCamera();
    } else {
      final status = await Permission.camera.request();
      if (status.isGranted) {
        setState(() => isPermissionGranted = true);
        _initializeCamera();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Camera permission denied. Please enable it in settings.")),
        );
        openAppSettings();
      }
    }
  }


  Future<void> _initializeCamera() async {
    if (isCameraInitialized) return;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw Exception("Aucune caméra trouvée.");

      controller = CameraController(cameras[0], ResolutionPreset.veryHigh, enableAudio: false);
      await controller.initialize();
      setState(() {
        isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint("Erreur d'initialisation de la caméra : $e");
    }
  }

  Future<void> _captureImage() async {
    try {
      final XFile image = await controller.takePicture();
      final bytes = await image.readAsBytes();
      
      // Crop process
      Uint8List? finalBytes;
      try {
        imgLib.Image? decodedImage = imgLib.decodeImage(bytes);
        if (decodedImage != null) {
          double targetAspect = 3 / 4; 
          
          int cropHeight = decodedImage.height;
          int cropWidth = (cropHeight * targetAspect).round();

          if (cropWidth > decodedImage.width) {
              cropWidth = decodedImage.width;
              cropHeight = (cropWidth / targetAspect).round();
          }
          
          int offsetX = ((decodedImage.width - cropWidth) / 2).round();
          int offsetY = ((decodedImage.height - cropHeight) / 2).round();
          
          final imgLib.Image cropped = imgLib.copyCrop(
            decodedImage, 
            x: offsetX, 
            y: offsetY, 
            width: cropWidth, 
            height: cropHeight
          );
          
          finalBytes = Uint8List.fromList(imgLib.encodeJpg(cropped, quality: 90));
          
        }
      } catch (e) {
        debugPrint("Image crop error: $e");
      }

      setState(() {
        capturedImage = image;
        croppedBytes = finalBytes ?? bytes;
        isImageCaptured = true;
      });
      _showPreviewDialog();
    } catch (e) {
      debugPrint("Capture error: $e");
    }
  }

  Future<void> _uploadImageToFirebase(BuildContext context) async {
    if (capturedImage == null) return;
    if (widget.caseId == null || widget.doctorId == null) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final bytes = croppedBytes ?? await capturedImage!.readAsBytes();
      String fileName = capturedImage!.name;
      if (fileName.isEmpty || (!fileName.toLowerCase().endsWith('.png') && !fileName.toLowerCase().endsWith('.jpg') && !fileName.toLowerCase().endsWith('.jpeg'))) {
        fileName = 'capture_${DateTime.now().millisecondsSinceEpoch}.jpg';
      }
      
      // Utilisation du PhotoService
      final downloadUrl = await PhotoService().uploadPhoto(
          bytes, 
          fileName,
          widget.doctorId!, 
          widget.caseId!
      );

      Navigator.pop(context); // Fermer le loader
      
      if (downloadUrl != null) {
         // close preview dialog
         Navigator.pop(context); 
         // return data to parent
         Navigator.pop(context, downloadUrl);
      } else {
         ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).translate('errorUploadImage')))
         );
      }

    } catch (e) {
      Navigator.pop(context); // Fermer le loader si erreur
      debugPrint("Upload error: $e");
    }
  }


  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).translate('captureImageTitle'),
          style: const TextStyle(
            color: Color(0xFF2969AC),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Color(0xFF2969AC),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Image de fond en plein écran
          Positioned(
            left: 0,
            right: 0,
            bottom: -280,
            child: Transform.scale(
              scale: 1.8,
              alignment: Alignment.bottomCenter,
              child: Opacity(
                opacity: 0.4,
                child: Image.asset(
                  'assets/images/Shape.png',
                  fit: BoxFit.fitWidth,
                ),
              ),
            ),
          ),

          // Vérification des permissions et chargement de la caméra
          isPermissionGranted
              ? FutureBuilder<void>(
            future: _initializeCamera(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done &&
                  isCameraInitialized) {
                return Column(
                  children: [
                    // Zone de caméra (80% de l'écran)
                    Expanded(
                      flex: 8,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: controller.value.previewSize?.width ?? 640,
                                height: controller.value.previewSize?.height ?? 480,
                                child: CameraPreview(controller),
                              ),
                            ),
                          ),
                          // Superposition de l'image de calque (overlay)
                          Positioned.fill(
                            child: Align(
                              alignment: Alignment.center,
                              child: Opacity(
                                opacity: 0.5,
                                child: Image.asset(
                                  (widget.imageIndex != null && widget.imageIndex! <= 4)
                                      ? 'assets/images/layer${widget.imageIndex}.png'
                                      : 'assets/images/layer${(widget.imageIndex ?? 0) + 1}.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Espace pour le bouton (20% de l'écran)
                    Expanded(
                      flex: 2,
                      child: Container(
                        alignment: Alignment.center,
                        child: FloatingActionButton(
                          backgroundColor: Colors.white,
                          onPressed: _captureImage,
                          child: const Icon(Icons.camera_alt, color: Colors.black),
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          )
              : const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }



  Future<void> _showPreviewDialog() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final localization = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(localization.translate('imagePreviewTitle'), textAlign: TextAlign.center),
          contentPadding: const EdgeInsets.all(16),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          content: croppedBytes == null
              ? Text(localization.translate('imageNotCaptured'))
              : ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.75,
                    maxWidth: MediaQuery.of(context).size.width * 0.9,
                  ),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        croppedBytes!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                setState(() {
                  isCameraInitialized = false;
                  capturedImage = null;
                  croppedBytes = null;
                  isImageCaptured = false;
                });
                
                try {
                  await controller.dispose();
                } catch(e) {}
                
                await _initializeCamera();
              },
              child: Text(
                localization.translate('retakeButton'),
                style: const TextStyle(color: Colors.black),
              ),
            ),
            TextButton(
              onPressed: () => _uploadImageToFirebase(context),
              child: Text(
                localization.translate('validateButton'),
                style: const TextStyle(color: Colors.black),
              ),
            ),
          ],
        );
      },
    );
  }
}

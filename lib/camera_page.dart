import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:firebase_storage/firebase_storage.dart';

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
      body: Center(child: Image.file(File(xFileState.path))),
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
    _controller = CameraController(_cameras[0], ResolutionPreset.high);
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
  final String? patientId;
  final int? imageIndex;

  const CameraPage({Key? key, this.existingImageUrl, this.patientId, this.imageIndex}) : super(key: key);

  @override
  _CameraPageState createState() => _CameraPageState(patientId, imageIndex);
}

class _CameraPageState extends State<CameraPage> {
  late CameraController controller;
  bool isPermissionGranted = false;
  bool isCameraInitialized = false;
  bool isImageCaptured = false;
  XFile? capturedImage;
  final String? patientId;
  final int? imageIndex;

  _CameraPageState(this.patientId, this.imageIndex);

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
      if (cameras.isEmpty) throw Exception("No cameras found.");

      controller = CameraController(cameras[0], ResolutionPreset.medium);
      await controller.initialize();
      setState(() {
        isCameraInitialized = true;
      });
    } catch (e) {
      debugPrint("Camera initialization error: $e");
    }
  }

  Future<void> _captureImage() async {
    try {
      final XFile image = await controller.takePicture();
      setState(() {
        capturedImage = image;
        isImageCaptured = true;
      });
      _showPreviewDialog();
    } catch (e) {
      debugPrint("Capture error: $e");
    }
  }

  Future<void> _uploadImageToFirebase(BuildContext context) async {
    if (capturedImage == null) return;

    try {
      // Chemin de stockage de l'image existante (si elle existe)
      final existingImageUrl = widget.existingImageUrl; // Vous pouvez passer cette URL depuis la page précédente

      // Si une URL d'image existe, essayez de la supprimer
      if (existingImageUrl != null && existingImageUrl.isNotEmpty) {
        final storageRef = FirebaseStorage.instance.refFromURL(existingImageUrl);
        await storageRef.delete(); // Supprimer l'image existante
        debugPrint("Image supprimée de Firebase Storage");
      }

      // Télécharger la nouvelle image
      final file = File(capturedImage!.path);
      final storageRef = FirebaseStorage.instance.ref().child(
          'images/${widget.patientId}/${DateTime.now().toIso8601String()}.jpg');
      await storageRef.putFile(file);
      final downloadUrl = await storageRef.getDownloadURL();

      // Mettre à jour Firestore avec l'URL de la nouvelle image
      await FirebaseFirestore.instance
          .collection('patients')
          .doc(widget.patientId)
          .update({
        'image${widget.imageIndex}': downloadUrl,
      });

      // Fermer les dialogues et revenir à la page précédente
      Navigator.pop(context);
      Navigator.pop(context, downloadUrl);

    } catch (e) {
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Capture Image',
          style: TextStyle(
              color: Color(0xFF2969AC),
              fontWeight: FontWeight.bold
          ),
        ),
      backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(
              Icons.arrow_back,
              color: Color(0xFF2969AC)
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isPermissionGranted
          ? FutureBuilder<void>(
        future: _initializeCamera(), // Utilisez le Future directement pour initialiser la caméra
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done && isCameraInitialized) {
            return Column(
              children: [
                // La vue de la caméra avec un espace pour la superposition
                Stack(
                  children: [
                    CameraPreview(controller),  // La prévisualisation de la caméra en bas
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: Opacity(
                          opacity: 0.5,
                          child: Image.asset('assets/images/layer${widget.imageIndex ?? 0 + 1}.png'),
                        ),
                      ),
                    ),
                  ],
                ),

                // Le bouton flottant placé en bas
                Padding(
                  padding: const EdgeInsets.all(50.0), // Marge autour du bouton
                  child: FloatingActionButton(
                    backgroundColor: Colors.white,
                    onPressed: _captureImage,
                    child: const Icon(Icons.camera_alt),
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
    );
  }


  Future<void> _showPreviewDialog() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Preview Image'),
          content: capturedImage == null
              ? const Text('No image captured.')
              : Image.file(File(capturedImage!.path)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const  Text(
                'Retake',
                style: TextStyle(color: Colors.black),  // Modifier la couleur du texte dans l'appbar
              ),
            ),
            TextButton(
              onPressed: () => _uploadImageToFirebase(context),
              child: const  Text(
                'Confirm',
                style: TextStyle(color: Colors.black),  // Modifier la couleur du texte dans l'appbar
              ),
            ),
          ],
        );
      },
    );
  }
}

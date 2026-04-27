import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';

class CloudinaryService {
  static const _cloudName    = 'dyd6layw2';
  static const _uploadPreset = 'hustle_village_uploads';

  final _cloudinary = CloudinaryPublic(
    _cloudName,
    _uploadPreset,
    cache: false,
  );

  Future<String> uploadImage(File file, {String folder = 'services'}) async {
    final response = await _cloudinary.uploadFile(
      CloudinaryFile.fromFile(
        file.path,
        resourceType: CloudinaryResourceType.Image,
        folder:       folder,
      ),
    );
    return response.secureUrl;
  }

  Future<String> uploadAudio(File file, {String folder = 'conversations'}) async {
    final response = await _cloudinary.uploadFile(
      CloudinaryFile.fromFile(
        file.path,
        resourceType: CloudinaryResourceType.Auto,
        folder:       folder,
      ),
    );
    return response.secureUrl;
  }
}

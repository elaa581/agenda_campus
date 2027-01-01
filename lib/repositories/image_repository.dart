import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

abstract interface class ImageRepository {
  Future<String?> choisirEtEnvoyer();
}

class CloudinaryImageRepository implements ImageRepository {
  static const _cloud = 'TON_CLOUD_NAME';
  static const _preset = 'TON_PRESET';

  @override
  Future<String?> choisirEtEnvoyer() async {
    final f = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 1200, imageQuality: 80);
    if (f == null) return null;

    final requete = http.MultipartRequest('POST',
        Uri.parse('https://api.cloudinary.com/v1_1/$_cloud/image/upload'))
      ..fields['upload_preset'] = _preset
      ..files.add(http.MultipartFile.fromBytes('file', await f.readAsBytes(),
          filename: f.name));

    final reponse = await requete.send().timeout(const Duration(seconds: 30));
    final texte = await reponse.stream.bytesToString();
    if (reponse.statusCode != 200) throw Exception(texte);
    return jsonDecode(texte)['secure_url'] as String;
  }
}
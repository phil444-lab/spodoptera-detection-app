import 'dart:io';
import 'dart:convert';
import '../utilities/constants.dart';
import 'package:http/http.dart' as http;
import 'device_fingerprint.dart';

class ApiService {

  /// Enregistrement utilisateur
  Future<Map<String, dynamic>> registerUser(String firstName, String lastName, String email) async {
    var url = Uri.parse('$baseURL/api/register/');

    /// Génération ou récupération de l'empreinte numérique
    String fingerprint = await DeviceFingerprint.generateFingerprint();

    try {
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "first_name": firstName,
          "last_name": lastName,
          "email": email,
          "fingerprint": fingerprint,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "data": jsonDecode(response.body),
          "fingerprint": fingerprint,
        };
      } else {
        return {
          "success": false,
          "error": 'Erreur ${response.statusCode}: ${response.reasonPhrase}',
          "fingerprint": fingerprint,
        };
      }
    } catch (e) {
      return {
        "success": false,
        "error": e.toString(),
        "fingerprint": fingerprint,
      };
    }
  }

  /// Récupérer les profils d'un appareil via son empreinte
  Future<Map<String, dynamic>> getDeviceProfiles() async {
    /// Génération ou récupération de l'empreinte numérique
    String fingerprint = await DeviceFingerprint.generateFingerprint();

    var url = Uri.parse('$baseURL/api/device-profiles/?fingerprint=$fingerprint');

    try {
      var response = await http.get(
        url,
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        return {
          "success": true,
          "data": jsonDecode(response.body),
          "fingerprint": fingerprint,
        };
      } else {
        return {
          "success": false,
          "error": "Erreur ${response.statusCode}: ${response.reasonPhrase}",
          "fingerprint": fingerprint,
        };
      }
    } catch (e) {
      return {
        "success": false,
        "error": e.toString(),
        "fingerprint": fingerprint,
      };
    }
  }

  /// Détection de l'image
  Future<Map<String, dynamic>> uploadImage({required File imageFile, required int userId, required double latitude, required double longitude}) async {
    var uri = Uri.parse('$baseURL/api/predict/');
    var request = http.MultipartRequest('POST', uri);

    request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    request.fields['user_id'] = userId.toString();
    request.fields['latitude'] = latitude.toString();
    request.fields['longitude'] = longitude.toString();

    try {
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'error': 'Erreur ${response.statusCode}: ${response.reasonPhrase}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// Valider/invalider une détection
  Future<Map<String, dynamic>> updateTestSuccess({required int userId, required int observationId, required bool successAccordingUser}) async {
    var url = Uri.parse('$baseURL/api/update-test-success/');
    try {
      var response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "observation_id": observationId,
          "success_according_user": successAccordingUser,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "error": "Erreur ${response.statusCode}: ${response.reasonPhrase}"
        };
      }
    } catch (e) {
      return {"success": false, "error": e.toString()};
    }
  }
}

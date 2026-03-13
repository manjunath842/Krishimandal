import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../data/repositories/app_repository.dart';
import '../domain/models/models.dart';

class DiagnosisViewModel extends ChangeNotifier {
  DiagnosisViewModel(this.repository, {ImagePicker? picker})
    : picker = picker ?? ImagePicker();

  final AppRepository repository;
  final ImagePicker picker;

  Uint8List? imageBytes;
  CropDiagnosis? result;
  bool analyzing = false;
  String? error;

  Future<void> pickAndAnalyze(ImageSource source) async {
    error = null;
    result = null;
    final file = await picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 2000,
    );
    if (file == null) return;
    imageBytes = await file.readAsBytes();
    analyzing = true;
    notifyListeners();
    try {
      result = await repository.diagnoseCrop(imageBytes!);
    } catch (exception) {
      error = exception.toString();
    } finally {
      analyzing = false;
      notifyListeners();
    }
  }
}

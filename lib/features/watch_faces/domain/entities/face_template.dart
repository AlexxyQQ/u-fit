import '../enums/face_template_category.dart';
import 'face_design.dart';

/// A ready-made face the user can apply or edit. The label comes from the
/// locale key `features.watchFaces.templates.<id>`.
class FaceTemplate {
  const FaceTemplate({
    required this.id,
    required this.category,
    required this.design,
  });

  final String id;
  final FaceTemplateCategory category;
  final FaceDesign design;
}

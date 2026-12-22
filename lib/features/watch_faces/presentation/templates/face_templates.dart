import '../../domain/entities/face_template.dart';
import '../../domain/enums/face_template_category.dart';
import 'analog_face_templates.dart';
import 'digital_face_templates.dart';
import 'unique_face_templates.dart';

abstract final class FaceTemplates {
  static const List<FaceTemplate> all = [
    ...AnalogFaceTemplates.all,
    ...DigitalFaceTemplates.all,
    ...UniqueFaceTemplates.all,
  ];

  static List<FaceTemplate> of({required FaceTemplateCategory category}) => [
    for (final template in all)
      if (template.category == category) template,
  ];
}

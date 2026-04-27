import 'wing_model.dart';

class SocietyModel {
  final String id;
  final String name;
  final List<WingModel> wings;

  SocietyModel({
    required this.id,
    required this.name,
    required this.wings,
  });

  factory SocietyModel.fromJson(Map<String, dynamic> json) {
    return SocietyModel(
      id: json['id'],
      name: json['name'],
      wings: (json['wings'] as List).map((x) => WingModel.fromJson(x)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'wings': wings.map((x) => x.toJson()).toList(),
    };
  }
}

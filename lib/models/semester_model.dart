class SemesterModel {
  final String id;
  final int number;

  SemesterModel({
    required this.id,
    required this.number,
  });

  factory SemesterModel.fromMap(Map<String, dynamic> data, String id) {
    return SemesterModel(
      id: id,
      number: data['number'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'number': number,
    };
  }
}

class UserPreferenceModel {
  final String category;
  final int count;
  const UserPreferenceModel({required this.category, required this.count});

  factory UserPreferenceModel.fromJson(Map<String, dynamic> j) =>
      UserPreferenceModel(
        category: j['category'] as String? ?? '',
        count:    (j['count'] as num?)?.toInt() ?? 0,
      );

  @override
  String toString() => '$category ($count)';
}
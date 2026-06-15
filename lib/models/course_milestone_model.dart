class CourseMilestoneModel {
  final int weekNumber;
  final String title;

  const CourseMilestoneModel({required this.weekNumber, required this.title});

  factory CourseMilestoneModel.fromJson(Map<String, dynamic> json) {
    return CourseMilestoneModel(
      weekNumber: (json['weekNumber'] as num?)?.toInt() ?? 1,
      title: json['title']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'weekNumber': weekNumber, 'title': title};
}

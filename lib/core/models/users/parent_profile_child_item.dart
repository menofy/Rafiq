class ParentProfileChildItem {
  final String childId;
  final String fullName;
  final String dateOfBirth;
  final String gender;

  ParentProfileChildItem({
    required this.childId,
    required this.fullName,
    required this.dateOfBirth,
    required this.gender,
  });

  factory ParentProfileChildItem.fromJson(Map<String, dynamic> json) {
    String parsedGender = 'male';

    final rawGender = json['gender'];

    if (rawGender is String) {
      parsedGender = rawGender.toLowerCase();
    } else if (rawGender is int) {
      parsedGender = rawGender == 2 ? 'female' : 'male';
    }

    return ParentProfileChildItem(
      childId: json['childId']?.toString() ?? json['id']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? json['name']?.toString() ?? '',
      dateOfBirth: json['dateOfBirth']?.toString() ?? '',
      gender: parsedGender,
    );
  }
}

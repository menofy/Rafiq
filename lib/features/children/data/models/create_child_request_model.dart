class CreateChildRequestModel {
  final String fullName;
  final String nationalId;
  final String birthDate;
  final String gender;
  final String diagnosis;

  CreateChildRequestModel({
    required this.fullName,
    required this.nationalId,
    required this.birthDate,
    required this.gender,
    required this.diagnosis,
  });

  Map<String, dynamic> toJson() {
    return {
      "fullName": fullName,
      "nationalId": nationalId,
      "birthDate": birthDate,
      "gender": gender,
      "diagnosis": diagnosis,
    };
  }
}

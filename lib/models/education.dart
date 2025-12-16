class Education {
  final int? id;
  final int userId;
  final String schoolName;
  final String years;
  final String degree;

  Education({
    this.id,
    required this.userId,
    required this.schoolName,
    required this.years,
    required this.degree,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'schoolName': schoolName,
      'years': years,
      'degree': degree,
    };
  }

  factory Education.fromMap(Map<String, dynamic> map) {
    return Education(
      id: map['id'],
      userId: map['userId'],
      schoolName: map['schoolName'],
      years: map['years'],
      degree: map['degree'],
    );
  }
}

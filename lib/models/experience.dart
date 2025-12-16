class Experience {
  final int? id;
  final int userId;
  final String companyName;
  final String years;
  final String description;

  Experience({
    this.id,
    required this.userId,
    required this.companyName,
    required this.years,
    required this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'companyName': companyName,
      'years': years,
      'description': description,
    };
  }

  factory Experience.fromMap(Map<String, dynamic> map) {
    return Experience(
      id: map['id'],
      userId: map['userId'],
      companyName: map['companyName'],
      years: map['years'],
      description: map['description'],
    );
  }
}

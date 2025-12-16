class User {
  final int? id;
  final String name;
  final String email;
  final String dob;
  final String gender;
  final String hobby;
  final String bio;
  final String? photoPath;
  final String password; // Store plain for this simplified local app

  User({
    this.id,
    required this.name,
    required this.email,
    required this.dob,
    required this.gender,
    required this.hobby,
    required this.bio,
    this.photoPath,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'dob': dob,
      'gender': gender,
      'hobby': hobby,
      'bio': bio,
      'photoPath': photoPath,
      'password': password,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      email: map['email'],
      dob: map['dob'],
      gender: map['gender'],
      hobby: map['hobby'],
      bio: map['bio'],
      photoPath: map['photoPath'],
      password: map['password'],
    );
  }
}

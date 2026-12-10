class User {
  final String id;
  final String fullName;
  final String email;
  final String? profileImage;
  final String? phoneNumber;
  final String? about;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    this.profileImage,
    this.phoneNumber,
    this.about,
  });

  User copyWith({
    String? id,
    String? fullName,
    String? email,
    String? profileImage,
    String? phoneNumber,
    String? about,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      profileImage: profileImage ?? this.profileImage,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      about: about ?? this.about,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'profileImage': profileImage,
        'phoneNumber': phoneNumber,
        'about': about,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        fullName: json['fullName'],
        email: json['email'],
        profileImage: json['profileImage'],
        phoneNumber: json['phoneNumber'],
        about: json['about'],
      );
}

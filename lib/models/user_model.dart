class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final String phoneNumber;
  final String address;
  final String photoUrl;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.phoneNumber = '',
    this.address = '',
    this.photoUrl = '',
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      address: map['address'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'address': address,
      'photoUrl': photoUrl,
    };
  }
}

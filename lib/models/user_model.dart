class UserModel {
  final String  uid;
  final String  firstName;
  final String  lastName;
  final String  fullName;
  final String  email;
  final String  phone;
  final String  role;
  final bool    verified;
  final double  rating;
  final int     reviews;
  final int     services;
  final int     completed;
  final double  earned;
  final String  university;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.verified,
    required this.rating,
    required this.reviews,
    required this.services,
    required this.completed,
    required this.earned,
    required this.university,
    this.createdAt,
  });

  bool get isHustler => role == 'hustler';
  bool get isBuyer   => role == 'buyer';
  bool get isAdmin   => role == 'admin';

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty  ? lastName[0]  : '';
    return '$f$l'.toUpperCase();
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid:        map['uid']        as String? ?? '',
      firstName:  map['firstName']  as String? ?? '',
      lastName:   map['lastName']   as String? ?? '',
      fullName:   map['fullName']   as String? ?? '',
      email:      map['email']      as String? ?? '',
      phone:      map['phone']      as String? ?? '',
      role:       map['role']       as String? ?? 'buyer',
      verified:   map['verified']   as bool?   ?? false,
      rating:     (map['rating']    as num?    ?? 0).toDouble(),
      reviews:    map['reviews']    as int?    ?? 0,
      services:   map['services']   as int?    ?? 0,
      completed:  map['completed']  as int?    ?? 0,
      earned:     (map['earned']    as num?    ?? 0).toDouble(),
      university: map['university'] as String? ?? 'Ashesi University',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid':        uid,
      'firstName':  firstName,
      'lastName':   lastName,
      'fullName':   fullName,
      'email':      email,
      'phone':      phone,
      'role':       role,
      'verified':   verified,
      'rating':     rating,
      'reviews':    reviews,
      'services':   services,
      'completed':  completed,
      'earned':     earned,
      'university': university,
    };
  }
}

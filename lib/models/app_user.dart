enum UserRole{admin,teacher,pupil}
enum AccountStatus{active,disabled}

class AppUser {
  final String uid;
  final String displayName;
  final String email;
  final UserRole role;
  final AccountStatus status;
  final String region;

  AppUser({required this.uid, required this.displayName, required this.email, required this.role, required this.status, required this.region});
  bool get isActive => status == AccountStatus.active;

  factory AppUser.fromMap(String uid , Map<String,dynamic> map){
    return AppUser(
      uid: uid,
      displayName: map['displayName'] ?? '',
        email: map['email'] as String? ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.pupil,
      ),
      status: AccountStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AccountStatus.disabled,
      ),
      region: map['region'] ?? '',
    );
}
  AppUser copyWith({
    String? displayName,
    String? region,
    AccountStatus? status,
  }) {
    return AppUser(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      role: role,
      status: status ?? this.status,
      region: region ?? this.region,
    );
  }
  Map<String, dynamic> toProfileUpdate() => {
    'displayName': displayName.trim(),
    'region': region,
  };
}
class AppUser {
  final int id;
  final String name;
  final String identifier;
  final String email;
  final String role;
  final String className;
  final String studyProgram;
  final String faculty;
  final String profilePhotoPath;
  final String profilePhotoBase64;
  final bool isProgramRepresentative;

  const AppUser({
    required this.id,
    required this.name,
    required this.identifier,
    required this.email,
    required this.role,
    this.className = '',
    this.studyProgram = '',
    this.faculty = '',
    this.profilePhotoPath = '',
    this.profilePhotoBase64 = '',
    this.isProgramRepresentative = false,
  });

  bool get isAdmin => role == 'admin';

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
        name: json['name']?.toString() ?? '',
        identifier: json['identifier']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        role: json['role']?.toString() ?? 'user',
        className: json['class_name']?.toString() ?? '',
        studyProgram: json['study_program']?.toString() ?? '',
        faculty: json['faculty']?.toString() ?? '',
        profilePhotoPath: json['profile_photo_path']?.toString() ?? '',
        profilePhotoBase64: json['profile_photo_base64']?.toString() ?? '',
        isProgramRepresentative:
            json['is_program_representative'] == true ||
            json['is_program_representative'] == 1,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'identifier': identifier,
        'email': email,
        'role': role,
        'class_name': className,
        'study_program': studyProgram,
        'faculty': faculty,
        'profile_photo_path': profilePhotoPath,
        'profile_photo_base64': profilePhotoBase64,
        'is_program_representative': isProgramRepresentative,
      };
}

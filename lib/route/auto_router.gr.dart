part of 'auto_router.dart';

class EditProfileRoute extends PageRouteInfo<EditProfileRouteArgs> {
  EditProfileRoute({
    Key? key,
    required String username,
    required String email,
    required String phone,
    required String password,
    List<PageRouteInfo>? children,
  }) : super(
         EditProfileRoute.name,
         args: EditProfileRouteArgs(
           key: key,
           username: username,
           email: email,
           phone: phone,
           password: password,
         ),
         initialChildren: children,
       );

  static const String name = 'EditProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EditProfileRouteArgs>();
      return EditProfilePage(
        key: args.key,
        username: args.username,
        email: args.email,
        phone: args.phone,
        password: args.password,
      );
    },
  );
}

class EditProfileRouteArgs {
  const EditProfileRouteArgs({
    this.key,
    required this.username,
    required this.email,
    required this.phone,
    required this.password,
  });

  final Key? key;

  final String username;

  final String email;

  final String phone;

  final String password;

  @override
  String toString() {
    return 'EditProfileRouteArgs{key: $key, username: $username, email: $email, phone: $phone, password: $password}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EditProfileRouteArgs) return false;
    return key == other.key &&
        username == other.username &&
        email == other.email &&
        phone == other.phone &&
        password == other.password;
  }

  @override
  int get hashCode =>
      key.hashCode ^
      username.hashCode ^
      email.hashCode ^
      phone.hashCode ^
      password.hashCode;
}

class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
    : super(ProfileRoute.name, initialChildren: children);

  static const String name = 'ProfileRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ProfilePage();
    },
  );
}

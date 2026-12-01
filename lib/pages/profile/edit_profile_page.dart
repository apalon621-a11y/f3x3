import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:lessons3month/pages/profile/profile_header.dart';

@RoutePage()
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
    required this.username,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String username;
  final String email;
  final String phone;
  final String password;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final usernameController = TextEditingController(text: widget.username);
  late final emailController = TextEditingController(text: widget.email);
  late final phoneController = TextEditingController(text: widget.phone);
  late final passwordController = TextEditingController(text: widget.password);

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _save() {
    context.maybePop({
      'username': usernameController.text,
      'email': emailController.text,
      'phone': phoneController.text,
      'password': passwordController.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const ProfileHeader(title: 'Edit Profile'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildField('Username', usernameController),
                  _buildField('Email Id', emailController),
                  _buildField('Phone Number', phoneController),
                  _buildField('Password', passwordController, isPassword: true),
                  const SizedBox(height: 20),
                  Center(
                    child: ProfileButton(text: 'Save', onPressed: _save),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    bool isPassword = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileLabel(label),
          TextField(
            controller: controller,
            obscureText: isPassword,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

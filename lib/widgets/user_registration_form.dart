import 'package:flutter/material.dart';

/// A widget that provides a user registration form with validation
/// for name, email, and password fields.
///
/// Includes built-in validators for Gmail and Yahoo emails,
/// and strong password requirements.
class UserRegistrationForm extends StatefulWidget {
  const UserRegistrationForm({super.key});

  // Public forwarders for static validation methods (used in tests)
  static bool isValidEmail(String email) =>
      _UserRegistrationFormState.isValidEmail(email);

  static bool isValidPassword(String? password) =>
      _UserRegistrationFormState.isValidPassword(password);

  @override
  State<UserRegistrationForm> createState() =>
      _UserRegistrationFormState();
}

class _UserRegistrationFormState extends State<UserRegistrationForm> {
  // --- Form Keys & Controllers ---
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // --- UI State ---
  bool _isLoading = false;
  String _message = '';

  // --------------------------------------------------------------------------
  //                             VALIDATION LOGIC
  // --------------------------------------------------------------------------

  /// Validates whether the provided email is a valid Gmail or Yahoo address.
  static bool isValidEmail(String email) {
    final emailPattern = RegExp(
      r"^[\w.!#$%&'*+/=?^_`{|}~-]+@(gmail\.com|yahoo\.com)$",
    );
    return emailPattern.hasMatch(email);
  }

  /// Validates password strength.
  ///
  /// Requirements:
  /// - At least 8 characters
  /// - At least one uppercase, one lowercase, one number, and one special char
  static bool isValidPassword(String? password) {
    if (password == null || password.isEmpty) return false;

    final passwordPattern = RegExp(
      r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[!@#$%^&*~]).{8,}$',
    );
    return passwordPattern.hasMatch(password);
  }

  // --------------------------------------------------------------------------
  //                             FORM SUBMISSION
  // --------------------------------------------------------------------------

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _message = '';
    });

    // Simulate API request delay
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isLoading = false;
      _message = 'Registration successful!';
    });
  }

  // --------------------------------------------------------------------------
  //                                UI BUILD
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTextField(
              controller: _nameController,
              label: 'Full Name',
              validator: _validateName,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _emailController,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _passwordController,
              label: 'Password',
              obscureText: true,
              helperText:
                  'At least 8 characters with numbers and symbols',
              validator: _validatePassword,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _confirmPasswordController,
              label: 'Confirm Password',
              obscureText: true,
              validator: _validateConfirmPassword,
            ),
            const SizedBox(height: 24),

            _buildSubmitButton(),

            if (_message.isNotEmpty) _buildMessageText(),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  //                              FIELD BUILDERS
  // --------------------------------------------------------------------------

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? helperText,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _submitForm,
      child: _isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Register'),
    );
  }

  Widget _buildMessageText() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Text(
        _message,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: _message.contains('successful')
              ? Colors.green
              : Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  //                             VALIDATOR METHODS
  // --------------------------------------------------------------------------

  String? _validateName(String? value) {
    if (value == null || value.isEmpty)
      return 'Please enter your full name';
    if (value.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty)
      return 'Please enter your email';
    if (!isValidEmail(value)) return 'Please enter a valid email';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty)
      return 'Please enter a password';
    if (!isValidPassword(value)) return 'Password is too weak';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // --------------------------------------------------------------------------
  //                                CLEANUP
  // --------------------------------------------------------------------------

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}

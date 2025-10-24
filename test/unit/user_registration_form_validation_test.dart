import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_testing_lab/widgets/user_registration_form.dart';

/// ----------------------------
/// Flutter Unit Testing Example
/// ----------------------------
///
/// This file tests the validation logic from the [UserRegistrationForm] widget.
/// We’re focusing on the two static validator functions:
/// - `isValidEmail()`
/// - `isValidPassword()`
///
/// These tests are examples of **unit tests**, which check if a specific
/// function or logic behaves correctly in isolation (without running the UI).

void main() {
  // 👇 A group allows you to organize related tests under one description.
  group('UserRegistrationForm Validation', () {
    // ------------------------------------------------------
    // EMAIL VALIDATION TESTS
    // ------------------------------------------------------
    group('Email Validation', () {
      // ✅ A list of emails that should pass validation
      final validEmails = [
        'test@gmail.com',
        'john.doe123@gmail.com',
        'test@yahoo.com',
        'jane.smith@yahoo.com',
      ];

      // ❌ A list of emails that should fail validation
      final invalidEmails = [
        'invalid-email', // missing @
        'invalid@', // incomplete domain
        'invalid@.com', // invalid domain part
        'invalid@gmail', // missing .com
        'invalid@gmail.com.', // trailing dot
        'test@example.com', // not gmail or yahoo
        'test@outlook.com', // unsupported domain
        '', // empty string
      ];

      // ------------------------------
      // ✅ Test Case 1: Valid Emails
      // ------------------------------
      test('returns true for valid Gmail and Yahoo emails', () {
        for (final email in validEmails) {
          // expect(actualValue, matcher, reason: optional explanation)
          expect(
            UserRegistrationForm.isValidEmail(email),
            isTrue,
            reason: 'Expected $email to be valid',
          );
        }
      });

      // ------------------------------
      // ❌ Test Case 2: Invalid Emails
      // ------------------------------
      test('returns false for invalid or unsupported emails', () {
        for (final email in invalidEmails) {
          expect(
            UserRegistrationForm.isValidEmail(email),
            isFalse,
            reason: 'Expected $email to be invalid',
          );
        }
      });
    });

    // ------------------------------------------------------
    // PASSWORD VALIDATION TESTS
    // ------------------------------------------------------
    group('Password Validation', () {
      // ✅ Passwords that meet all the rules:
      // - 8+ chars
      // - 1 uppercase
      // - 1 lowercase
      // - 1 digit
      // - 1 special character
      final validPasswords = [
        'Password123!',
        'MyStrongP@ssw0rd',
        'A1b2C3d4!',
      ];

      // ❌ Group of invalid password cases, each with its reason
      final invalidCases = {
        'Too short': ['P@ss12', 'Short!1'],
        'No uppercase': ['password123!', 'p@ssw0rd123!'],
        'No lowercase': ['PASSWORD123!', 'P@SSW0RD123!'],
        'No digit': ['Password!@#', 'P@ssword!'],
        'No special char': ['Password123', 'Pass123Word'],
        'Empty or null': ['', null],
      };

      // ------------------------------
      // ✅ Test Case 3: Valid Passwords
      // ------------------------------
      test('returns true for valid passwords', () {
        for (final password in validPasswords) {
          expect(
            UserRegistrationForm.isValidPassword(password),
            isTrue,
            reason: 'Expected $password to be valid',
          );
        }
      });

      // ------------------------------
      // ❌ Test Case 4: Invalid Passwords
      // ------------------------------
      //
      // Loop through each invalid category (e.g. “Too short”, “No digit”)
      // and create a separate test for each. This makes test output clear
      // about *which rule* failed if something goes wrong.
      invalidCases.forEach((caseName, passwords) {
        test('returns false for $caseName', () {
          for (final password in passwords) {
            expect(
              UserRegistrationForm.isValidPassword(password),
              isFalse,
              reason: 'Expected $password to fail ($caseName)',
            );
          }
        });
      });
    });
  });
}

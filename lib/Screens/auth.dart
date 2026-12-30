import 'package:vellox/widgets/vellox_style.dart';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:vellox/widgets/user_image_picker.dart';

final _firebase = FirebaseAuth.instance;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  var _isLogin = true;
  var _userEmail = '';
  var _userPassword = '';
  var _userName = '';
  File? _selectedImage;
  var _isAuthenticating = false;

  Future<String> _uploadImage(File image) async {
    const cloudName = 'k7hdbmbi';
    const uploadPreset = 'vellox_avatars';

    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', image.path));

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Image upload failed (${response.statusCode}): $body');
    }

    final data = jsonDecode(body) as Map<String, dynamic>;
    return data['secure_url'] as String;
  }

  void _submit() async {
    final isValid = _form.currentState!.validate();
    if (!isValid) {
      return;
    }

    if (!_isLogin && _selectedImage == null) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please pick an image.')));
      return;
    }

    _form.currentState!.save();
    final messenger = ScaffoldMessenger.of(context);

    String? errorMessage;
    try {
      setState(() {
        _isAuthenticating = true;
      });

      if (_isLogin) {
        await _firebase.signInWithEmailAndPassword(
          email: _userEmail,
          password: _userPassword,
        );
        // Debugging statement to check the logged-in user
      } else {
        final imageUrl = await _uploadImage(_selectedImage!);
        final userCredential = await _firebase.createUserWithEmailAndPassword(
          email: _userEmail,
          password: _userPassword,
        );
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
              'username': _userName,
              'email': _userEmail,
              'image_url': imageUrl,
            });
      }
    } on FirebaseAuthException catch (e) {
      errorMessage = e.code == 'email-already-in-use'
          ? 'This email address is already in use.'
          : e.message ?? 'Authentication failed.';
    } catch (e) {
      debugPrint('Auth error: $e');
      errorMessage = e.toString();
    } finally {
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
        });
      }
    }

    if (errorMessage != null && messenger.mounted) {
      messenger.clearSnackBars();
      messenger.showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: night,
      body: Container(
        decoration: horizon,
        alignment: Alignment.center,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                children: [
                  const VelloxMark(),
                  const Text(
                    'Vellox',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white12),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 32,
                          offset: Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _form,
                      child: Column(
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 240),
                            child: Text(
                              _isLogin ? 'Welcome back' : 'Create your account',
                              key: ValueKey(_isLogin),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -.7,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isLogin
                                ? 'Log in to catch up with everyone.'
                                : 'Choose how you’ll appear in the chat.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: muted),
                          ),
                          const SizedBox(height: 20),
                          if (!_isLogin)
                            UserImagePicker(
                              imagePickFn: (pickedImage) {
                                _selectedImage = pickedImage;
                              },
                            ),
                          TextFormField(
                            style: const TextStyle(color: Colors.white),
                            cursorColor: mint,
                            decoration: accountField(
                              'Email Address',
                              Icons.mail_outline,
                            ),
                            keyboardType: TextInputType.emailAddress,
                            textCapitalization: TextCapitalization.none,
                            autocorrect: false,
                            validator: (value) =>
                                value == null ||
                                    value.trim().isEmpty ||
                                    !value.contains('@')
                                ? 'Please enter a valid email address.'
                                : null,
                            onSaved: (value) {
                              _userEmail = value!.trim();
                            },
                          ),
                          if (!_isLogin) const SizedBox(height: 16),
                          if (!_isLogin)
                            TextFormField(
                              style: const TextStyle(color: Colors.white),
                              cursorColor: mint,
                              decoration: accountField(
                                'Username',
                                Icons.alternate_email,
                              ),
                              enableSuggestions: false,
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty ||
                                    value.trim().length < 4) {
                                  return 'Please enter a username with at least 4 characters.';
                                }

                                return null;
                              },
                              onSaved: (value) {
                                _userName = value!;
                              },
                            ),
                          const SizedBox(height: 16),
                          TextFormField(
                            style: const TextStyle(color: Colors.white),
                            cursorColor: mint,
                            decoration: accountField(
                              'Password',
                              Icons.lock_outline,
                            ),
                            obscureText: true,
                            validator: (value) =>
                                value!.isEmpty || value.length < 6
                                ? 'Password must be at least 6 characters long.'
                                : null,
                            onSaved: (value) {
                              _userPassword = value!;
                            },
                          ),
                          const SizedBox(height: 24),
                          if (_isAuthenticating)
                            const CircularProgressIndicator(color: mint),
                          if (!_isAuthenticating)
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: mint,
                                foregroundColor: night,
                                minimumSize: const Size(double.infinity, 54),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              iconAlignment: IconAlignment.end,
                              icon: const Icon(Icons.arrow_forward_rounded),
                              onPressed: _submit,
                              label: Text(_isLogin ? 'Log in' : 'Sign up'),
                            ),
                          if (!_isAuthenticating)
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: lilac,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isLogin = !_isLogin;
                                  _selectedImage = null;
                                });
                              },
                              child: Text(
                                _isLogin
                                    ? 'Don\'t have an account? Sign Up'
                                    : 'Already have an account? Login',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../services/auth_service.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({Key? key}) : super(key: key);

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final GlobalKey<FormState> _formValidateKey = GlobalKey<FormState>();

  String _enteredEmail = '';
  String _enteredPassword = '';
  String _enteredUsername = '';
  bool _isLogin = true;

  bool _isLoadingAuth = false;

  void _submit() async {
    final isValid = _formValidateKey.currentState!.validate();

    if (!isValid) {
      return;
    }

    _formValidateKey.currentState!.save();

    try {
      setState(() {
        _isLoadingAuth = true;
      });

      if (_isLogin) {
        await AuthService.loginUser(_enteredEmail, _enteredPassword);
      } else {
        await AuthService.signupUser(
          _enteredEmail,
          _enteredPassword,
          _enteredUsername,
        );
      }
      setState(() {
        _isLoadingAuth = false;
      });
    } on AuthenticationException catch (error) {
      var errorMessage = 'Authentication failed.';

      if (error.message != null) {
        errorMessage = error.message!;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      setState(() {
        _isLoadingAuth = false;
      });
    } catch (error) {
      print(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formValidateKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            textCapitalization: TextCapitalization.none,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Email Address',
            ),
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty ||
                  !value.contains('@')) {
                return 'Please enter a valid email address.';
              }
              return null;
            },
            onSaved: (value) {
              _enteredEmail = value!;
            },
          ),
          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Password',
            ),
            obscureText: true,
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty ||
                  value.trim().length < 6) {
                return 'Password must be at least 6 characters long.';
              }
              return null;
            },
            onSaved: (value) {
              _enteredPassword = value!;
            },
          ),
          if (!_isLogin)
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Username',
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty ||
                    value.trim().length < 4) {
                  return 'Username must be at least 4 characters long.';
                }
                return null;
              },
              onSaved: (value) {
                _enteredUsername = value!;
              },
            ),
          const SizedBox(height: 16),
          if (_isLoadingAuth) const CircularProgressIndicator(),
          if (!_isLoadingAuth)
            Column(
              children: [
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                  ),
                  child: Text(
                    _isLogin ? 'Login' : 'Signup',
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(
                      () {
                        _isLogin = !_isLogin;
                      },
                    );
                  },
                  child: Text(
                    _isLogin
                        ? 'Create new account'
                        : 'I already have an account',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: AuthService.anonymousLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withOpacity(0.5),
                  ),
                  child: const Text('Anonymous Login'),
                ),
              ],
            )
        ],
      ),
    );
  }
}

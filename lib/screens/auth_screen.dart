import 'package:flutter/material.dart';

import '../widgets/auth_form_widget.dart';
import '../widgets/sized_card.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // image, logo_transparent.png
              Image.asset(
                'assets/images/logo_transparent.png',
                fit: BoxFit.contain,
                width: 200,
              ),

              const SizedCard(
                margin: EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: AuthForm(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
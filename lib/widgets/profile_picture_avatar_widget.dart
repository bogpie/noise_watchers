import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ProfilePictureAvatar extends StatelessWidget {
  const ProfilePictureAvatar({
    super.key,
    required File? pickedImageFile,
  }) : _pickedImageFile = pickedImageFile;

  final File? _pickedImageFile;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: Colors.grey,
          foregroundImage: FirebaseAuth.instance.currentUser?.photoURL != null
              ? NetworkImage(FirebaseAuth.instance.currentUser!.photoURL!)
              : null,
          backgroundImage:
              FirebaseAuth.instance.currentUser?.photoURL == null &&
                      _pickedImageFile != null
                  ? FileImage(_pickedImageFile!)
                  : null,
          child: _pickedImageFile == null
              ? const Icon(
                  Icons.person,
                  size: 40,
                  color: Colors.white,
                )
              : null,
        ),
        if ((_pickedImageFile != null ||
                FirebaseAuth.instance.currentUser?.photoURL != null) &&
            !kIsWeb)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}

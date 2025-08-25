import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'profile_picture_avatar_widget.dart';

class UserImagePicker extends StatefulWidget {
  const UserImagePicker({
    super.key,
    required this.onPickImage,
  });

  @override
  State<UserImagePicker> createState() => _UserImagePickerState();

  final void Function(File pickedImage) onPickImage;
}

class _UserImagePickerState extends State<UserImagePicker> {
  File? _pickedImageFile;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            if (kIsWeb) {
              // Image picker is not supported on web
              return;
            }
            _pickImageFromGallery();
          },
          child: ProfilePictureAvatar(
            pickedImageFile: _pickedImageFile,
          ),
        ),
      ],
    );
  }

  void _pickImageFromGallery() async {
    final XFile? pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
      maxWidth: 150,
    );

    if (pickedImage == null) {
      return;
    }

    setState(
      () {
        _pickedImageFile = File(pickedImage.path);
      },
    );

    widget.onPickImage(_pickedImageFile!);
  }
}

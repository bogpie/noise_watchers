import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:noise_map/widgets/dummy/dummy_widgets.dart';
import 'package:noise_map/widgets/user_image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/filter_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isAnonymous = user?.isAnonymous ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile',
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isAnonymous)
                  const CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(
                      'https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png',
                    ),
                  ),
                if (!isAnonymous)
                  UserImagePicker(
                    onPickImage: (pickedImage) async {
                      final ref =
                          FirebaseStorage.instance.ref().child('user_profile_pictures').child('${user!.uid}.jpg');

                      await ref.putFile(pickedImage);
                      final profilePictureURL = await ref.getDownloadURL();
                      await user.updatePhotoURL(profilePictureURL);
                      await user.reload();

                      setState(() {});
                    },
                  ),
                const SizedBox(height: 16),

                // if is anonymous Anonymous User, else if no Display Name, email up until '@', else Display Name
                Text(
                  isAnonymous
                      ? 'Anonymous User'
                      : user?.displayName?.isEmpty ?? true
                          ? user?.email?.substring(0, user.email?.indexOf('@')) ?? ''
                          : user?.displayName ?? '',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (!isAnonymous)
                  Text(
                    user?.email ?? '',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    Provider.of<FilterProvider>(context, listen: false).resetFilter();

                    FirebaseAuth.instance.signOut();
                  },
                  child: Text(
                    isAnonymous ? 'Exit anonymous mode' : 'Sign Out',
                  ),
                ),
                const DummyColumn(isEnabled: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

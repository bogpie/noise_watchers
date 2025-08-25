import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/filter_provider.dart';

class ForbiddenWidget extends StatelessWidget {
  // add an optional named [message] in the constructor
  const ForbiddenWidget({Key? key, this.message}) : super(key: key);
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              message ?? 'Only logged in users can use this feature.',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          if (message == null)
            ElevatedButton(
              onPressed: () {
                Provider.of<FilterProvider>(context, listen: false)
                    .resetFilter();

                FirebaseAuth.instance.signOut();
              },
              child: const Text('Log in'),
            ),
        ],
      ),
    );
  }
}

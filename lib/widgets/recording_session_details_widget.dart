import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:noise_map/helpers/display_helper.dart';
import 'package:noise_map/helpers/time_extensions.dart';
import 'package:noise_map/models/tag_model.dart';
import 'package:noise_map/widgets/sized_card.dart';
import 'package:url_launcher/url_launcher.dart';

import '../helpers/color_helper.dart';
import '../models/recording_session_model.dart';

class RecordingSessionDetailsWidget extends StatelessWidget {
  const RecordingSessionDetailsWidget({
    super.key,
    required this.context,
    required this.model,
    required this.isWide,
  });

  final BuildContext context;
  final RecordingSessionModel model;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: isWide ? double.infinity : screenHeight(context) * 0.4,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedCard(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(
                    DateFormat("EEE, MMM d, yyyy").format(model.dateTime),
                  ),
                ),
              ),
              SizedCard(
                child: ListTile(
                  leading: const Icon(Icons.access_time),
                  title: Text(
                    DateFormat('hh:mm a').format(model.dateTime),
                  ),
                ),
              ),
              SizedCard(
                child: ListTile(
                  leading: Icon(
                    Icons.volume_down,
                    color: calculateColor(model.overallMean),
                  ),
                  title: Text(
                    'Average: ${model.overallMean.toStringAsFixed(2)} dB',
                  ),
                ),
              ),
              SizedCard(
                child: ListTile(
                  leading: Icon(
                    Icons.volume_up,
                    color: calculateColor(model.overallMax),
                  ),
                  title: Text(
                    'Maximum: ${model.overallMax.toStringAsFixed(2)} dB',
                  ),
                ),
              ),
              if (model.tag != null && model.tag != '')
                SizedCard(
                  child: ListTile(
                    leading: Icon(
                      getIconData(model.tag!),
                    ),
                    title: RichText(
                      text: TextSpan(
                        style: DefaultTextStyle.of(context).style.copyWith(
                              fontSize: 16,
                            ),
                        children: <TextSpan>[
                          const TextSpan(text: 'Tag: '),
                          TextSpan(
                            text: model.tag!.toUpperCamelCase(),
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              SizedCard(
                child: ListTile(
                  leading: const Icon(Icons.map),
                  title: const Text('Open in Maps'),
                  onTap: () async {
                    final String urlString =
                        'https://www.google.com/maps/search/?api=1&query='
                        '${model.latitude},${model.longitude}';

                    final Uri url = Uri.parse(urlString);

                    try {
                      await launchUrl(url,
                          mode: LaunchMode.externalApplication);
                    } catch (e) {
                      try {
                        await launchUrl(url, mode: LaunchMode.platformDefault);
                      } catch (e) {
                        try {
                          await launchUrl(url, mode: LaunchMode.inAppWebView);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Could not open maps ${e.toString()}'),
                            ),
                          );
                        }
                      }
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

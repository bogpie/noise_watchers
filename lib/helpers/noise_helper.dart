import 'dart:math';

import 'package:flutter/material.dart';
import 'package:modal_side_sheet/modal_side_sheet.dart';
import 'package:noise_map/models/recording_session_model.dart';

import '../widgets/recording_session_details_widget.dart';
import 'display_helper.dart';

double calculateMeanBetweenSessions(List<double> noiseReadings) {
  if (noiseReadings.isEmpty) {
    return 0.0;
  }

  double sum = noiseReadings.reduce((a, b) => a + b);
  return sum / noiseReadings.length;
}

double calculateMaxBetweenSessions(List<double> noiseReadings) {
  if (noiseReadings.isEmpty) {
    return 0.0;
  }
  return noiseReadings.reduce(max);
}

void showRecordingSessionDetails(RecordingSessionModel model, BuildContext context) {
  if (!isLandscape(context)) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return RecordingSessionDetailsWidget(
          context: context,
          model: model,
          isWide: !isLandscape(context),
        );
      },
    );
  } else {
    showModalSideSheet(
      barrierDismissible: true,
      context: context,

      // not exactly half so that the centered marker is visible
      width: screenWidth(context) * 0.4,

      body: RecordingSessionDetailsWidget(
        context: context,
        model: model,
        isWide: isLandscape(context),
      ),
    );
  }
}

// Square root of (sum of the squares of the differences between the values and the mean, divided by the number of values)
double calculateStandardDeviationBetweenSessions(List<double> values, double mean) {
  if (values.isEmpty) return 0.0;

  double sumOfSquares = 0;
  for (double value in values) {
    sumOfSquares += pow(value - mean, 2);
  }

  double dividedSumOfSquares = sumOfSquares / values.length;

  if (dividedSumOfSquares < 0) {
    print('Negative standard deviation: $dividedSumOfSquares');
    return 0.0;
  }

  double stdDev = sqrt(dividedSumOfSquares);

  return stdDev;
}

double calculateZScore(double value, List<double> values) {
  values.add(value);

  // print('Values: $values');
  double mean = calculateMeanBetweenSessions(values);
  double stdDev = calculateStandardDeviationBetweenSessions(values, mean);

  print('Mean of nearby sessions, including this one: $mean, StdDev: $stdDev');

  if (stdDev == 0) return 0.0; // To avoid division by zero
  return (value - mean) / stdDev;
}

class ExerciseAccuracyHelper {
  static double getNormalizedAccuracy(double rawAccuracy) {
    return (rawAccuracy <= 1 ? rawAccuracy * 100 : rawAccuracy)
        .clamp(0.0, 100.0)
        .toDouble();
  }
}

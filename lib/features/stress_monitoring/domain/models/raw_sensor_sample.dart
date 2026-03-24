class RawSensorSample {
  const RawSensorSample({
    required this.heartRate,
    required this.rmssd,
    required this.motionLevel,
    required this.isBreathing,
  });

  final int heartRate;
  final double rmssd;
  final double motionLevel;
  final bool isBreathing;
}
// heartRate = pulsul
// rmssd = indicator HRV
// motionLevel = cât de mult se mișcă utilizatorul
// isBreathing = dacă utilizatorul este într-o sesiune ghidată de respirație
// controllerul primește un RawSensorSample, apoi îl trimite la motorul de analiză a stresului.
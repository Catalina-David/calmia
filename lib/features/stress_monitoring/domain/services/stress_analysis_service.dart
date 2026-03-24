import 'dart:math';

import 'package:calmia_app/features/stress_monitoring/domain/models/raw_sensor_sample.dart';
import 'package:calmia_app/features/stress_monitoring/domain/models/stress_assessment.dart';
import 'package:calmia_app/features/stress_monitoring/domain/models/stress_band.dart';

class StressAnalysisService {
//CLASA RESPONSABILA  DE EVALUAREA NIVELULUI DE STRES
  const StressAnalysisService();
  StressAssessment assess({
    required RawSensorSample sample,
    //un eșantion curent de date
    required double baselineHeartRate,
    required double baselineRmssd,
    //valorile normale ale utilizatorului
    required double previousScore,
    required int sustainedStressWindows,
    //cât timp stresul a rămas ridicat,De câte ferestre succesive s-a menținut stresul ridicat.
  }) {
    final heartDelta = sample.heartRate - baselineHeartRate;
    //Diferența dintre pulsul actual și pulsul normal.
    final rmssdDrop = baselineRmssd - sample.rmssd;
    //Diferența dintre RMSSD de bază și RMSSD actual. 



    final heartComponent = ((heartDelta + 3) / 18).clamp(0.0, 1.0) * 100;
    //Această linie transformă diferența de puls într-un scor de la 0 la 100.
    //Se adaugă 3 ca să existe o mică toleranță.
    //Adică algoritmul nu reacționează imediat agresiv la orice mică fluctuație.
    //cu clamp() Se limitează valoarea între 0 și 1.
    // dupa *100 Transformă proporția într-un procent/scor pe 100.



    final hrvComponent =
        (rmssdDrop / max(12.0, baselineRmssd * 0.42)).clamp(0.0, 1.0) * 100;
    //Aceasta este partea care transformă scăderea RMSSD într-un scor 0..100.

  
    final persistenceComponent =
        ((sustainedStressWindows * 16) + max(0.0, previousScore - 38) * 0.55)
            .clamp(0.0, 100.0);

    //Dacă stresul a fost ridicat în mai multe ferestre succesive, contribuția crește.
   
   
   
    var score =
        (heartComponent * 0.45) +
        (hrvComponent * 0.35) +
        (persistenceComponent * 0.20);
//Aici se combină cele 3 componente într-un singur scor. Greutățile sunt:45% puls
//35% HRV
//20% persistență

    final motionPenalty = (sample.motionLevel * 18).clamp(0.0, 18.0);
    score -= motionPenalty;
  //Aici se scade din scor atunci când utilizatorul se mișcă.

    if (sample.isBreathing) {
      score -= 10;
    }
    //Dacă utilizatorul face o sesiune ghidată de respirație, scorul este redus cu 10.

    score = (previousScore * 0.62) + (score.clamp(0.0, 100.0) * 0.38);
    score = score.clamp(0.0, 100.0);

    //
    final band = switch (score.round()) {
      <= 30 => StressBand.calm,
      <= 60 => StressBand.moderate,
      _ => StressBand.high,
    };

    final reasons = <String>[];
    if (heartDelta >= 6) {
      reasons.add('puls over baseline');
    }
    if (rmssdDrop >= max(5.0, baselineRmssd * 0.12)) {
      reasons.add('HRV under baseline');
    }
    if (sample.motionLevel >= 0.62) {
      reasons.add('movement high, score corrected');
    }
    if (sample.isBreathing) {
      reasons.add('guided breathng active');
    }
    if (reasons.isEmpty) {
      reasons.add('signals close to baseline');
    }
    var confidence =
        0.58 +
        min(0.16, heartDelta.abs() / 40) +
        min(0.16, rmssdDrop.abs() / max(18.0, baselineRmssd)) +
        min(0.10, sustainedStressWindows / 12);
    confidence -= sample.motionLevel * 0.12;
    if (sample.isBreathing) {
      confidence += 0.05;
    }

    return StressAssessment(
      score: score,
      band: band,
      confidence: confidence.clamp(0.35, 0.98),
      explanation: reasons.join(' • '),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_tiergarto/core/map_hotspots.dart';
import 'package:flutter_application_tiergarto/feature_animals/animal.dart';

void main() {
  group('Kartenhotspots', () {
    test('alle 29 Gehege sind vorhanden', () {
      expect(kHotspots.map((h) => h.enclosureNr).toSet(), {
        for (var i = 1; i <= 29; i++) i,
      });
    });

    // Punkte (in Bildpixeln von map_raw.png) mitten in beschrifteten Gehegen
    const samples = {
      1: Offset(420, 700),
      2: Offset(614, 660),
      3: Offset(767, 737),
      4: Offset(840, 775),
      7: Offset(688, 952),
      12: Offset(713, 1290),
      17: Offset(883, 1585),
      23: Offset(451, 1598),
      25: Offset(359, 1145),
      26: Offset(318, 1052),
      // neu
      28: Offset(759, 860),
      29: Offset(362, 1190),
    };

    samples.forEach((nr, point) {
      test('Tipp auf Gehege $nr wird erkannt', () {
        expect(findEnclosureByImagePoint(point), nr);
      });
    });

    test('Ecke, die früher zu 4 gehörte, ist jetzt Gehege 28', () {
      expect(findEnclosureByImagePoint(const Offset(740, 860)), 28);
      expect(findEnclosureByImagePoint(const Offset(790, 880)), 28);
      // etwas weiter oben rechts bleibt es Gehege 4
      expect(findEnclosureByImagePoint(const Offset(860, 800)), 4);
    });

    test('Gehege 25 rund um die Aussparung 29', () {
      expect(findEnclosureByImagePoint(const Offset(330, 1220)), 25);
      expect(findEnclosureByImagePoint(const Offset(420, 1190)), 25);
      expect(findEnclosureByImagePoint(const Offset(340, 1192)), 29);
    });

    test('Tipp außerhalb der Gehege liefert null', () {
      expect(findEnclosureByImagePoint(const Offset(180, 390)), isNull);
    });
  });

  group('Animal', () {
    test('parseEnclosureNr akzeptiert Zahl und Text', () {
      expect(parseEnclosureNr(3), 3);
      expect(parseEnclosureNr(3.0), 3);
      expect(parseEnclosureNr(' 12 '), 12);
      expect(parseEnclosureNr('abc'), isNull);
      expect(parseEnclosureNr(null), isNull);
    });

    test('Suche filtert nach Name, Info und Gehege', () {
      const animal = Animal(
        id: 'x',
        name: 'Erdmännchen',
        info: 'Frisst gern Insekten',
        enclosureNr: 14,
      );
      expect(animal.matches(''), isTrue);
      expect(animal.matches('erdm'), isTrue);
      expect(animal.matches('INSEKT'), isTrue);
      expect(animal.matches('14'), isTrue);
      expect(animal.matches('Löwe'), isFalse);
    });
  });
}

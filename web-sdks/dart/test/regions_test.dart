import 'package:flutter_test/flutter_test.dart';
import 'package:groupvan/groupvan.dart';

void main() {
  group('Vehicle.engineRegions', () {
    test('parses engine_regions from the engines endpoint', () {
      final vehicle = Vehicle.fromJson({
        'vehicle_id': 'a1b2c3d4e5f60718',
        'year': 2015,
        'make': 'Volkswagen',
        'model': 'Jetta',
        'engine': '1.8L L4 Turbocharged',
        'engine_regions': ['US', 'CA'],
      });

      expect(vehicle.engineRegions, [CountryCode.us, CountryCode.ca]);
      expect(vehicle.toJson()['engine_regions'], ['US', 'CA']);
    });

    test('is empty for the "No engine" row', () {
      final vehicle = Vehicle.fromJson({
        'vehicle_id': 'a1b2c3d4e5f60718',
        'year': 2015,
        'make': 'Volkswagen',
        'model': 'Jetta',
        'engine': 'No engine',
        'engine_regions': [],
      });

      expect(vehicle.engineRegions, isEmpty);
    });

    test('is null when the response has no engine_regions', () {
      final vehicle = Vehicle.fromJson({
        'vehicle_id': 'a1b2c3d4e5f60718',
        'year': 2015,
        'make': 'Volkswagen',
        'model': 'Jetta',
      });

      expect(vehicle.engineRegions, isNull);
      expect(vehicle.toJson().containsKey('engine_regions'), isFalse);
    });
  });
  group('CountryCode.parseRegions', () {
    test('parses API codes and catalog region ids', () {
      expect(CountryCode.parseRegions(['US', 'MX']), [
        CountryCode.us,
        CountryCode.mx,
      ]);
      expect(CountryCode.parseRegions('1^2'), [CountryCode.us, CountryCode.ca]);
    });

    test('skips unknown values and handles null', () {
      expect(CountryCode.parseRegions(['US', 'XX']), [CountryCode.us]);
      expect(CountryCode.parseRegions('1^9'), [CountryCode.us]);
      expect(CountryCode.parseRegions(null), isEmpty);
    });
  });

  test('VehicleFilterOption parses filter regions', () {
    final option = VehicleFilterOption.fromJson({
      'make_id': 54,
      'make_name': 'Volkswagen',
      'make_regions': ['US', 'CA'],
    }, 'make');

    expect(option.regions, [CountryCode.us, CountryCode.ca]);
  });

  test('BuyersGuideModel parses and writes back region id strings', () {
    final json = {
      'model_id': 812,
      'model_name': 'Jetta',
      'model_regions': '1^3',
    };
    final model = BuyersGuideModel.fromJson(json);

    expect(model.regions, [CountryCode.us, CountryCode.mx]);
    expect(model.toJson(), json);
  });
}

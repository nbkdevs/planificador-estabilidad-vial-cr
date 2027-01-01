import 'package:flutter_test/flutter_test.dart';
import 'package:estabilidad_vial_lab_cr/main.dart';

void main() {
  test('Calcula estabilidad liofilizado -20 C', () {
    final r = calcularEstabilidad(perfil: 'Liofilizado -20 °C', ciclos: 0, diasTranscurridos: 10, proteccionLuz: true);
    expect(r.diasEstimados, 730);
    expect(r.estado, 'Óptimo');
  });
}

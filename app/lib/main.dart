import 'package:flutter/material.dart';

void main() => runApp(const EstabilidadVialApp());

class EstabilidadVialApp extends StatelessWidget {
  const EstabilidadVialApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Planificador de Estabilidad de Viales',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF58220), brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const EstabilidadHome(),
    );
  }
}

class ResultadoEstabilidad {
  final int diasEstimados;
  final int diasRestantes;
  final String estado;
  final String riesgoCiclos;
  const ResultadoEstabilidad(this.diasEstimados, this.diasRestantes, this.estado, this.riesgoCiclos);
}

ResultadoEstabilidad calcularEstabilidad({
  required String perfil,
  required int ciclos,
  required int diasTranscurridos,
  required bool proteccionLuz,
}) {
  const bases = {
    'Liofilizado -20 °C': 730,
    'Liofilizado 2–8 °C': 180,
    'Liofilizado 20–25 °C': 30,
    'Alícuotas solución -20 °C': 90,
    'Solución 2–8 °C': 28,
    'Solución 20–25 °C': 2,
  };
  final base = bases[perfil] ?? 180;
  final pen = (1.0 - ciclos * 0.12).clamp(0.25, 1.0);
  final luz = proteccionLuz ? 1.0 : 0.75;
  final est = (base * pen * luz).round().clamp(1, 2000);
  final rest = est - diasTranscurridos;
  final estado = (rest <= 0 || ciclos >= 5)
      ? 'Revisar / Reemplazar'
      : (rest <= (est * 0.2).round().clamp(3, 30) || ciclos >= 3)
          ? 'Precaución'
          : 'Óptimo';
  final riesgo = ciclos >= 4 ? 'Alto (dividir en alícuotas)' : (ciclos >= 2 ? 'Moderado' : 'Bajo');
  return ResultadoEstabilidad(est, rest, estado, riesgo);
}

class EstabilidadHome extends StatefulWidget {
  const EstabilidadHome({super.key});
  @override
  State<EstabilidadHome> createState() => _EstabilidadHomeState();
}

class _EstabilidadHomeState extends State<EstabilidadHome> {
  String _perfil = 'Liofilizado 2–8 °C';
  int _ciclos = 0;
  int _dias = 7;
  bool _luz = true;

  @override
  Widget build(BuildContext context) {
    final r = calcularEstabilidad(perfil: _perfil, ciclos: _ciclos, diasTranscurridos: _dias, proteccionLuz: _luz);
    return Scaffold(
      appBar: AppBar(title: const Text('Estabilidad de Viales')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _perfil,
            decoration: const InputDecoration(labelText: 'Condición de almacenamiento', border: OutlineInputBorder()),
            items: const [
              'Liofilizado -20 °C', 'Liofilizado 2–8 °C', 'Liofilizado 20–25 °C',
              'Alícuotas solución -20 °C', 'Solución 2–8 °C', 'Solución 20–25 °C',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _perfil = v ?? _perfil),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: Text('Ciclos congelación-descongelación: $_ciclos')),
            IconButton(onPressed: _ciclos > 0 ? () => setState(() => _ciclos--) : null, icon: const Icon(Icons.remove)),
            IconButton(onPressed: _ciclos < 15 ? () => setState(() => _ciclos++) : null, icon: const Icon(Icons.add)),
          ]),
          Slider(
            value: _dias.toDouble(),
            min: 0,
            max: 365,
            divisions: 73,
            label: '$_dias días',
            onChanged: (v) => setState(() => _dias = v.round()),
          ),
          Text('Días transcurridos: $_dias'),
          SwitchListTile(
            title: const Text('Protección de luz UV y desecante'),
            value: _luz,
            onChanged: (v) => setState(() => _luz = v),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Estado: ${r.estado}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text('Ventana estimada: ${r.diasEstimados} días'),
                Text('Días restantes: ${r.diasRestantes} días'),
                Text('Riesgo por ciclos: ${r.riesgoCiclos}'),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Solo para uso en laboratorio e investigación. No es consejo médico.',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

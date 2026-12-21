import 'package:flutter/material.dart';
import 'package:mon_appli_horaire/repositories/cours_repository.dart';
import 'package:mon_appli_horaire/viewmodels/horaire_viewmodel.dart';
import 'package:mon_appli_horaire/views/horaire_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // On charge les cours enregistrés avant d'afficher le premier écran.
  final viewModel = HoraireViewModel(CoursRepository());
  await viewModel.charger();

  runApp(MonAppli(viewModel: viewModel));
}

class MonAppli extends StatelessWidget {
  const MonAppli({super.key, required this.viewModel});

  final HoraireViewModel viewModel;

  static const Color _couleurPrincipale = Color(0xFF4F46E5);

  ThemeData _theme(Brightness luminosite) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _couleurPrincipale,
        brightness: luminosite,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Horaire des cours',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: HorairePage(viewModel: viewModel),
    );
  }
}

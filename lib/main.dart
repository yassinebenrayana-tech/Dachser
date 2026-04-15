import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'data/services/api_service.dart';
import 'data/repositories/dossier_repository.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/dossier/dossier_bloc.dart';
import 'presentation/blocs/dossier/dossier_event.dart';
import 'presentation/screens/login/login_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/detail/dossier_detail_screen.dart';
import 'presentation/screens/create_edit/create_edit_dossier_screen.dart';
import 'presentation/screens/alertes/alertes_screen.dart';

void main() {
  runApp(const DachserCoordApp());
}

class DachserCoordApp extends StatelessWidget {
  const DachserCoordApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();
    final dossierRepository = DossierRepository(apiService);

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(apiService),
        ),
        BlocProvider<DossierBloc>(
          create: (context) => DossierBloc(dossierRepository)..add(LoadDossiers()),
        ),
      ],
      child: MaterialApp(
        title: 'DACHSER Coordination',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomeScreen(),
          '/alertes': (context) => const AlertesScreen(),
          '/create-dossier': (context) => const CreateEditDossierScreen(),
          '/edit-dossier/:id': (context) {
            final id = ModalRoute.of(context)?.settings.arguments as String?;
            return CreateEditDossierScreen(dossierId: id);
          },
        },
        onGenerateRoute: (settings) {
          final uri = Uri.parse(settings.name ?? '');
          
          if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'dossier') {
            final id = uri.pathSegments[1];
            return MaterialPageRoute(
              builder: (context) => DossierDetailScreen(dossierId: id),
            );
          }
          
          if (uri.pathSegments.length == 2 && uri.pathSegments[0] == 'edit-dossier') {
            final id = uri.pathSegments[1];
            return MaterialPageRoute(
              builder: (context) => CreateEditDossierScreen(dossierId: id),
            );
          }

          return null;
        },
      ),
    );
  }
}

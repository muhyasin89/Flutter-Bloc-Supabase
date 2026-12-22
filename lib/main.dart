import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:pacak/router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'injection_container.dart' as di;

String? _optionalEnv(String key) {
  final value = dotenv.maybeGet(key)?.trim();
  return (value == null || value.isEmpty) ? null : value;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.get('PUBLIC_SUPABASE_URL'),
    publishableKey: dotenv.get('PUBLIC_SUPABASE_ANON_KEY'),
  );

  await GoogleSignIn.instance.initialize(
    clientId: _optionalEnv('GOOGLE_IOS_CLIENT_ID'),
    serverClientId: _optionalEnv('GOOGLE_WEB_CLIENT_ID'),
  );

  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di.sl<AuthBloc>(),
      child: Builder(
        builder: (context) {
          final authBloc = context.read<AuthBloc>();
          final appRouter = AppRouter(authBloc: authBloc);

          return MaterialApp.router(
            title: 'Auth Clean App',
            routerConfig: appRouter.router,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

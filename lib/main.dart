/**
 * Created by TARUN PAL
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'services/api_service.dart';
import 'services/search_history_service.dart';
import 'database/database_helper.dart';
import 'repositories/movie_repository.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/search_viewmodel.dart';
import 'viewmodels/saved_movies_viewmodel.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/saved_movies_screen.dart';
import 'utils/app_router.dart';
import 'utils/api_logger.dart';
import 'screens/movie_details_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final searchHistoryService = await SearchHistoryService.create();
  runApp(MyApp(searchHistoryService: searchHistoryService));
}

class MyApp extends StatelessWidget {
  final SearchHistoryService searchHistoryService;

  const MyApp({super.key, required this.searchHistoryService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SearchHistoryService>.value(value: searchHistoryService),
        Provider<MovieRepository>(
          create: (_) {
            final dio = Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 40),
                receiveTimeout: const Duration(seconds: 40),
                sendTimeout: const Duration(seconds: 40),
              ),
            );
            dio.interceptors.add(ApiLogger());
            final apiService = ApiService(dio);
            final databaseHelper = DatabaseHelper.instance;
            final connectivity = Connectivity();
            return MovieRepository(
              apiService: apiService,
              databaseHelper: databaseHelper,
              connectivity: connectivity,
            );
          },
          dispose: (_, repository) => repository.dispose(),
        ),
        ChangeNotifierProvider(
          create: (context) => HomeViewModel(context.read<MovieRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => SearchViewModel(
            context.read<MovieRepository>(),
            context.read<SearchHistoryService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              SavedMoviesViewModel(context.read<MovieRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Movies App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const MainScreen(),
        onGenerateRoute: (settings) {
          if (settings.name?.startsWith('${AppRouter.deepLinkScheme}://') ==
              true) {
            final movieId = AppRouter.parseDeepLink(settings.name);
            if (movieId != null) {
              return MaterialPageRoute(
                builder: (context) => MovieDetailsScreen(movieId: movieId),
                settings: settings,
              );
            }
          }
          return null;
        },
        onUnknownRoute: (settings) {
          return MaterialPageRoute(builder: (context) => const MainScreen());
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const SearchScreen(),
    const SavedMoviesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
        ],
      ),
    );
  }
}

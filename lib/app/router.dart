import 'package:go_router/go_router.dart';

import '../presentation/analysis/analysis_screens.dart';
import '../presentation/calibration/calibration_screen.dart';
import '../presentation/camera/camera_screen.dart';
import '../presentation/dashboard/dashboard_screen.dart';
import '../presentation/health/system_health_screen.dart';
import '../presentation/layout/sensor_layout_screen.dart';
import '../presentation/more/more_screens.dart';
import '../presentation/more/settings_screen.dart';
import '../presentation/hardware/hardware_screen.dart';
import '../presentation/mounting/mounting_guide_screen.dart';
import '../presentation/onboarding/onboarding_screen.dart';
import '../presentation/radar/radar_screen.dart';
import '../presentation/reports/reports_screen.dart';
import '../presentation/shell/app_shell.dart';
import '../presentation/simulation/simulation_screen.dart';
import '../presentation/tests/statistics_screen.dart';
import '../presentation/tests/test_center_screen.dart';
import '../presentation/vehicles/vehicles_screen.dart';

/// Uygulamanın yönlendirme tablosu. [initialLocation] testlerde açılış
/// ekranını atlamak için değiştirilebilir.
GoRouter createRouter({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/radar', builder: (_, _) => const RadarScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/simulation',
              builder: (_, _) => const SimulationScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/vehicles',
              builder: (_, _) => const VehiclesScreen(),
              routes: [
                GoRoute(
                  path: 'edit/:id',
                  builder: (_, state) => VehicleEditorScreen(
                    profileId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/more',
              builder: (_, _) => const MoreScreen(),
              routes: [
                GoRoute(
                  path: 'sensors',
                  builder: (_, _) => const SensorCenterScreen(),
                ),
                GoRoute(
                  path: 'camera',
                  builder: (_, _) => const CameraScreen(),
                ),
                GoRoute(
                  path: 'fusion',
                  builder: (_, _) => const FusionScreen(),
                ),
                GoRoute(
                  path: 'tracking',
                  builder: (_, _) => const TrackingScreen(),
                ),
                GoRoute(
                  path: 'risk',
                  builder: (_, _) => const RiskAnalysisScreen(),
                ),
                GoRoute(
                  path: 'reports',
                  builder: (_, _) => const ReportsScreen(),
                ),
                GoRoute(
                  path: 'calibration',
                  builder: (_, _) => const CalibrationScreen(),
                ),
                GoRoute(
                  path: 'hardware',
                  builder: (_, _) => const HardwareScreen(),
                ),
                GoRoute(
                  path: 'mounting',
                  builder: (_, _) => const MountingGuideScreen(),
                ),
                GoRoute(
                  path: 'layout',
                  builder: (_, _) => const SensorLayoutScreen(),
                ),
                GoRoute(
                  path: 'tests',
                  builder: (_, _) => const TestCenterScreen(),
                ),
                GoRoute(
                  path: 'statistics',
                  builder: (_, _) => const StatisticsScreen(),
                ),
                GoRoute(
                  path: 'health',
                  builder: (_, _) => const SystemHealthScreen(),
                ),
                GoRoute(
                  path: 'alerts',
                  builder: (_, _) => const AlertHistoryScreen(),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (_, _) => const SettingsScreen(),
                ),
                GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

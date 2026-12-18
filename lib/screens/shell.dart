import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';
import 'community.dart';
import 'diet.dart';
import 'home.dart';
import 'profile.dart';
import 'schedule.dart';
import 'shop.dart';

/// The six main tabs. A tab is built when it is opened for the first time and then kept.
class Shell extends StatefulWidget {
  const Shell({super.key});

  static const home = 0, diet = 1, schedule = 4;
  static final tab = ValueNotifier(home);

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _screens = [HomeTab(), DietTab(), ShopTab(), CommunityTab(), ScheduleTab(), ProfileTab()];
  final _opened = <int>{};

  @override
  void initState() {
    super.initState();
    Shell.tab.value = Shell.home;
    Shell.tab.addListener(_changed);
  }

  @override
  void dispose() {
    Shell.tab.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final at = Shell.tab.value;
    _opened.add(at);
    return PopScope(
      canPop: at == Shell.home,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : Shell.tab.value = Shell.home,
      child: Scaffold(
        body: IndexedStack(
          index: at,
          children: [for (final (i, screen) in _screens.indexed) _opened.contains(i) ? screen : const SizedBox.shrink()],
        ),
        bottomNavigationBar: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.15, // Six labels have to fit next to each other.
          child: NavigationBar(
            selectedIndex: at,
            onDestinationSelected: (i) => Shell.tab.value = i,
            destinations: [
              NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: t.tabHome),
              NavigationDestination(
                icon: const Icon(Icons.restaurant_outlined),
                selectedIcon: const Icon(Icons.restaurant),
                label: t.tabDiet,
              ),
              NavigationDestination(
                icon: const Icon(Icons.shopping_bag_outlined),
                selectedIcon: const Icon(Icons.shopping_bag),
                label: t.tabShop,
              ),
              NavigationDestination(icon: const Icon(Icons.forum_outlined), selectedIcon: const Icon(Icons.forum), label: t.tabCommunity),
              NavigationDestination(
                icon: const Icon(Icons.calendar_month_outlined),
                selectedIcon: const Icon(Icons.calendar_month),
                label: t.tabSchedule,
              ),
              NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: t.tabProfile),
            ],
          ),
        ),
      ),
    );
  }
}

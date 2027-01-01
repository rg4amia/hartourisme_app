import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../l10n/app_localizations.dart';
import '../auth/presentation/profile_tab.dart';
import '../booking/presentation/booking_controllers.dart';
import '../booking/presentation/booking_lists.dart';
import '../listings/presentation/explore_tab.dart';
import '../messaging/presentation/messages_tab.dart';
import '../messaging/presentation/messaging_controllers.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            const ExploreTab(),
            const TripsTab(),
            const MessagesTab(),
            const ProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) {
          setState(() => _tab = index);
          if (index == 1) Get.find<TripsController>().show();
          if (index == 2) Get.find<ConversationListController>().show();
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.search),
            label: l10n.tabExplore,
          ),
          NavigationDestination(
            icon: const Icon(Icons.luggage_outlined),
            label: l10n.tabTrips,
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            label: l10n.tabMessages,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: l10n.tabProfile,
          ),
        ],
      ),
    );
  }
}

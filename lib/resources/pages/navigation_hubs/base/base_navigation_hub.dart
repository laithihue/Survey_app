import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import '../../../widgets/survey/plan_detail/new_collection_widget.dart';
import '/resources/pages/navigation_hubs/base/tabs/home_tab_widget.dart';
import 'tabs/map_tab_widget.dart';
import '/resources/pages/navigation_hubs/base/tabs/notification_tab_widget.dart';
import '/resources/pages/navigation_hubs/base/tabs/profile_tab_widget.dart';

class BaseNavigationHub extends NyStatefulWidget with BottomNavPageControls {
  static RouteView path = ("/base", (_) => BaseNavigationHub());

  BaseNavigationHub({super.key})
    : super(
        child: () => _BaseNavigationHubState(),
        stateName: path.stateName(),
      );

  /// State actions
  static NavigationHubStateActions stateActions = NavigationHubStateActions(
    path.stateName(),
  );
}

class _BaseNavigationHubState extends NavigationHub<BaseNavigationHub> {
  //int currentIndex = 0;
  /// Layout builder
  @override
  NavigationHubLayout? layout(BuildContext context) =>
      NavigationHubLayout.bottomNav(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        elevation: 8.0,
        iconSize: 24.0,
        selectedFontSize: 14.0,
        unselectedFontSize: 12.0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      );

  /// Should the state be maintained
  @override
  bool get maintainState => true;

  /// The initial index
  @override
  int get initialIndex => 0;

  _BaseNavigationHubState()
    : super(
        () => {
          0: NavigationTab.tab(
            title: "Home",
            page: HomeTab(),
            icon: Icon(Icons.home),
          ),
          1: NavigationTab.tab(
            title: "Map",
            page: MapTab(),
            icon: Icon(Icons.map),
          ),

          2: NavigationTab.tab(
            title: "Notification",
            page: NotificationTab(),
            icon: Icon(Icons.notifications),
          ),
          3: NavigationTab.tab(
            title: "Profile",
            page: ProfileTab(),
            icon: Icon(Icons.person),
          ),
        },
      );

  /// Handle the tap event
  @override
  onTap(int index) {
    super.onTap(index);
  }
}

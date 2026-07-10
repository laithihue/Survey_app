import '/resources/pages/survey/survey_detail_page.dart';
import '/resources/pages/survey/survey_list_page.dart';
import '../resources/pages/navigation_hubs/base/tabs/notification_tab_widget.dart';
import '/resources/pages/profile/change_password_page.dart';
import '../resources/pages/navigation_hubs/base/tabs/profile_tab_widget.dart';
import '../resources/pages/survey/form_page.dart';
import '/resources/pages/investigation/plan_detail_page.dart';
import '../resources/pages/navigation_hubs/base/base_navigation_hub.dart';
import '../resources/pages/navigation_hubs/base/tabs/home_tab_widget.dart';
import '../resources/pages/profile/update_profile_page.dart';
import '/resources/pages/auth/login_page.dart';
import '/resources/pages/not_found_page.dart';
import '/resources/pages/home_page.dart';
import 'package:nylo_framework/nylo_framework.dart';

/* App Router
|--------------------------------------------------------------------------
| * [Tip] Create pages faster 🚀
| Terminal: "metro make:page profile_page"

| Learn more https://nylo.dev/docs/7.x/router
|-------------------------------------------------------------------------- */

appRouter() => nyRoutes((router) {
  router.add(HomePage.path);

  router.add(NotFoundPage.path).unknownRoute();
  router.add(LoginPage.path).initialRoute();
  router.add(BaseNavigationHub.path).authenticatedRoute();
  router.add(HomeTab.path);
  router.add(PlanDetailPage.path);
  router.add(FormPage.path);
  router.add(ProfileTab.path);
  router.add(UpdateProfilePage.path);
  router.add(ChangePasswordPage.path);
  router.add(NotificationTab.path);
  router.add(SurveyListPage.path);
  router.add(SurveyDetailPage.path);
});

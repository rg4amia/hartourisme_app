import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/media/motion_source.dart';
import 'core/media/photo_picker.dart';
import 'core/push/push_service.dart';
import 'core/routing/routes.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_map.dart';
import 'core/media/link_opener.dart';
import 'features/auth/domain/auth_repository.dart';
import 'features/auth/presentation/auth_bindings.dart';
import 'features/auth/presentation/forgot_password_page.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/presentation/register_page.dart';
import 'features/auth/presentation/session_controller.dart';
import 'features/auth/presentation/verify_email_page.dart';
import 'features/booking/domain/booking_repository.dart';
import 'features/favorites/domain/favorites_repository.dart';
import 'features/favorites/presentation/favorites_controller.dart';
import 'features/favorites/presentation/favorites_page.dart';
import 'features/messaging/domain/messaging_repository.dart';
import 'features/messaging/presentation/conversation_page.dart';
import 'features/messaging/presentation/messaging_controllers.dart';
import 'features/messaging/presentation/push_coordinator.dart';
import 'features/reviews/domain/review_repository.dart';
import 'features/booking/presentation/booking_controllers.dart';
import 'features/booking/presentation/booking_lists.dart';
import 'features/booking/presentation/booking_page.dart';
import 'features/booking/presentation/reserve_page.dart';
import 'features/home/home_page.dart';
import 'features/hosting/domain/hosting_repository.dart';
import 'features/hosting/presentation/host_listing_page.dart';
import 'features/hosting/presentation/host_listings_page.dart';
import 'features/hosting/presentation/host_verification_page.dart';
import 'features/hosting/presentation/hosting_bindings.dart';
import 'features/listings/domain/listing_repository.dart';
import 'features/listings/presentation/listing_page.dart';
import 'features/listings/presentation/listing_search_controller.dart';
import 'features/tour/domain/virtual_tour_repository.dart';
import 'features/tour/presentation/host_tour_controller.dart';
import 'features/tour/presentation/host_tour_page.dart';
import 'features/tour/presentation/tour_controller.dart';
import 'features/tour/presentation/tour_page.dart';
import 'l10n/app_localizations.dart';

class HarTourismeApp extends StatelessWidget {
  const HarTourismeApp({
    super.key,
    required this.authRepository,
    required this.listingRepository,
    required this.hostingRepository,
    required this.tourRepository,
    required this.hostTourRepository,
    required this.bookingRepository,
    required this.messagingRepository,
    required this.reviewRepository,
    required this.favoritesRepository,
    required this.deviceRegistry,
    this.pushService = const NoPush(),
    required this.photoPicker,
    required this.linkOpener,
    required this.motionSource,
    required this.mapTiles,
  });

  final AuthRepository authRepository;
  final ListingRepository listingRepository;
  final HostingRepository hostingRepository;
  final VirtualTourRepository tourRepository;
  final HostTourRepository hostTourRepository;
  final BookingRepository bookingRepository;
  final MessagingRepository messagingRepository;
  final ReviewRepository reviewRepository;
  final FavoritesRepository favoritesRepository;
  final DeviceRegistry deviceRegistry;
  final PushService pushService;
  final PhotoPicker photoPicker;
  final LinkOpener linkOpener;
  final MotionSource motionSource;
  final MapTiles mapTiles;

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appName,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    initialBinding: BindingsBuilder(() {
      Get.put<AuthRepository>(authRepository, permanent: true);
      Get.put(SessionController(authRepository), permanent: true);
      Get.put<ListingRepository>(listingRepository, permanent: true);
      Get.put<HostingRepository>(hostingRepository, permanent: true);
      Get.put<VirtualTourRepository>(tourRepository, permanent: true);
      Get.put<HostTourRepository>(hostTourRepository, permanent: true);
      Get.put<PhotoPicker>(photoPicker, permanent: true);
      Get.put<BookingRepository>(bookingRepository, permanent: true);
      Get.put<LinkOpener>(linkOpener, permanent: true);
      Get.put(TripsController(bookingRepository, Get.find()), permanent: true);
      Get.put<MessagingRepository>(messagingRepository, permanent: true);
      Get.put<ReviewRepository>(reviewRepository, permanent: true);
      Get.put(
        ConversationListController(messagingRepository, Get.find()),
        permanent: true,
      );
      Get.put(
        FavoritesController(favoritesRepository, Get.find()),
        permanent: true,
      );
      Get.put(
        PushCoordinator(pushService, deviceRegistry, Get.find()),
        permanent: true,
      );
      Get.put<MotionSource>(motionSource, permanent: true);
      Get.put(mapTiles, permanent: true);
      Get.put(ListingSearchController(listingRepository), permanent: true);
    }),
    initialRoute: Routes.home,
    getPages: [
      GetPage(name: Routes.home, page: () => const HomePage()),
      GetPage(
        name: Routes.login,
        page: () => const LoginPage(),
        binding: LoginBinding(),
      ),
      GetPage(
        name: Routes.register,
        page: () => const RegisterPage(),
        binding: RegisterBinding(),
      ),
      GetPage(
        name: Routes.forgotPassword,
        page: () => const ForgotPasswordPage(),
        binding: ForgotPasswordBinding(),
      ),
      GetPage(
        name: Routes.verifyEmail,
        page: () => const VerifyEmailPage(),
        binding: VerifyEmailBinding(),
      ),
      GetPage(
        name: Routes.conversation,
        page: () => const ConversationPage(),
        binding: BindingsBuilder(() {
          final arguments = Get.arguments as ConversationArguments;
          Get.lazyPut(() => ConversationController(Get.find(), arguments.id));
        }),
      ),
      GetPage(name: Routes.favorites, page: () => const FavoritesPage()),
      GetPage(
        name: Routes.listing,
        page: () => const ListingDetailPage(),
        binding: BindingsBuilder(() {
          final id = Get.arguments as String;
          Get.lazyPut(() => ListingController(Get.find(), id));
        }),
      ),
      GetPage(
        name: Routes.reserve,
        page: () => const ReservePage(),
        binding: BindingsBuilder(() {
          final id = Get.arguments as String;
          Get.lazyPut(() => ReserveController(Get.find(), Get.find(), id));
        }),
      ),
      GetPage(
        name: Routes.booking,
        page: () => const BookingDetailPage(),
        binding: BindingsBuilder(() {
          final id = Get.arguments as String;
          Get.lazyPut(() => BookingController(Get.find(), Get.find(), id));
        }),
      ),
      GetPage(
        name: Routes.hostBookings,
        page: () => const HostBookingsPage(),
        binding: BindingsBuilder(() {
          Get.lazyPut(() => HostBookingsController(Get.find()));
        }),
      ),
      GetPage(
        name: Routes.tour,
        page: () => const TourPage(),
        binding: BindingsBuilder(() {
          final id = Get.arguments as String;
          Get.lazyPut(() => TourController(Get.find(), id));
        }),
      ),
      GetPage(
        name: Routes.hostTour,
        page: () => const HostTourPage(),
        binding: BindingsBuilder(() {
          final id = Get.arguments as String;
          Get.lazyPut(
            () => HostTourController(Get.find(), Get.find(), Get.find(), id),
          );
        }),
      ),
      GetPage(
        name: Routes.hostListings,
        page: () => const HostListingsPage(),
        binding: HostListingsBinding(),
      ),
      GetPage(
        name: Routes.hostListing,
        page: () => const HostListingPage(),
        binding: HostListingBinding(),
      ),
      GetPage(
        name: Routes.hostVerification,
        page: () => const HostVerificationPage(),
        binding: HostVerificationBinding(),
      ),
    ],
  );
}

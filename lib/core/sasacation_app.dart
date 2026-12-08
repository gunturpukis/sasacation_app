import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sasacation/l10n/app_localizations.dart';
import 'package:sasacation/core/app_locale.dart';
import 'package:sasacation/core/apptheme.dart';
import 'package:sasacation/core/connectivity_service.dart';
import 'package:sasacation/ui/widget/sasa_state_views.dart';
import 'package:sasacation/data/repo/ai_repository.dart';
import 'package:sasacation/data/repo/auth_repository.dart';
import 'package:sasacation/data/repo/booking_repository.dart';
import 'package:sasacation/data/repo/checkout_repository.dart';
import 'package:sasacation/data/repo/explore_repository.dart';
import 'package:sasacation/data/repo/hotel_repository.dart';
import 'package:sasacation/data/repo/recommendation_repository.dart';
import 'package:sasacation/data/repo/trip_repository.dart';
import 'package:sasacation/route/approuter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sasacation/viewmodel/ai/ai_bloc.dart';
import 'package:sasacation/viewmodel/auth/auth_bloc.dart';
import 'package:sasacation/viewmodel/booking/booking_bloc.dart';
import 'package:sasacation/viewmodel/checkout/checkout_bloc.dart';
import 'package:sasacation/viewmodel/explore/explore_bloc.dart';
import 'package:sasacation/viewmodel/hotel/hotel_bloc.dart';
import 'package:sasacation/viewmodel/recommendation/recommendation_cubit.dart';
import 'package:sasacation/viewmodel/trip/trip_bloc.dart';
import 'package:sasacation/viewmodel/wishlist/explore_wishlist_cubit.dart';
import 'package:sasacation/viewmodel/wishlist/wishlist_cubit.dart';

class LombokApp extends StatelessWidget {
  const LombokApp({super.key});

    @override
  Widget build(BuildContext context) {
   return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(authRepository: AuthRepository())
            ..add(AuthCheckStatusRequested()),
        ),
        BlocProvider<HotelBloc>(
          create: (_) => HotelBloc(hotelRepository: HotelRepository()),
        ),
        BlocProvider<ExploreBloc>(
          create: (_) => ExploreBloc(exploreRepository: ExploreRepository()),
        ),
        BlocProvider<BookingBloc>(
          create: (_) => BookingBloc(bookingRepository: BookingRepository()),
        ),
        BlocProvider<AiBloc>(
          create: (_) => AiBloc(aiRepository: AiRepository()),
        ),
        BlocProvider<CheckoutBloc>(
          create: (_) => CheckoutBloc(repo: CheckoutRepository()),
        ),
        BlocProvider<WishlistCubit>(
          create: (_) => WishlistCubit(),
        ),
        BlocProvider<ExploreWishlistCubit>(
          create: (_) => ExploreWishlistCubit(),
        ),
        BlocProvider<RecommendationCubit>(
          create: (_) => RecommendationCubit(repository: RecommendationRepository()),
        ),
         BlocProvider<TripBloc>(
          create: (_) => TripBloc(tripRepository: TripRepository()),
        ),
      ],
      child: ValueListenableBuilder<Locale?>(
        valueListenable: AppLocale.locale,
        builder: (context, locale, _) => MaterialApp.router(
          title: 'Sasacation',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          routerConfig: Routes.router,
          locale: locale,
          builder: (context, child) {
            return ValueListenableBuilder<bool>(
              valueListenable: ConnectivityService.instance.isOffline,
              builder: (context, offline, _) {
                if (!offline) return child ?? const SizedBox.shrink();
                return Column(
                  children: [
                    const SafeArea(
                      bottom: false,
                      child: SasaOfflineBanner(),
                    ),
                    Expanded(child: child ?? const SizedBox.shrink()),
                  ],
                );
              },
            );
          },
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('id', 'ID'),
            Locale('en', 'US'),
          ],
          localeResolutionCallback: (device, supported) =>
              AppLocale.resolve(device),
        ),
      ),
    );
  }
}
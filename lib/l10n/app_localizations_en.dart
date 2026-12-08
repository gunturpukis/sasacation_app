// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get auth_aiAskSasa => 'Tanya Sasa';

  @override
  String get auth_aiAskSasaSubtitle =>
      'AI travel assistant for attraction recommendations';

  @override
  String get auth_aiMenuSubtitle => 'Powered by Sasa AI';

  @override
  String get auth_aiMenuTitle => 'Sasacation AI Features';

  @override
  String get auth_aiSmartSearch => 'Smart Search';

  @override
  String get auth_aiSmartSearchSubtitle =>
      'Search in natural language, understood by AI';

  @override
  String get auth_aiTooltip => 'Sasa AI';

  @override
  String get auth_aiTripPlanner => 'Trip Planner';

  @override
  String get auth_aiTripPlannerSubtitle =>
      'Build automatic Lombok itineraries with AI';

  @override
  String get auth_loginAlreadyHaveAccount => 'Already have an account? ';

  @override
  String get auth_loginButton => 'Sign In';

  @override
  String get auth_loginContinueAsGuest => 'Continue as Guest';

  @override
  String get auth_loginContinueWithApple => 'Continue with Apple';

  @override
  String get auth_loginContinueWithGoogle => 'Continue with Google';

  @override
  String get auth_loginCreateAccountTitle => 'Create New Account';

  @override
  String get auth_loginEmailInvalid => 'Invalid email format';

  @override
  String get auth_loginEmailLabel => 'Email';

  @override
  String get auth_loginEmailRequired => 'Email is required';

  @override
  String get auth_loginFillEmailFirst =>
      'Fill in your email first, then tap Forgot Password again';

  @override
  String get auth_loginForgotPassword => 'Forgot Password?';

  @override
  String get auth_loginFullNameLabel => 'Full Name';

  @override
  String get auth_loginGateAction => 'Sign In / Register';

  @override
  String get auth_loginGateContinueAsGuest => 'Continue as guest';

  @override
  String get auth_loginGateMessage =>
      'Booking history and profile live in your account. Sign in or register to access them.';

  @override
  String get auth_loginGateTitle => 'Sign in to continue';

  @override
  String get auth_loginNameRequired => 'Name is required';

  @override
  String get auth_loginNoAccountYet => 'Don\'t have an account yet? ';

  @override
  String get auth_loginOrDivider => 'or';

  @override
  String get auth_loginPasswordLabel => 'Password';

  @override
  String get auth_loginPasswordRequired => 'Password is required';

  @override
  String get auth_loginPasswordTooShort =>
      'Password needs at least 6 characters';

  @override
  String get auth_loginRegisterButton => 'Register';

  @override
  String get auth_loginRegisterSubtitle =>
      'Register and start exploring Lombok';

  @override
  String get auth_loginResetEmailFailed => 'Failed to send reset email';

  @override
  String auth_loginResetEmailSent(String email) {
    return 'Reset email sent to $email';
  }

  @override
  String auth_loginResetPasswordConfirm(String email) {
    return 'Send password reset email to $email?';
  }

  @override
  String get auth_loginResetPasswordTitle => 'Reset Password';

  @override
  String get auth_loginSend => 'Send';

  @override
  String get auth_loginSubtitle => 'Sign in to continue to Sasacation';

  @override
  String get auth_loginWelcomeTitle => 'Welcome! 👋';

  @override
  String get auth_navBookings => 'Bookings';

  @override
  String get auth_navExplore => 'Explore';

  @override
  String get auth_navHome => 'Home';

  @override
  String get auth_navProfile => 'Profile';

  @override
  String get auth_onboardingDescBooking =>
      'Easy booking for hotels, transport, and tour packages';

  @override
  String get auth_onboardingDescCulinary =>
      'Taste authentic Sasak cuisine and local delicacies';

  @override
  String get auth_onboardingDescExplore =>
      'Discover beautiful beaches, mountains, and cultural heritage in Lombok';

  @override
  String get auth_onboardingExploreAsGuest => 'Explore as Guest';

  @override
  String get auth_onboardingNext => 'Next';

  @override
  String get auth_onboardingSkip => 'Skip';

  @override
  String get auth_onboardingTitleBooking => 'Book Hotels & Transport';

  @override
  String get auth_onboardingTitleCulinary => 'Enjoy Local Culinary';

  @override
  String get auth_onboardingTitleExplore => 'Explore Lombok';

  @override
  String get auth_splashAppName => 'Sasacation';

  @override
  String get auth_splashTagline => 'Explore the Beauty of Lombok';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_bookNow => 'Book Now';

  @override
  String get common_ok => 'OK';

  @override
  String get common_perNight => ' / night';

  @override
  String get common_retry => 'Try Again';

  @override
  String get common_save => 'Save';

  @override
  String get common_seeAll => 'See all';

  @override
  String get fun_aboutExperience => 'About the Experience';

  @override
  String fun_aboutFallback(String name) {
    return 'Enjoy an unforgettable stay at $name. With complete facilities and excellent service, this hotel offers the best comfort.';
  }

  @override
  String fun_aiPickDesc(String rating) {
    return 'Top rated ($rating) for your current search.';
  }

  @override
  String get fun_aiPickTitle => 'AI Pick for You';

  @override
  String get fun_allLabel => 'All';

  @override
  String get fun_amenitiesMustAll => 'Amenities (must have all)';

  @override
  String get fun_applyFilter => 'Apply Filters';

  @override
  String get fun_avgPerPerson => 'Average per person';

  @override
  String get fun_avgPrice => 'Average price';

  @override
  String get fun_backToHome => 'Back to Home';

  @override
  String get fun_badgeBestSeller => 'BEST SELLER';

  @override
  String get fun_badgeMostPopular => 'Most Popular';

  @override
  String get fun_badgeNewArrivals => 'New Arrivals';

  @override
  String get fun_badgePremium => 'PREMIUM ESCAPE';

  @override
  String get fun_badgeSpecialOffer => 'SPECIAL OFFER';

  @override
  String get fun_badgeTrending => 'TRENDING';

  @override
  String get fun_bookingCancelledMsg => 'Booking cancelled successfully';

  @override
  String get fun_bookingCodeCopied => 'Booking code copied!';

  @override
  String get fun_bookingCodeLabel => 'Booking Code';

  @override
  String fun_bookingCodeWith(String code) {
    return 'Code: $code';
  }

  @override
  String get fun_bookYourStay => 'Book Your Stay';

  @override
  String get fun_cannotOpenMaps => 'Cannot open Google Maps';

  @override
  String get fun_cannotOpenPayment => 'Cannot open payment page';

  @override
  String get fun_cancelBookingAction => 'Cancel';

  @override
  String get fun_cancelBookingConfirm =>
      'Are you sure you want to cancel this booking?';

  @override
  String get fun_cancelBookingTitle => 'Cancel Booking';

  @override
  String fun_cardExp(String exp) {
    return 'Exp $exp';
  }

  @override
  String get fun_cardNicknameHint => 'e.g. Business';

  @override
  String get fun_cardNicknameTitle => 'Card Nickname';

  @override
  String get fun_categoryLabel => 'Category';

  @override
  String get fun_changeNicknameTip => 'Change nickname';

  @override
  String get fun_checkInLabel => 'Check-in';

  @override
  String get fun_checkInUpper => 'CHECK-IN';

  @override
  String get fun_checkOutLabel => 'Check-out';

  @override
  String get fun_checkOutUpper => 'CHECK-OUT';

  @override
  String get fun_cleaningFeeLabel => 'Cleaning fee';

  @override
  String get fun_clearAll => 'Clear All';

  @override
  String fun_comingSoonName(String name) {
    return '$name — coming soon';
  }

  @override
  String get fun_completeBooking => 'Complete Booking';

  @override
  String get fun_continueToPayment => 'Continue to Payment';

  @override
  String get fun_cuisineFallback => 'Local Cuisine';

  @override
  String get fun_cuisineType => 'Cuisine Type';

  @override
  String get fun_dialogNo => 'No';

  @override
  String get fun_dialogYesCancel => 'Yes, Cancel';

  @override
  String get fun_directionsAction => 'Directions';

  @override
  String fun_distanceFromYou(String distance) {
    return '$distance km from you';
  }

  @override
  String get fun_durationLabel => 'Duration';

  @override
  String get fun_emptyBookingsSubtitle => 'Let\'s start exploring Lombok!';

  @override
  String get fun_emptyBookingsTitle => 'No bookings yet';

  @override
  String get fun_emptyCategoryBookings => 'No bookings in this category';

  @override
  String get fun_emptyExploreHint => 'Try different keywords';

  @override
  String get fun_emptyExploreTitle => 'No places found';

  @override
  String get fun_emptyFeatured => 'No featured hotels';

  @override
  String get fun_emptyNearby => 'No hotels near you';

  @override
  String get fun_emptyWishlistHint =>
      'Tap the heart icon on a hotel to save it';

  @override
  String get fun_emptyWishlistTitle => 'No saved hotels yet';

  @override
  String get fun_entryTicket => 'Entrance Ticket';

  @override
  String get fun_estimateRateNote => 'Estimated rate — charges follow Midtrans';

  @override
  String get fun_estimateSuffix => ' (estimated)';

  @override
  String fun_exploreCategory(String label) {
    return 'Explore $label';
  }

  @override
  String get fun_exploreTitle => 'Explore Lombok';

  @override
  String get fun_failedOpenPayment => 'Failed to open payment page';

  @override
  String get fun_filterAll => 'All filters';

  @override
  String get fun_filterAmenities => 'Amenities';

  @override
  String fun_filterAmenitiesCount(num count) {
    return 'Amenities ($count)';
  }

  @override
  String get fun_filterPrice => 'Price';

  @override
  String get fun_filterPriceActive => 'Price •';

  @override
  String get fun_filterRating => 'Rating';

  @override
  String fun_filterRatingValue(String value) {
    return 'Rating $value+';
  }

  @override
  String get fun_filterTitle => 'Filters';

  @override
  String get fun_freeLabel => 'Free';

  @override
  String fun_guestCountValue(num count) {
    return '$count guests';
  }

  @override
  String get fun_guestReviews => 'Guest Reviews';

  @override
  String fun_guestReviewsCount(num count) {
    return 'Guest Reviews ($count)';
  }

  @override
  String get fun_guestsLabel => 'Guests';

  @override
  String get fun_headlineSubtitle =>
      'Find your dream vacation with AI assistance';

  @override
  String get fun_headlineWhereToNext => 'Where to next?';

  @override
  String get fun_hotelDetailTitle => 'Hotel Details';

  @override
  String get fun_hotelMapHint => 'Hotel map — tap to open Maps';

  @override
  String get fun_infoHotelLabel => 'Hotel';

  @override
  String get fun_locationLabel => 'Location';

  @override
  String get fun_locationPermissionNeeded =>
      'Location permission is needed for this feature';

  @override
  String fun_mapLocationName(String name) {
    return '$name map';
  }

  @override
  String get fun_maxHint => 'Max';

  @override
  String get fun_methodRowLabel => 'Method';

  @override
  String get fun_minHint => 'Min';

  @override
  String get fun_minRatingLabel => 'Minimum rating';

  @override
  String get fun_myBookingsTitle => 'My Bookings';

  @override
  String get fun_nearbyTitle => 'Nearby Hotels';

  @override
  String get fun_nicknameUpdated => 'Card nickname updated';

  @override
  String fun_nightsCount(num count) {
    return '$count nights';
  }

  @override
  String get fun_nightsLabel => 'Nights';

  @override
  String fun_nightsMultiply(num count) {
    return '× $count nights';
  }

  @override
  String get fun_noActivePayment =>
      'No active payment session for this booking';

  @override
  String get fun_noChargeYet => 'No charges yet';

  @override
  String get fun_noResults => 'No results';

  @override
  String get fun_notesHint => 'E.g. upper floor room, near the pool...';

  @override
  String get fun_notesLabel => 'Notes';

  @override
  String get fun_openHours => 'Opening Hours';

  @override
  String get fun_openHoursFallback => '10:00 - 22:00';

  @override
  String get fun_paidTimeLabel => 'Paid At';

  @override
  String get fun_payGroupCard => 'Kartu';

  @override
  String get fun_payGroupEWallet => 'E-Wallet';

  @override
  String get fun_payGroupOther => 'Lainnya';

  @override
  String get fun_payMethodsTitle => 'Payment Methods';

  @override
  String get fun_payNow => 'Pay Now';

  @override
  String get fun_paymentBrowserDesc =>
      'The payment page is open in your browser. Complete the payment, then come back here — the status updates automatically.';

  @override
  String get fun_paymentDetailTitle => 'Payment Details';

  @override
  String get fun_paymentExpired =>
      'Payment window expired — pull to refresh status';

  @override
  String get fun_paymentSuccessSub =>
      'Your booking is confirmed.\nEnjoy your holiday in Lombok!';

  @override
  String get fun_paymentSuccessTitle => 'Payment Successful! 🎉';

  @override
  String get fun_paymentTitle => 'Payment';

  @override
  String fun_payWithin(String time) {
    return 'Pay within $time';
  }

  @override
  String get fun_perPerson => ' / person';

  @override
  String get fun_photoGallery => 'Photo Gallery';

  @override
  String fun_placeDescFallback(String name, String location) {
    return 'Enjoy the beauty of $name in $location. One of the best destinations in Lombok with many stunning attractions.';
  }

  @override
  String fun_placesFound(num count) {
    return '$count places found';
  }

  @override
  String get fun_pleaseWait => 'Please wait a moment';

  @override
  String get fun_preparingCheckout => 'Preparing checkout...';

  @override
  String get fun_priceBreakdown => 'Price Breakdown';

  @override
  String get fun_pricePerNightRow => 'Price per night';

  @override
  String get fun_pricePerNightTitle => 'Price per night';

  @override
  String get fun_priceRangeLabel => 'Nightly price range (\$)';

  @override
  String get fun_priceVaried => 'Varies';

  @override
  String get fun_primaryBadge => 'Primary';

  @override
  String get fun_proceedCheckout => 'Proceed to Checkout';

  @override
  String get fun_processingPayment => 'Processing payment...';

  @override
  String fun_propertiesFound(num count) {
    return '$count properties found';
  }

  @override
  String get fun_propertyTitle => 'The Property';

  @override
  String get fun_quickMenuBookings => 'My Bookings';

  @override
  String get fun_quickMenuNotifications => 'Notifications';

  @override
  String get fun_quickMenuSaved => 'Saved Destinations';

  @override
  String get fun_quickMenuSettings => 'Settings';

  @override
  String fun_ratingReviews(String rating, num count) {
    return '$rating ($count reviews)';
  }

  @override
  String get fun_recentSearches => 'Recent searches';

  @override
  String fun_removedFavorite(String name) {
    return '$name removed from favorites';
  }

  @override
  String get fun_renameCardFailed => 'Failed to rename card';

  @override
  String get fun_reopenPayment => 'Reopen Payment Page';

  @override
  String get fun_rescheduleAction => 'Reschedule';

  @override
  String fun_rescheduleDiscount(String total, String diff) {
    return 'New total $total ($diff difference to be adjusted).';
  }

  @override
  String fun_rescheduleExtraCost(String total, String diff) {
    return 'New total $total (+$diff). Additional payment is not automatic — contact CS if needed.';
  }

  @override
  String get fun_rescheduleFailed => 'Failed to reschedule';

  @override
  String get fun_rescheduleNoDiff => 'Dates changed with no price difference.';

  @override
  String get fun_rescheduleUpdated => 'Schedule Updated';

  @override
  String get fun_reservationSoon => 'Reservation feature coming soon!';

  @override
  String get fun_reserveAction => 'Reserve';

  @override
  String get fun_reviewBookingTitle => 'Review Booking';

  @override
  String get fun_saveCardSubtitle =>
      'Show a save option on the payment page for next time';

  @override
  String get fun_saveCardTitle => 'Save this card';

  @override
  String get fun_saveCodeHint => 'Save this code for your reference';

  @override
  String fun_savedFavoriteSoon(String name) {
    return '$name saved to favorites (full support coming soon)';
  }

  @override
  String get fun_savedExploreSection => 'Destinations & Dining';

  @override
  String get fun_savedSubtitle =>
      'Discover your dream vacations waiting for you.';

  @override
  String get fun_savedTitle => 'Saved Destinations';

  @override
  String get fun_savedCardsTitle => 'Saved Cards';

  @override
  String get fun_searchHint => 'Search destinations, villas, or activities...';

  @override
  String get fun_searchHotelHint => 'Search hotels or locations...';

  @override
  String get fun_sectionPopularCategories => 'Popular Categories';

  @override
  String get fun_sectionRecommended => 'Recommended for You';

  @override
  String get fun_sectionTrending => 'Trending This Week';

  @override
  String get fun_selectPayMethod => 'Select Payment Method';

  @override
  String get fun_sortByTitle => 'Sort by';

  @override
  String get fun_sortCheapest => 'Lowest price';

  @override
  String get fun_sortDefault => 'Sort';

  @override
  String get fun_sortExpensive => 'Highest price';

  @override
  String get fun_sortNewest => 'Newest';

  @override
  String get fun_sortPriceHigh => 'Highest price';

  @override
  String get fun_sortPriceLow => 'Lowest price';

  @override
  String get fun_sortRatingHigh => 'Highest rating';

  @override
  String get fun_specialNotesLabel => 'Special notes (optional)';

  @override
  String get fun_statusCancelled => 'Cancelled';

  @override
  String get fun_statusCompleted => 'Completed';

  @override
  String get fun_statusConfirmed => 'Confirmed';

  @override
  String get fun_statusPending => 'Pending';

  @override
  String get fun_statusRowLabel => 'Status';

  @override
  String get fun_statusSuccess => '✅ Berhasil';

  @override
  String get fun_stayDetailTitle => 'Stay Details';

  @override
  String fun_staySummary(num nights, num guests) {
    return '$nights nights · $guests guests';
  }

  @override
  String fun_stayedWith(String stayed) {
    return 'Stayed: $stayed';
  }

  @override
  String get fun_stepPayment => '2. Payment';

  @override
  String get fun_stepReview => '1. Review';

  @override
  String get fun_subtotalLabel => 'Subtotal';

  @override
  String get fun_tabActive => 'Active';

  @override
  String get fun_tabCancelled => 'Cancelled';

  @override
  String get fun_tabCompleted => 'Completed';

  @override
  String fun_taxLabel(String rate) {
    return 'Tax ($rate%)';
  }

  @override
  String get fun_taxServiceNote => '+ tax & service fees';

  @override
  String get fun_totalLabel => 'Total:';

  @override
  String get fun_totalPayment => 'Total Payment';

  @override
  String get fun_totalRowLabel => 'Total';

  @override
  String get fun_transactionIdLabel => 'Transaction ID';

  @override
  String get fun_viewAllBookings => 'View All Bookings';

  @override
  String get fun_viewDetail => 'View Details';

  @override
  String get fun_waitingPayment => 'Waiting for payment...';

  @override
  String get fun_whatsIncluded => 'What\'s Included';

  @override
  String get fun_resetFilters => 'Reset';

  @override
  String get fun_serviceFeeLabel => 'Service fee';

  @override
  String get fun_sortRecommended => 'Recommended';

  @override
  String get common_signOut => 'Sign Out';

  @override
  String get me_actionRequired => 'Action Required';

  @override
  String get me_actionViewBooking => 'View Booking';

  @override
  String get me_actionViewGroup => 'View Group';

  @override
  String get me_actionViewHotel => 'View Hotel';

  @override
  String get me_actionViewImpact => 'View Impact';

  @override
  String get me_actionViewItinerary => 'View Itinerary';

  @override
  String get me_actionViewTasks => 'View Tasks';

  @override
  String get me_actionViewWallet => 'View Wallet';

  @override
  String get me_actionVoteNow => 'Vote now';

  @override
  String get me_adminBadge => 'Admin';

  @override
  String get me_aiDisabledMsg =>
      'AI personalization off — the AI Pick card is hidden from search results';

  @override
  String get me_aiEnabledMsg => 'AI personalization on';

  @override
  String get me_aiSubtitle =>
      'AI recommendations based on your history and preferences';

  @override
  String get me_aiTitle => 'AI Personalization';

  @override
  String get me_amountUsd => 'Amount (USD)';

  @override
  String get me_appVersion => 'App Version';

  @override
  String get me_categoryBooking => 'Booking';

  @override
  String get me_categoryInfo => 'Info';

  @override
  String get me_categoryPayment => 'Payment';

  @override
  String get me_changePassword => 'Change Password';

  @override
  String get me_chooseLanguage => 'Choose Language';

  @override
  String get me_confirmMismatch => 'Confirmation does not match';

  @override
  String get me_confirmPasswordHint => 'Confirm new password';

  @override
  String get me_confirmedBadge => 'CONFIRMED';

  @override
  String get me_currentPasswordHint => 'Current password';

  @override
  String get me_currentPasswordRequired => 'Current password is required';

  @override
  String me_daysAgo(num days) {
    return '$days days ago';
  }

  @override
  String me_daysLeft(num daysLeft) {
    return 'In $daysLeft Days';
  }

  @override
  String get me_discoveryEmpty => 'No recommendations available right now';

  @override
  String get me_discoveryFailed => 'Failed to load recommendations';

  @override
  String get me_discoverySubtitle =>
      'Tired of personalized recommendations? Discover places 100% different from your habits.';

  @override
  String get me_discoveryTitle => 'Anti-Algorithm Discovery';

  @override
  String get me_emailLabel => 'Email';

  @override
  String get me_emailLockedNote =>
      'Email is tied to your login account and cannot be changed.';

  @override
  String get me_emailUnavailable =>
      'Account email unavailable. Please sign in again.';

  @override
  String me_emptyFilter(String filter) {
    return 'No $filter notifications';
  }

  @override
  String get me_emptySubtitle =>
      'Notifications about your bookings & payments will appear here';

  @override
  String get me_emptyTitle => 'No notifications yet';

  @override
  String get me_fallbackDone => 'Done';

  @override
  String get me_filterAll => 'All';

  @override
  String get me_fullNameHint => 'Full name';

  @override
  String get me_fullNameLabel => 'Full Name';

  @override
  String get me_groupOlder => 'Older';

  @override
  String get me_groupToday => 'Today';

  @override
  String get me_groupWeek => 'This week';

  @override
  String get me_guestName => 'Guest';

  @override
  String get me_helpCenterSoon => 'Help center coming in a future version';

  @override
  String get me_heroBody =>
      'Sasacation believes sustainable Lombok tourism starts with small choices by every traveler — from the accommodation chosen to who benefits.';

  @override
  String get me_heroTitle => 'Responsible Travel';

  @override
  String me_hoursAgo(num hours) {
    return '$hours hours ago';
  }

  @override
  String get me_impactNote =>
      'Personal impact scores and per-user certificates are not shown yet — that needs tracking we have not built. The discovery section above already uses real recommendation data from the server.';

  @override
  String get me_justNow => 'Just now';

  @override
  String get me_langEnSubtitle => 'Secondary language';

  @override
  String get me_langIdSubtitle => 'Primary app language';

  @override
  String get me_languageTitle => 'Language';

  @override
  String get me_logoutConfirm => 'Are you sure you want to sign out?';

  @override
  String get me_logoutTitle => 'Logout';

  @override
  String me_loyaltyPoints(num points) {
    return '$points pts';
  }

  @override
  String me_matchInfo(num matchPct) {
    return '$matchPct% Match with Your History';
  }

  @override
  String get me_menuHelpCenter => 'Help Center';

  @override
  String get me_menuMyBookings => 'My Bookings';

  @override
  String get me_menuMyGroups => 'My Groups';

  @override
  String get me_menuNotifications => 'Notifications';

  @override
  String get me_menuPaymentHistory => 'Payment History';

  @override
  String get me_menuPersonalInfo => 'Personal Information';

  @override
  String get me_menuSavedPlaces => 'Saved Places';

  @override
  String get me_menuSettings => 'Settings';

  @override
  String get me_menuSustainability => 'Our Commitment';

  @override
  String get me_menuTestPush => 'Test Push Notification';

  @override
  String get me_menuTravelTasks => 'Travel Tasks';

  @override
  String me_minutesAgo(num minutes) {
    return '$minutes minutes ago';
  }

  @override
  String get me_nameRequired => 'Name is required';

  @override
  String get me_newPasswordHint => 'New password (min. 8 characters)';

  @override
  String get me_newPasswordRequired => 'New password is required';

  @override
  String me_nightsCount(num nights) {
    return '$nights nights';
  }

  @override
  String get me_noTransactions => 'No transactions yet';

  @override
  String get me_notifHistory => 'Notification History';

  @override
  String get me_notificationsTitle => 'Notifications';

  @override
  String me_passMeta(String passId, num tripsCompleted) {
    return 'ID $passId • $tripsCompleted trips completed';
  }

  @override
  String get me_passwordChangeFailed => 'Failed to change password';

  @override
  String get me_passwordChanged => 'Password changed successfully';

  @override
  String get me_passwordMinLength => 'Password needs at least 8 characters';

  @override
  String get me_passwordRule =>
      'New password must be at least 8 characters (server rule).';

  @override
  String get me_personalInfoSubtitle => 'Update your details';

  @override
  String get me_principleCultureDesc =>
      'We encourage travelers to learn and respect the customs and traditions of the Sasak people and other local Lombok communities.';

  @override
  String get me_principleCultureTitle => 'Respect Local Culture';

  @override
  String get me_principleEcoDesc =>
      'We recommend partners practicing eco-friendly operations — waste management, reef conservation, and responsible resource use.';

  @override
  String get me_principleEcoTitle => 'Low Waste, Respect Nature';

  @override
  String get me_principleLocalDesc =>
      'We help accommodations, restaurants, and activity providers run directly by Lombok residents get discovered on this platform.';

  @override
  String get me_principleLocalTitle => 'Support Local Businesses';

  @override
  String get me_profileTitle => 'Profile';

  @override
  String get me_profileUpdated => 'Profile updated successfully';

  @override
  String get me_pushDisabledMsg =>
      'Push notifications off — you will not receive booking notifications on this device';

  @override
  String get me_pushEnabledMsg => 'Push notifications on';

  @override
  String get me_pushSubtitle =>
      'Booking updates, payment confirmations, and other important info';

  @override
  String get me_pushTitle => 'Push Notifications';

  @override
  String get me_recipientEmail => 'Recipient email';

  @override
  String get me_resetFailed => 'Failed to send reset email';

  @override
  String me_resetSent(String email) {
    return 'Reset email sent to $email';
  }

  @override
  String get me_saveFailed => 'Failed to save to server';

  @override
  String get me_sectionAbout => 'ABOUT';

  @override
  String get me_sectionAccount => 'ACCOUNT';

  @override
  String get me_sectionAccountMgmt => 'ACCOUNT MANAGEMENT';

  @override
  String get me_sectionGeneral => 'GENERAL';

  @override
  String get me_sectionNotifications => 'NOTIFICATIONS';

  @override
  String get me_sectionSasaAi => 'SASA AI';

  @override
  String get me_securitySubtitle => 'Change your credentials';

  @override
  String get me_securityTitle => 'Security & Password';

  @override
  String get me_seeAll => 'See all';

  @override
  String get me_sendAction => 'Send';

  @override
  String get me_sendResetEmail => 'Send password reset email';

  @override
  String get me_sending => 'Sending...';

  @override
  String get me_sendingTestNotification => 'Sending test notification...';

  @override
  String get me_settingsTitle => 'Settings';

  @override
  String get me_shuffleAction => 'Shake to Discover';

  @override
  String get me_statusFailed => 'Failed';

  @override
  String get me_statusRefunded => 'Refunded';

  @override
  String get me_statusSuccess => 'Success';

  @override
  String me_successTxCount(num count) {
    return '$count successful transactions';
  }

  @override
  String get me_totalSpent => 'Total Spent';

  @override
  String get me_transferFailed => 'Transfer failed';

  @override
  String get me_transferNote => 'Note (optional)';

  @override
  String get me_transferSuccess => 'Transfer successful';

  @override
  String get me_transferTitle => 'Transfer Balance';

  @override
  String get me_travelPass => 'Sasacation Travel Pass';

  @override
  String me_tripsCompleted(num completedCount) {
    return '$completedCount Trips Completed';
  }

  @override
  String get me_txHistory => 'Transaction History';

  @override
  String get me_upcomingTrips => 'Upcoming Trips';

  @override
  String get ait_chatHint => 'Ask Sasa anything...';

  @override
  String ait_chatPlanMeta(num days, String cost) {
    return '$days days • $cost';
  }

  @override
  String get ait_chatResetTooltip => 'Reset chat';

  @override
  String get ait_chatSubtitle => 'TRAVEL ASSISTANT';

  @override
  String get ait_chatTitle => 'Sasa AI';

  @override
  String get ait_chatTyping => 'Sasa is typing...';

  @override
  String get ait_chatWelcomeSubtitle =>
      'Your AI travel assistant for exploring Lombok. Ask anything!';

  @override
  String get ait_chatWelcomeTitle => 'Hello! I am Sasa 👋';

  @override
  String get ait_expenseAdd => 'Add';

  @override
  String get ait_expenseAddFailed => 'Failed to add expense';

  @override
  String get ait_expenseAmountLabel => 'Amount (USD)';

  @override
  String get ait_expenseDeleteFailed => 'Failed to delete expense';

  @override
  String get ait_expenseEmpty => 'No expenses recorded yet.';

  @override
  String get ait_expenseFab => 'Expense';

  @override
  String ait_expenseListTitle(num count) {
    return 'Expenses ($count)';
  }

  @override
  String get ait_expenseNameLabel => 'Description';

  @override
  String get ait_expenseNewTitle => 'New Expense';

  @override
  String ait_gapDetectedDesc(String pct) {
    return 'Group spending is $pct% above the shared budget. Consider more affordable alternatives.';
  }

  @override
  String get ait_gapDetectedTitle => 'Spending Gap Detected';

  @override
  String get ait_groupBudgetBadge => 'GROUP BUDGET';

  @override
  String get ait_groupBudgetLabel => 'Total budget (optional)';

  @override
  String get ait_groupCreateFailed => 'Failed to create group';

  @override
  String get ait_groupDestLabel => 'Destination (optional)';

  @override
  String get ait_groupDetailTitle => 'Group';

  @override
  String get ait_groupEmptySubtitle =>
      'Create a group to split trip budgets together.';

  @override
  String get ait_groupEmptyTitle => 'No groups yet';

  @override
  String get ait_groupEquityBadge => 'GROUP BUDGET EQUITY';

  @override
  String get ait_groupListTitle => 'My Groups';

  @override
  String ait_groupMembers(num count) {
    return '$count members';
  }

  @override
  String ait_groupMembersTitle(num count) {
    return 'Members ($count)';
  }

  @override
  String get ait_groupNameLabel => 'Group name';

  @override
  String get ait_groupNewTitle => 'New Group';

  @override
  String get ait_groupNotFound => 'Group not found';

  @override
  String get ait_groupOf => 'of';

  @override
  String ait_groupOverBadge(String pct) {
    return '+$pct% over';
  }

  @override
  String get ait_groupRemaining => 'Remaining';

  @override
  String get ait_groupUsedFrom => 'spent of';

  @override
  String ait_memberPaidShare(String paid, String share) {
    return 'Paid $paid • Share $share';
  }

  @override
  String get ait_planTipsTitle => 'Tips';

  @override
  String get ait_planTotalLabel => 'Estimated total: ';

  @override
  String ait_plannerCreateFailed(String error) {
    return 'Failed to create plan: $error';
  }

  @override
  String get ait_plannerEmpty =>
      'Describe your dream vacation and let Sasa craft the best plan!';

  @override
  String get ait_plannerErrorTitle => 'Could not create the itinerary';

  @override
  String get ait_plannerExamplesTitle => 'Example requests:';

  @override
  String get ait_plannerGenerating => 'Crafting your itinerary...';

  @override
  String get ait_plannerHint => 'Describe your dream vacation plan...';

  @override
  String ait_plannerSaveFailed(String error) {
    return 'Failed to save trip: $error';
  }

  @override
  String get ait_plannerSaveTrip => 'Save This Trip';

  @override
  String get ait_plannerSavedSuccess => 'Trip saved successfully!';

  @override
  String get ait_plannerSavedTooltip => 'View Saved Trips';

  @override
  String get ait_plannerTitle => 'AI Trip Planner';

  @override
  String get ait_pollChangeVote => 'Switch to this';

  @override
  String get ait_pollClosed => 'Closed';

  @override
  String get ait_pollNotFound => 'Vote not found';

  @override
  String get ait_pollOpen => 'Open';

  @override
  String ait_pollOptionStats(String pct, num votes) {
    return '$pct% • $votes suara';
  }

  @override
  String get ait_pollTitle => 'Vote';

  @override
  String ait_pollTotalVotes(num count) {
    return '$count votes';
  }

  @override
  String get ait_pollVoteFailed => 'Failed to cast vote';

  @override
  String get ait_pollVoteNow => 'Vote now';

  @override
  String get ait_pollVoted => 'Vote recorded';

  @override
  String ait_searchAnalyzing(String query) {
    return '🤖 Analyzing \"$query\"...';
  }

  @override
  String get ait_searchExamplesTitle => 'Smart search examples:';

  @override
  String get ait_searchHint => 'Search in natural language...';

  @override
  String ait_searchResultCount(num count) {
    return '$count places found';
  }

  @override
  String get ait_searchTitle => 'Smart Search';

  @override
  String get ait_taskCreateFailed => 'Failed to create task';

  @override
  String get ait_taskDeleteFailed => 'Failed to delete task';

  @override
  String get ait_taskDetailLabel => 'Details (optional)';

  @override
  String ait_taskFlight(String flightNo, String seats) {
    return 'Flight $flightNo$seats';
  }

  @override
  String get ait_taskKindDocument => 'Document';

  @override
  String get ait_taskKindFlight => 'Flight Check-in';

  @override
  String get ait_taskKindLabel => 'Type';

  @override
  String get ait_taskKindOther => 'Other';

  @override
  String get ait_taskKindPayment => 'Payment';

  @override
  String get ait_taskKindReminder => 'Reminder';

  @override
  String get ait_taskNewTitle => 'New Task';

  @override
  String ait_taskSeats(String seats) {
    return ' • Seats: $seats';
  }

  @override
  String get ait_taskTitleLabel => 'Title';

  @override
  String get ait_tasksAllDone => 'All tasks done 🎉';

  @override
  String get ait_tasksEmptyTitle => 'No tasks yet';

  @override
  String get ait_tasksHideDone => 'Hide completed';

  @override
  String get ait_tasksShowDone => 'Show completed';

  @override
  String get ait_tasksTitle => 'Travel Tasks';

  @override
  String get ait_tripCardBadge => 'TRIP SAVED';

  @override
  String ait_tripCardDays(num count) {
    return '$count Days';
  }

  @override
  String ait_tripCardEstimate(String cost) {
    return 'Est. $cost';
  }

  @override
  String ait_tripDayNumber(num number) {
    return 'Day $number';
  }

  @override
  String get ait_tripDeleteTooltip => 'Delete trip';

  @override
  String get ait_tripDetailBadge => 'TRIP DETAIL';

  @override
  String get ait_tripDetailTitle => 'Trip Detail';

  @override
  String get ait_tripItineraryTitle => 'Itinerary';

  @override
  String get ait_tripNotFound => 'Trip not found';

  @override
  String ait_tripSavedDate(String date) {
    return 'Saved: $date';
  }

  @override
  String get ait_tripsEmptyCta => 'Create Your First Itinerary';

  @override
  String get ait_tripsEmptySubtitle =>
      'Build an AI itinerary then save it for later';

  @override
  String get ait_tripsEmptyTitle => 'No saved trips yet';

  @override
  String get ait_tripsHeaderTitle => 'Your Trips';

  @override
  String get ait_tripsReloadTooltip => 'Reload trips';

  @override
  String ait_tripsSavedCount(num count) {
    return '$count trips saved';
  }

  @override
  String get ait_tripsTitle => 'My Trips';

  @override
  String get common_create => 'Create';

  @override
  String get common_delete => 'Delete';

  @override
  String get fun_invoiceButton => 'Invoice';

  @override
  String fun_invoiceNoPdfApp(String path) {
    return 'Saved: $path — no PDF app found';
  }

  @override
  String get fun_weatherAlertTitle => 'Destination Alert';

  @override
  String get fun_weatherCurrentTitle => 'Current Weather';

  @override
  String get fun_policyReschedule =>
      'By proceeding with payment, you agree to the price above. Rescheduling applies to confirmed bookings only and may cause a price difference; cancellations follow the property policy.';

  @override
  String get fun_plannerDuration => 'Duration (days)';

  @override
  String get fun_plannerBudget => 'Budget (USD)';

  @override
  String get fun_plannerInterests => 'Interests';

  @override
  String get fun_plannerGenerate => 'Generate Itinerary';

  @override
  String get fun_plannerNeedInterest => 'Select at least 1 interest';

  @override
  String get fun_plannerInvalidBudget => 'Enter a budget greater than 0';

  @override
  String get fun_interestBeach => 'Beach';

  @override
  String get fun_interestCulinary => 'Culinary';

  @override
  String get fun_interestAdventure => 'Adventure';

  @override
  String get fun_interestCulture => 'Culture';

  @override
  String get fun_interestIslands => 'Islands';

  @override
  String get pkg_title => 'Travel Packages';

  @override
  String get pkg_bannerSubtitle => 'Explore trips from local operators';

  @override
  String get pkg_myBookingsTooltip => 'My Packages';

  @override
  String get pkg_searchHint => 'Search packages or destinations';

  @override
  String get pkg_emptyTitle => 'No packages yet';

  @override
  String get pkg_emptySubtitle => 'Try another keyword or destination.';

  @override
  String pkg_durationDays(int days) {
    return '$days days';
  }

  @override
  String get pkg_fromPrice => 'From';

  @override
  String get pkg_perPerson => '/ person';

  @override
  String get pkg_loginToBook => 'Sign in to book';

  @override
  String get pkg_loginToBookMessage =>
      'You need to sign in to create a package booking.';

  @override
  String get pkg_notFound => 'Package not found.';

  @override
  String get pkg_overview => 'Overview';

  @override
  String get pkg_inclusions => 'Included';

  @override
  String get pkg_exclusions => 'Not included';

  @override
  String get pkg_itinerary => 'Itinerary';

  @override
  String pkg_day(int n) {
    return 'Day $n';
  }

  @override
  String get pkg_departures => 'Departures';

  @override
  String get pkg_noDepartures => 'No departures available yet.';

  @override
  String pkg_seatsLeft(int count) {
    return '$count seats left';
  }

  @override
  String get pkg_soldOut => 'Sold out';

  @override
  String get pkg_bookNow => 'Book Now';

  @override
  String get pkg_bookingTitle => 'Book Package';

  @override
  String get pkg_pricePerPerson => 'Price per person';

  @override
  String get pkg_participants => 'Participants';

  @override
  String get pkg_addParticipant => 'Add participant';

  @override
  String get pkg_totalAtServer =>
      'The final total is calculated by the server when the booking is created.';

  @override
  String get pkg_submitBooking => 'Create Booking';

  @override
  String get pkg_bookingCreated => 'Booking created successfully.';

  @override
  String pkg_bookingCodeValue(String code) {
    return 'Booking code: $code';
  }

  @override
  String get pkg_bookingFailed => 'Failed to create booking.';

  @override
  String pkg_participantNumber(int n) {
    return 'Participant $n';
  }

  @override
  String get pkg_fullName => 'Full name';

  @override
  String get pkg_fullNameRequired => 'Full name is required.';

  @override
  String get pkg_emailOptional => 'Email (optional)';

  @override
  String get pkg_phoneOptional => 'Phone (optional)';

  @override
  String get pkg_myTitle => 'My Packages';

  @override
  String get pkg_cancelTitle => 'Cancel booking?';

  @override
  String get pkg_cancelConfirm => 'Seats will be released.';

  @override
  String get pkg_cancelAction => 'Cancel';

  @override
  String get pkg_cancelSuccess => 'Booking cancelled.';

  @override
  String get pkg_cancelFailed => 'Failed to cancel booking.';

  @override
  String get pkg_noBookings => 'No package bookings yet.';

  @override
  String get pkg_statusPending => 'Pending';

  @override
  String get pkg_statusConfirmed => 'Confirmed';

  @override
  String get pkg_statusCancelled => 'Cancelled';

  @override
  String get pkg_statusExpired => 'Expired';

  @override
  String get pkg_statusCompleted => 'Completed';

  @override
  String pkg_participantCount(int count) {
    return '$count participants';
  }

  @override
  String get pkg_participantsTitle => 'Participants';

  @override
  String get pkg_historyTitle => 'Status History';

  @override
  String get pkg_payNow => 'Pay Now';

  @override
  String get pkg_payLaunchFailed => 'Unable to open the payment page.';

  @override
  String get pkg_payAfterLaunch =>
      'Complete the payment in your browser. Status updates automatically once payment is confirmed.';

  @override
  String get pkg_paymentStatus => 'Payment status';

  @override
  String get pkg_payStatusPaid => 'Paid';

  @override
  String get pkg_payStatusFailed => 'Failed';

  @override
  String get pkg_payStatusRefunded => 'Refunded';

  @override
  String get pkg_payFailed => 'Failed to create payment.';

  @override
  String pkg_expiresAt(String time) {
    return 'Expires at $time';
  }

  @override
  String get pkg_subtotal => 'Subtotal';

  @override
  String get pkg_discount => 'Discount';

  @override
  String get pkg_tax => 'Tax';

  @override
  String get pkg_tripStatusTitle => 'Trip status';

  @override
  String get pkg_tripPlanning => 'Planning';

  @override
  String get pkg_tripReady => 'Ready';

  @override
  String get pkg_tripInProgress => 'In progress';

  @override
  String get pkg_tripCompleted => 'Completed';

  @override
  String get pkg_tripCancelled => 'Cancelled';
}

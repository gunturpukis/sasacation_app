import 'package:sasacation/utils/json_helper.dart';

/// Model untuk domain paket travel traveler-facing (`/api/traveler/*`).
///
/// Semua nilai uang dari backend adalah NUMERIC (dikirim `pg` sebagai String),
/// jadi wajib diparse lewat [parseDouble]. Harga adalah nilai server — jangan
/// menghitung ulang total yang ditagih di client.

DateTime? _parseDate(dynamic v) {
  if (v == null) return null;
  return DateTime.tryParse('$v');
}

String? _str(dynamic v) {
  if (v == null) return null;
  final s = '$v';
  return s.isEmpty ? null : s;
}

class TravelPackage {
  final String id;
  final String organizationId;
  final String? organizationName;
  final String? organizationSlug;
  final String title;
  final String? slug;
  final String? description;
  final String? destination;
  final String status;
  final int? durationDays;
  final double basePrice;
  final String currency;
  final int? bookingCutoffDays;
  final String? cancellationPolicy;
  final String? coverImage;
  final DateTime? publishedAt;
  final DateTime? createdAt;

  const TravelPackage({
    required this.id,
    required this.organizationId,
    this.organizationName,
    this.organizationSlug,
    required this.title,
    this.slug,
    this.description,
    this.destination,
    required this.status,
    this.durationDays,
    required this.basePrice,
    required this.currency,
    this.bookingCutoffDays,
    this.cancellationPolicy,
    this.coverImage,
    this.publishedAt,
    this.createdAt,
  });

  factory TravelPackage.fromJson(Map<String, dynamic> json) {
    return TravelPackage(
      id: '${json['id']}',
      organizationId: '${json['organization_id']}',
      organizationName: _str(json['organization_name']),
      organizationSlug: _str(json['organization_slug']),
      title: _str(json['title']) ?? '',
      slug: _str(json['slug']),
      description: _str(json['description']),
      destination: _str(json['destination']),
      status: _str(json['status']) ?? 'draft',
      durationDays: json['duration_days'] == null
          ? null
          : parseInt(json['duration_days']),
      basePrice: parseDouble(json['base_price']),
      currency: _str(json['currency']) ?? 'IDR',
      bookingCutoffDays: json['booking_cutoff_days'] == null
          ? null
          : parseInt(json['booking_cutoff_days']),
      cancellationPolicy: _str(json['cancellation_policy']),
      coverImage: _str(json['cover_image']),
      publishedAt: _parseDate(json['published_at']),
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class PackageActivity {
  final String id;
  final String packageDayId;
  final String? time;
  final String title;
  final String? description;
  final String? location;
  final int sortOrder;

  const PackageActivity({
    required this.id,
    required this.packageDayId,
    this.time,
    required this.title,
    this.description,
    this.location,
    this.sortOrder = 0,
  });

  factory PackageActivity.fromJson(Map<String, dynamic> json) {
    return PackageActivity(
      id: '${json['id']}',
      packageDayId: '${json['package_day_id']}',
      time: _str(json['time']),
      title: _str(json['title']) ?? '',
      description: _str(json['description']),
      location: _str(json['location']),
      sortOrder: parseInt(json['sort_order']),
    );
  }
}

class PackageItineraryDay {
  final String id;
  final int dayNumber;
  final String? title;
  final String? description;
  final List<PackageActivity> activities;

  const PackageItineraryDay({
    required this.id,
    required this.dayNumber,
    this.title,
    this.description,
    this.activities = const [],
  });

  factory PackageItineraryDay.fromJson(Map<String, dynamic> json) {
    final rawActs = json['activities'];
    return PackageItineraryDay(
      id: '${json['id']}',
      dayNumber: parseInt(json['day_number']),
      title: _str(json['title']),
      description: _str(json['description']),
      activities: rawActs is List
          ? rawActs
              .whereType<Map>()
              .map((e) => PackageActivity.fromJson(
                    Map<String, dynamic>.from(e),
                  ))
              .toList()
          : const [],
    );
  }
}

class PackageMedia {
  final String id;
  final String packageId;
  final String storageKey;
  final String? altText;
  final int sortOrder;

  const PackageMedia({
    required this.id,
    required this.packageId,
    required this.storageKey,
    this.altText,
    this.sortOrder = 0,
  });

  factory PackageMedia.fromJson(Map<String, dynamic> json) {
    return PackageMedia(
      id: '${json['id']}',
      packageId: '${json['package_id']}',
      storageKey: _str(json['storage_key']) ?? '',
      altText: _str(json['alt_text']),
      sortOrder: parseInt(json['sort_order']),
    );
  }
}

class Departure {
  final String id;
  final String packageId;
  final DateTime? departureAt;
  final DateTime? returnAt;
  final int capacity;
  final int seatsTaken;
  final int seatsAvailable;
  final double unitPrice;
  final String currency;
  final DateTime? bookingOpenAt;
  final DateTime? bookingCloseAt;
  final String status;

  const Departure({
    required this.id,
    required this.packageId,
    this.departureAt,
    this.returnAt,
    required this.capacity,
    required this.seatsTaken,
    required this.seatsAvailable,
    required this.unitPrice,
    required this.currency,
    this.bookingOpenAt,
    this.bookingCloseAt,
    required this.status,
  });

  bool get isBookable {
    final now = DateTime.now();
    if (status != 'scheduled' && status != 'open') return false;
    if (departureAt == null || !departureAt!.isAfter(now)) return false;
    if (bookingOpenAt != null && now.isBefore(bookingOpenAt!)) return false;
    if (bookingCloseAt != null && now.isAfter(bookingCloseAt!)) return false;
    return seatsAvailable > 0;
  }

  factory Departure.fromJson(Map<String, dynamic> json) {
    return Departure(
      id: '${json['id']}',
      packageId: '${json['package_id']}',
      departureAt: _parseDate(json['departure_at']),
      returnAt: _parseDate(json['return_at']),
      capacity: parseInt(json['capacity']),
      seatsTaken: parseInt(json['seats_taken']),
      seatsAvailable: parseInt(json['seats_available']),
      unitPrice: parseDouble(json['unit_price']),
      currency: _str(json['currency']) ?? 'IDR',
      bookingOpenAt: _parseDate(json['booking_open_at']),
      bookingCloseAt: _parseDate(json['booking_close_at']),
      status: _str(json['status']) ?? 'scheduled',
    );
  }
}

class PackageDetail {
  final TravelPackage package;
  final List<PackageMedia> media;
  final List<String> inclusions;
  final List<String> exclusions;
  final List<PackageItineraryDay> itinerary;
  final List<Departure> departures;

  const PackageDetail({
    required this.package,
    this.media = const [],
    this.inclusions = const [],
    this.exclusions = const [],
    this.itinerary = const [],
    this.departures = const [],
  });

  factory PackageDetail.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> mapsOf(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    List<String> contentsOf(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => _str(Map<String, dynamic>.from(e)['content']) ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
    }

    return PackageDetail(
      package: TravelPackage.fromJson(
        Map<String, dynamic>.from(json['package'] as Map? ?? const {}),
      ),
      media: mapsOf(json['media']).map(PackageMedia.fromJson).toList(),
      inclusions: contentsOf(json['inclusions']),
      exclusions: contentsOf(json['exclusions']),
      itinerary: mapsOf(json['itinerary'])
          .map(PackageItineraryDay.fromJson)
          .toList(),
      departures: mapsOf(json['departures']).map(Departure.fromJson).toList(),
    );
  }
}

class PackageBooking {
  final String id;
  final String organizationId;
  final String departureId;
  final String? travelerUserId;
  final String bookingCode;
  final String status;
  final int participantCount;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final String currency;
  final DateTime? expiresAt;
  final DateTime? createdAt;
  final DateTime? departureAt;
  final DateTime? returnAt;
  final String? packageId;
  final String? packageTitle;
  final String? destination;

  const PackageBooking({
    required this.id,
    required this.organizationId,
    required this.departureId,
    this.travelerUserId,
    required this.bookingCode,
    required this.status,
    required this.participantCount,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.currency,
    this.expiresAt,
    this.createdAt,
    this.departureAt,
    this.returnAt,
    this.packageId,
    this.packageTitle,
    this.destination,
  });

  factory PackageBooking.fromJson(Map<String, dynamic> json) {
    return PackageBooking(
      id: '${json['id']}',
      organizationId: '${json['organization_id']}',
      departureId: '${json['departure_id']}',
      travelerUserId: _str(json['traveler_user_id']),
      bookingCode: _str(json['booking_code']) ?? '',
      status: _str(json['status']) ?? 'pending',
      participantCount: parseInt(json['participant_count']),
      subtotal: parseDouble(json['subtotal']),
      discount: parseDouble(json['discount']),
      tax: parseDouble(json['tax']),
      total: parseDouble(json['total']),
      currency: _str(json['currency']) ?? 'IDR',
      expiresAt: _parseDate(json['expires_at']),
      createdAt: _parseDate(json['created_at']),
      departureAt: _parseDate(json['departure_at']),
      returnAt: _parseDate(json['return_at']),
      packageId: _str(json['package_id']),
      packageTitle: _str(json['package_title']),
      destination: _str(json['destination']),
    );
  }
}

class BookingParticipant {
  final String id;
  final String fullName;
  final String? email;
  final String? phone;
  final String? identityNumber;
  final String? specialRequests;

  const BookingParticipant({
    required this.id,
    required this.fullName,
    this.email,
    this.phone,
    this.identityNumber,
    this.specialRequests,
  });

  factory BookingParticipant.fromJson(Map<String, dynamic> json) {
    return BookingParticipant(
      id: '${json['id']}',
      fullName: _str(json['full_name']) ?? '',
      email: _str(json['email']),
      phone: _str(json['phone']),
      identityNumber: _str(json['identity_number']),
      specialRequests: _str(json['special_requests']),
    );
  }
}

/// Input peserta saat membuat booking (dikirim ke server).
class ParticipantInput {
  final String fullName;
  final String? email;
  final String? phone;
  final String? identityNumber;
  final String? specialRequests;

  const ParticipantInput({
    required this.fullName,
    this.email,
    this.phone,
    this.identityNumber,
    this.specialRequests,
  });

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        if (email != null && email!.isNotEmpty) 'email': email,
        if (phone != null && phone!.isNotEmpty) 'phone': phone,
        if (identityNumber != null && identityNumber!.isNotEmpty)
          'identity_number': identityNumber,
        if (specialRequests != null && specialRequests!.isNotEmpty)
          'special_requests': specialRequests,
      };
}

class PackagePaymentAttempt {
  final String id;
  final String? bookingId;
  final String provider;
  final String? providerOrderId;
  final String status;
  final double amount;
  final String currency;
  final String? snapToken;
  final String? redirectUrl;
  final DateTime? expiresAt;
  final DateTime? paidAt;
  final DateTime? createdAt;

  const PackagePaymentAttempt({
    required this.id,
    this.bookingId,
    required this.provider,
    this.providerOrderId,
    required this.status,
    required this.amount,
    required this.currency,
    this.snapToken,
    this.redirectUrl,
    this.expiresAt,
    this.paidAt,
    this.createdAt,
  });

  factory PackagePaymentAttempt.fromJson(Map<String, dynamic> json) {
    return PackagePaymentAttempt(
      id: '${json['id']}',
      bookingId: _str(json['booking_id']),
      provider: _str(json['provider']) ?? 'midtrans',
      providerOrderId: _str(json['provider_order_id']),
      status: _str(json['status']) ?? 'pending',
      amount: parseDouble(json['amount']),
      currency: _str(json['currency']) ?? 'IDR',
      snapToken: _str(json['snap_token']),
      redirectUrl: _str(json['redirect_url']),
      expiresAt: _parseDate(json['expires_at']),
      paidAt: _parseDate(json['paid_at']),
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class PackageTripStatus {
  final String id;
  final String status;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;

  const PackageTripStatus({
    required this.id,
    required this.status,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
  });

  factory PackageTripStatus.fromJson(Map<String, dynamic> json) {
    return PackageTripStatus(
      id: '${json['id']}',
      status: _str(json['status']) ?? 'planning',
      startedAt: _parseDate(json['started_at']),
      completedAt: _parseDate(json['completed_at']),
      cancelledAt: _parseDate(json['cancelled_at']),
    );
  }
}

/// Info read-only perjalanan (trip operations) untuk booking traveler.
/// `trip` null bila operator belum membuat trip untuk departure tersebut.
class PackageBookingTrip {
  final String bookingId;
  final String bookingStatus;
  final PackageTripStatus? trip;

  const PackageBookingTrip({
    required this.bookingId,
    required this.bookingStatus,
    this.trip,
  });

  factory PackageBookingTrip.fromJson(Map<String, dynamic> json) {
    final rawTrip = json['trip'];
    return PackageBookingTrip(
      bookingId: '${json['booking_id']}',
      bookingStatus: _str(json['booking_status']) ?? '',
      trip: rawTrip is Map
          ? PackageTripStatus.fromJson(Map<String, dynamic>.from(rawTrip))
          : null,
    );
  }
}

class PackageBookingDetail {
  final PackageBooking booking;
  final List<BookingParticipant> participants;
  final List<dynamic> history;
  final List<PackagePaymentAttempt> payments;

  const PackageBookingDetail({
    required this.booking,
    this.participants = const [],
    this.history = const [],
    this.payments = const [],
  });

  factory PackageBookingDetail.fromJson(Map<String, dynamic> json) {
    final rawParticipants = json['participants'];
    final rawPayments = json['payments'];
    return PackageBookingDetail(
      booking: PackageBooking.fromJson(
        Map<String, dynamic>.from(json['booking'] as Map? ?? const {}),
      ),
      participants: rawParticipants is List
          ? rawParticipants
              .whereType<Map>()
              .map((e) =>
                  BookingParticipant.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      history: json['history'] is List ? json['history'] as List : const [],
      payments: rawPayments is List
          ? rawPayments
              .whereType<Map>()
              .map((e) => PackagePaymentAttempt.fromJson(
                    Map<String, dynamic>.from(e),
                  ))
              .toList()
          : const [],
    );
  }
}

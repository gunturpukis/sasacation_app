import 'package:flutter_test/flutter_test.dart';
import 'package:sasacation/data/model/package_model.dart';

void main() {
  group('TravelPackage.fromJson', () {
    test('parses pg numeric/string fields and organization', () {
      final p = TravelPackage.fromJson({
        'id': 'pkg-1',
        'organization_id': 'org-1',
        'organization_name': 'Operator A',
        'title': '3D2N Lombok',
        'destination': 'Lombok',
        'status': 'published',
        'duration_days': '3',
        'base_price': '1500000.00',
        'currency': 'IDR',
        'cover_image': 'key.jpg',
        'published_at': '2030-01-01T00:00:00.000Z',
      });

      expect(p.title, '3D2N Lombok');
      expect(p.durationDays, 3);
      expect(p.basePrice, 1500000.0);
      expect(p.currency, 'IDR');
      expect(p.coverImage, 'key.jpg');
      expect(p.organizationName, 'Operator A');
      expect(p.publishedAt, isNotNull);
    });
  });

  group('Departure', () {
    test('computes bookable from window/seats', () {
      final d = Departure.fromJson({
        'id': 'dep-1',
        'package_id': 'pkg-1',
        'departure_at': '2030-08-01T08:00:00.000Z',
        'return_at': '2030-08-03T18:00:00.000Z',
        'capacity': '10',
        'seats_taken': '3',
        'seats_available': '7',
        'unit_price': '1500000.00',
        'currency': 'IDR',
        'status': 'open',
      });

      expect(d.capacity, 10);
      expect(d.seatsAvailable, 7);
      expect(d.unitPrice, 1500000.0);
      expect(d.isBookable, isTrue);
    });

    test('not bookable when full', () {
      final d = Departure.fromJson({
        'id': 'dep-2',
        'package_id': 'pkg-1',
        'departure_at': '2030-08-01T08:00:00.000Z',
        'capacity': '2',
        'seats_taken': '2',
        'seats_available': '0',
        'unit_price': '500000',
        'status': 'open',
      });
      expect(d.isBookable, isFalse);
    });
  });

  group('PackageDetail.fromJson', () {
    test('parses nested media, itinerary and departures', () {
      final detail = PackageDetail.fromJson({
        'package': {
          'id': 'pkg-1',
          'organization_id': 'org-1',
          'title': 'Paket',
          'status': 'published',
          'base_price': '1000000.00',
          'currency': 'IDR',
        },
        'media': [
          {'id': 'm1', 'package_id': 'pkg-1', 'storage_key': 'a.jpg', 'sort_order': '0'}
        ],
        'inclusions': [
          {'content': 'Hotel'},
          {'content': 'Transport'},
        ],
        'exclusions': [
          {'content': 'Tiket pesawat'},
        ],
        'itinerary': [
          {
            'id': 'd1',
            'day_number': '1',
            'title': 'Hari 1',
            'activities': [
              {
                'id': 'a1',
                'package_day_id': 'd1',
                'title': 'Kedatangan',
                'sort_order': '0'
              }
            ],
          }
        ],
        'departures': [
          {
            'id': 'dep-1',
            'package_id': 'pkg-1',
            'departure_at': '2030-08-01T08:00:00.000Z',
            'capacity': '10',
            'seats_taken': '0',
            'seats_available': '10',
            'unit_price': '1000000',
            'status': 'open',
          }
        ],
      });

      expect(detail.package.id, 'pkg-1');
      expect(detail.media.single.storageKey, 'a.jpg');
      expect(detail.inclusions, ['Hotel', 'Transport']);
      expect(detail.exclusions, ['Tiket pesawat']);
      expect(detail.itinerary.single.dayNumber, 1);
      expect(detail.itinerary.single.activities.single.title, 'Kedatangan');
      expect(detail.departures.single.seatsAvailable, 10);
    });
  });

  group('Backend traveler contract fixture', () {
    test('departure list row shape parses', () {
      final row = {
        'id': '55555555-5555-4555-8555-555555555555',
        'package_id': '11111111-1111-4111-8111-111111111111',
        'departure_at': '2030-10-18T08:00:00.000Z',
        'return_at': '2030-10-21T14:00:00.000Z',
        'capacity': 12,
        'seats_taken': 2,
        'seats_available': 10,
        'unit_price': '4500000.00',
        'currency': 'IDR',
        'booking_open_at': null,
        'booking_close_at': null,
        'status': 'open',
      };
      final d = Departure.fromJson(row);
      expect(d.capacity, 12);
      expect(d.seatsTaken, 2);
      expect(d.seatsAvailable, 10);
      expect(d.unitPrice, 4500000.0);
      expect(d.isBookable, isTrue);
    });

    test('booking detail envelope parses booking + participants + payments', () {
      final data = {
        'booking': {
          'id': 'b1',
          'organization_id': 'org-1',
          'departure_id': 'dep-1',
          'traveler_user_id': 'u1',
          'booking_code': 'PKG-ABC-1',
          'status': 'confirmed',
          'participant_count': 2,
          'subtotal': '9000000.00',
          'discount': '0',
          'tax': '0',
          'total': '9000000.00',
          'currency': 'IDR',
          'departure_at': '2030-10-18T08:00:00.000Z',
          'return_at': '2030-10-21T14:00:00.000Z',
          'package_id': 'pkg-1',
          'package_title': 'Komodo Sailing 4D3N',
          'destination': 'Labuan Bajo',
        },
        'participants': [
          {'id': 'p1', 'full_name': 'Andi', 'identity_number': '3171040001'}
        ],
        'history': [],
        'payments': [
          {
            'id': 'pay-1',
            'provider': 'midtrans',
            'status': 'settlement',
            'amount': '9000000.00',
            'currency': 'IDR',
            'paid_at': '2030-10-01T09:00:00.000Z',
          }
        ],
      };
      final detail = PackageBookingDetail.fromJson(Map<String, dynamic>.from(data));
      expect(detail.booking.bookingCode, 'PKG-ABC-1');
      expect(detail.booking.status, 'confirmed');
      expect(detail.participants.single.fullName, 'Andi');
      expect(detail.payments.single.status, 'settlement');
    });

    test('detail envelope itinerary + flat organization parses', () {
      // Shape confirmed against sasacation_backend@main travelerPackagesController.
      final envelope = {
        'success': true,
        'data': {
          'package': {
            'id': '11111111-1111-4111-8111-111111111111',
            'organization_id': '22222222-2222-4222-8222-222222222222',
            'organization_name': 'Nusa Bahari Tours',
            'organization_slug': 'nusa-bahari-tours',
            'organization_status': 'active',
            'title': 'Komodo Sailing 4D3N',
            'status': 'published',
            'base_price': '4500000.00',
            'currency': 'IDR',
          },
          'media': [],
          'inclusions': [],
          'exclusions': [],
          'itinerary': [
            {
              'id': '33333333-3333-4333-8333-333333333333',
              'package_id': '11111111-1111-4111-8111-111111111111',
              'day_number': 1,
              'title': 'Tiba di Labuan Bajo',
              'description': 'Check-in dan briefing',
              'activities': [
                {
                  'id': '44444444-4444-4444-8444-444444444444',
                  'package_day_id': '33333333-3333-4333-8333-333333333333',
                  'time': '09:00',
                  'title': 'Jemput bandara',
                  'sort_order': 0,
                }
              ],
            }
          ],
          'departures': [
            {
              'id': '55555555-5555-4555-8555-555555555555',
              'package_id': '11111111-1111-4111-8111-111111111111',
              'departure_at': '2030-10-18T08:00:00.000Z',
              'return_at': '2030-10-21T14:00:00.000Z',
              'capacity': 12,
              'seats_taken': 2,
              'seats_available': 10,
              'unit_price': '4500000.00',
              'currency': 'IDR',
              'status': 'open',
            }
          ],
        },
      };

      final raw = envelope['data'] as Map<String, dynamic>;
      final detail = PackageDetail.fromJson(raw);
      expect(detail.package.organizationName, 'Nusa Bahari Tours');
      expect(detail.package.organizationSlug, 'nusa-bahari-tours');
      expect(detail.itinerary.single.activities.single.title, 'Jemput bandara');
      expect(detail.departures.single.seatsAvailable, 10);
      expect(detail.departures.single.unitPrice, 4500000.0);
    });
  });

  group('PackageBooking / ParticipantInput', () {
    test('parses booking money fields', () {
      final b = PackageBooking.fromJson({
        'id': 'b1',
        'organization_id': 'org-1',
        'departure_id': 'dep-1',
        'traveler_user_id': 'u1',
        'booking_code': 'PKGT-1',
        'status': 'pending',
        'participant_count': '2',
        'subtotal': '2000000.00',
        'discount': '0',
        'tax': '0',
        'total': '2000000.00',
        'currency': 'IDR',
        'departure_at': '2030-08-01T08:00:00.000Z',
      });

      expect(b.participantCount, 2);
      expect(b.total, 2000000.0);
      expect(b.currency, 'IDR');
      expect(b.departureAt, isNotNull);
    });

    test('ParticipantInput.toJson omits empty optional fields', () {
      const input = ParticipantInput(fullName: 'Budi');
      expect(input.toJson(), {'full_name': 'Budi'});

      const full = ParticipantInput(
        fullName: 'Ani',
        email: 'ani@example.com',
        phone: '0812',
      );
      expect(full.toJson(), {
        'full_name': 'Ani',
        'email': 'ani@example.com',
        'phone': '0812',
      });
    });
  });

  group('PackagePaymentAttempt', () {
    test('parses Snap attempt fields', () {
      final a = PackagePaymentAttempt.fromJson({
        'id': 'pay-1',
        'provider': 'midtrans',
        'provider_order_id': 'PKGPAY-1',
        'status': 'pending',
        'amount': '2000000.00',
        'currency': 'IDR',
        'snap_token': 'mock-token',
        'redirect_url': 'https://example.com/pay',
        'expires_at': '2030-01-01T00:00:00.000Z',
        'paid_at': null,
      });

      expect(a.providerOrderId, 'PKGPAY-1');
      expect(a.status, 'pending');
      expect(a.amount, 2000000.0);
      expect(a.snapToken, 'mock-token');
      expect(a.redirectUrl, 'https://example.com/pay');
      expect(a.expiresAt, isNotNull);
      expect(a.paidAt, isNull);
    });
  });

  group('PackageBookingTrip.fromJson', () {
    test('trip null saat operator belum membuat trip', () {
      final t = PackageBookingTrip.fromJson({
        'booking_id': 'bk-1',
        'booking_status': 'confirmed',
        'departure': {'id': 'dep-1'},
        'trip': null,
      });

      expect(t.bookingId, 'bk-1');
      expect(t.bookingStatus, 'confirmed');
      expect(t.trip, isNull);
    });

    test('parses status trip dan timestamp opsional', () {
      final t = PackageBookingTrip.fromJson({
        'booking_id': 'bk-1',
        'booking_status': 'confirmed',
        'trip': {
          'id': 'trip-1',
          'status': 'in_progress',
          'started_at': '2030-08-01T08:00:00.000Z',
          'completed_at': null,
        },
      });

      expect(t.trip, isNotNull);
      expect(t.trip!.id, 'trip-1');
      expect(t.trip!.status, 'in_progress');
      expect(t.trip!.startedAt, isNotNull);
      expect(t.trip!.completedAt, isNull);
    });
  });
}

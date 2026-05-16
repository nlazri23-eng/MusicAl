import '../models/user.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DEV MODE — flip to false (or delete this block) before shipping to production.
// ─────────────────────────────────────────────────────────────────────────────
const bool kDevMode = true;

/// Hardcoded mock users for each role. Used exclusively by DevQuickLogin.
/// None of these are referenced in production code paths.
class DevUsers {
  DevUsers._();

  static const RegisteredUser regularUser = RegisteredUser(
    userId: 'dev-user-001',
    fullName: 'Alex Johnson',
    email: 'user@crowdj.dev',
    phone: '+1 555 0001',
    username: 'alexj',
  );

  static const BusinessOwner businessOwner = BusinessOwner(
    userId: 'dev-owner-001',
    fullName: 'Sarah Mitchell',
    email: 'business@crowdj.dev',
    phone: '+1 555 0002',
    username: 'sarahm',
    businessId: 'dev-business-001',
  );

  static const EventOrganizer eventOrganizer = EventOrganizer(
    userId: 'dev-organizer-001',
    fullName: 'Jamie Rivera',
    email: 'events@crowdj.dev',
    phone: '+1 555 0004',
    username: 'jamier',
    organizationName: 'Dev Events Co.',
  );

  static const PlatformAdmin admin = PlatformAdmin(
    userId: 'dev-admin-001',
    fullName: 'CrowDJ Admin',
    email: 'admin@crowdj.dev',
    phone: '+1 555 0003',
    username: 'crowdj_admin',
  );
}

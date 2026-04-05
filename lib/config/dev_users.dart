import '../models/user.dart';

/// Static mock users for development only.
/// These are never used in release builds.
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

  static const PlatformAdmin admin = PlatformAdmin(
    userId: 'dev-admin-001',
    fullName: 'CrowDJ Admin',
    email: 'admin@crowdj.dev',
    phone: '+1 555 0003',
    username: 'crowdj_admin',
  );
}

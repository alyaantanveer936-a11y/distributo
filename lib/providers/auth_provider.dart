import 'package:flutter_riverpod/legacy.dart';

// This provider holds the adminId of the currently logged-in user's organization.
// If the user is an Admin, it is their uid.
// If the user is a Salesman, it is their admin's uid.
final currentAdminIdProvider = StateProvider<String?>((ref) => null);

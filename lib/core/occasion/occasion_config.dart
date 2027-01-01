import '../../models/occasion.dart';

/// Occasions can come from two places:
///
/// 1. the `occasions` table in the pharmacy's Supabase project, which is what
///    he edits from the dashboard without touching the app, and
/// 2. this file, for an occasion that has to be there even with no connection.
///
/// Both are optional. Empty list plus no rows means the app looks exactly as
/// it does today.
class OccasionConfig {
  OccasionConfig._();

  /// Add an occasion here only if it must work offline. Example:
  ///
  ///   Occasion(
  ///     id: 'ramadan-2027',
  ///     nameAr: 'رمضان كريم',
  ///     messageAr: 'كل عام وأنتم بخير',
  ///     startsOn: DateTime(2027, 2, 18),
  ///     endsOn: DateTime(2027, 3, 19),
  ///   ),
  static const List<Occasion> local = <Occasion>[];

  /// Rows are fetched only for today's window, so this is a small list.
  static const String table = 'occasions';
}

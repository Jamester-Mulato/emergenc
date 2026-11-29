import 'healthcare_data.dart';
import 'supabase_healthcare_repository.dart';

/// Configured read/write path for facilities and assistance.
///
/// Both values must be provided at build time for the live path:
///   --dart-define=SUPABASE_URL=...
///   --dart-define=SUPABASE_ANON_KEY=...
///
/// Otherwise the in-memory sample repository is used and every screen can tell
/// the difference through [HealthcareRepository.isSampleData].
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// The LGU console is a sample workspace in this build. It is deliberately a
/// separate instance from the citizen read path so an officer always sees
/// drafts and candidates, and so a "published" confirmation means something.
final SampleHealthcareRepository sampleHealthcareRepository =
    SampleHealthcareRepository();

final HealthcareRepository healthcareRepository =
    (_supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty)
    ? SupabaseHealthcareRepository(
        baseUrl: _supabaseUrl,
        anonKey: _supabaseAnonKey,
      )
    : SampleHealthcareRepository();

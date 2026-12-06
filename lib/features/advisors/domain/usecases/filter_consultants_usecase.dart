import 'package:naseh_digital/features/advisors/domain/entities/consultant.dart';

/// Pure search over a list of consultants by name.
class FilterConsultantsUseCase {
  const FilterConsultantsUseCase();

  List<Consultant> call(List<Consultant> all, String query) {
    final text = query.trim();
    if (text.isEmpty) return all;
    return all.where((c) => c.name.contains(text)).toList();
  }
}

import 'package:collection/collection.dart';
import 'package:splice_ui/extensions.dart';

extension SortedByName<T> on Iterable<T> {
  /// Ordered as in a list of names, where case and accents do not matter.
  List<T> sortedByName(String Function(T item) nameOf) {
    return sortedBy((item) => nameOf(item).removeDiacritics().toLowerCase());
  }
}

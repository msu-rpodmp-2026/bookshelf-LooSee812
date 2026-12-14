import 'package:bookshelf_console/models/book.dart';
import 'package:bookshelf_console/models/library_item.dart';
import 'package:bookshelf_console/models/searchable.dart';

class Library<T extends LibraryItem> {
  final List<T> _items = [];

  List<T> get items => List.unmodifiable(_items);
  int get count => _items.length;

  void add(T item) {
    if (!_items.contains(item)) {
      _items.add(item);
    }
  }

  bool remove(T item) => _items.remove(item);

  T? findByTitle(String title) {
    for (final item in _items) {
      if (item.title.toLowerCase() == title.toLowerCase()) return item;
    }
    return null;
  }

  Iterable<T> search(String query) {
    return _items.where((item) {
      if (item is Searchable) {
        return (item as Searchable).matches(query);
      }
      return false;
    });
  }

  Iterable<T> where(bool Function(T) test) => _items.where(test);

  Map<String, int> countByGenre() {
    final map = <String, int>{};
    for (final item in _items) {
      if (item is Book) {
        for (final g in item.genres) {
          map[g] = (map[g] ?? 0) + 1;
        }
      }
    }
    return map;
  }

  Library<T> operator +(Library<T> other) {
    final result = Library<T>();
    for (final i in _items) {
      result.add(i);
    }
    for (final i in other._items) {
      result.add(i);
    }
    return result;
  }
}

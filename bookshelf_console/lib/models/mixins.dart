import 'package:bookshelf_console/models/book.dart';

mixin Rateable {
  double _sum = 0;
  int _count = 0;

  double get averageRating => _count == 0 ? 0 : _sum / _count;
  int get votesCount => _count;

  void vote(double value) {
    if (value < 0 || value > 5 || !value.isFinite) {
      throw ArgumentError('Оценка должна быть от 0 до 5');
    }
    _sum += value;
    _count++;
  }
}

mixin Loggable {
  void log(String message) {
    final now = DateTime.now().toIso8601String();
    print('[$now] $message');
  }
}

mixin Borrowable on Book {
  DateTime? _dueDate;

  bool get isBorrowed => _dueDate != null;
  DateTime? get dueDate => _dueDate;

  void borrow(int days) {
    if (days <= 0) throw ArgumentError('Срок должен быть > 0');
    _dueDate = DateTime.now().add(Duration(days: days));
    print(
      'Книга «$title» выдана на $days дн. до ${_dueDate.toString().substring(0, 10)}',
    );
  }

  void giveBack() {
    _dueDate = null;
    print('Книга «$title» возвращена.');
  }
}

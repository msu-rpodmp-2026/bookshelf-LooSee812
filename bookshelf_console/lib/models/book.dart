import 'package:bookshelf_console/models/exportable.dart';
import 'package:bookshelf_console/models/library_item.dart';
import 'package:bookshelf_console/models/mixins.dart';
import 'package:bookshelf_console/models/reading_status.dart';
import 'package:bookshelf_console/models/searchable.dart';

class Book extends LibraryItem
    implements Searchable, Exportable, Comparable<Book> {
  @override
  final String title;
  final String author;
  final int year;
  final int pages;
  final Set<String> genres;
  final ReadingStatus status;
  double? _rating;

  Book({
    required this.title,
    required this.author,
    this.year = 2000,
    this.pages = 100,
    Set<String>? genres,
    this.status = ReadingStatus.planned,
    double? rating,
  }) : genres = genres ?? {},
       _rating = rating {
    if (rating != null) {
      _validateRating(rating);
    }
  }

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    title: json['title'] as String,
    author: json['author'] as String,
    year: json['year'] as int? ?? 2000,
    pages: json['pages'] as int? ?? 100,
    genres: (json['genres'] as List?)?.cast<String>().toSet(),
    status: ReadingStatus.fromName(json['status'] as String? ?? 'planned'),
    rating: (json['rating'] as num?)?.toDouble(),
  );

  static void _validateRating(double value) {
    if (value < 0 || value > 5 || !value.isFinite) {
      throw ArgumentError('Рейтинг должен быть от 0 до 5');
    }
  }

  double? get rating => _rating;
  bool get isRated => _rating != null;

  set rating(double? value) {
    if (value == null) {
      _rating = null;
      return;
    }
    _validateRating(value);
    _rating = value;
  }

  String get shortTitle =>
      title.length <= 20 ? title : '${title.substring(0, 17)}...';

  double get readingHours => pages / 50;

  int get age => DateTime.now().year - year;

  @override
  String describe() =>
      '«$title» — $author, $year, $pages стр. [${status.label}]';

  @override
  bool matches(String query) {
    final q = query.toLowerCase();
    if (title.toLowerCase().contains(q)) return true;
    if (author.toLowerCase().contains(q)) return true;
    return genres.any((g) => g.toLowerCase().contains(q));
  }

  @override
  Map<String, dynamic> toJson() => {
    'title': title,
    'author': author,
    'year': year,
    'pages': pages,
    'genres': genres.toList(),
    'status': status.name,
    'rating': _rating,
  };

  @override
  String toString() => describe();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book &&
          runtimeType == other.runtimeType &&
          title == other.title &&
          author == other.author &&
          year == other.year;

  @override
  int get hashCode => Object.hash(title, author, year);

  @override
  int compareTo(Book other) => title.compareTo(other.title);

  Book copyWith({
    String? title,
    String? author,
    int? year,
    int? pages,
    Set<String>? genres,
    ReadingStatus? status,
    double? rating,
  }) => Book(
    title: title ?? this.title,
    author: author ?? this.author,
    year: year ?? this.year,
    pages: pages ?? this.pages,
    genres: genres ?? {...this.genres},
    status: status ?? this.status,
    rating: rating ?? _rating,
  );
}

class PaperBook extends Book with Rateable, Loggable, Borrowable {
  final String shelf;

  PaperBook({
    required super.title,
    required super.author,
    super.year,
    super.pages,
    super.genres,
    super.status,
    super.rating,
    this.shelf = 'A1',
  });

  @override
  String describe() =>
      '«$title» — бумажная, полка $shelf${isBorrowed ? " (выдана)" : ""}';
}

class EBook extends Book {
  final String format;
  final double sizeMb;

  EBook({
    required super.title,
    required super.author,
    super.year,
    super.pages,
    super.genres,
    super.status,
    super.rating,
    this.format = 'pdf',
    this.sizeMb = 1.0,
  });

  @override
  String describe() =>
      '«$title» — электронная ($format, ${sizeMb.toStringAsFixed(1)} МБ)';
}

class AudioBook extends Book {
  final Duration duration;
  final String narrator;

  AudioBook({
    required super.title,
    required super.author,
    required this.duration,
    required this.narrator,
    super.year,
    super.pages,
    super.genres,
    super.status,
    super.rating,
  });

  @override
  double get readingHours => duration.inMinutes / 60;

  @override
  String describe() =>
      '«$title» — аудиокнига, читает $narrator, ${duration.inMinutes} мин.';
}

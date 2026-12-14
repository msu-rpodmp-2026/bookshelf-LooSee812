import 'dart:convert';
import 'dart:io';

// Чтение строки в UTF-8; возвращает null при EOF (закрытии потока)
String? readLine() => stdin.readLineSync(encoding: utf8);

// Завершение при EOF с понятным сообщением
Never exitOnEof() {
  print('\nВвод закрыт (EOF). Завершение работы.');
  exit(0);
}

// ==================== ЗАДАНИЕ 1. Структура данных ====================
typedef Book = Map<String, Object?>;

final List<Book> library = [
  {
    'title': 'Основы Dart',
    'author': 'С. А. Чернышев',
    'year': 2024,
    'pages': 521,
    'genre': 'учебник',
    'read': true,
  },
  {
    'title': 'Flutter на практике',
    'author': 'Ф. Заметти',
    'year': 2020,
    'pages': 328,
    'genre': 'учебник',
    'read': false,
  },
  {
    'title': 'Мастер и Маргарита',
    'author': 'М. А. Булгаков',
    'year': 1967,
    'pages': 480,
    'genre': 'роман',
    'read': true,
  },
  {
    'title': 'Преступление и наказание',
    'author': 'Ф. М. Достоевский',
    'year': 1866,
    'pages': 608,
    'genre': 'роман',
    'read': false,
  },
  {
    'title': 'Дюна',
    'author': 'Ф. Герберт',
    'year': 1965,
    'pages': 700,
    'genre': 'фантастика',
    'read': true,
  },
  {
    'title': '1984',
    'author': 'Дж. Оруэлл',
    'year': 1949,
    'pages': 320,
    'genre': 'фантастика',
    'read': false,
  },
  {
    'title': 'Хоббит',
    'author': 'Дж. Р. Р. Толкин',
    'year': 1937,
    'pages': 310,
    'genre': 'фэнтези',
    'read': true,
  },
  {
    'title': 'Гарри Поттер и философский камень',
    'author': 'Дж. К. Роулинг',
    'year': 1997,
    'pages': 332,
    'genre': 'фэнтези',
    'read': false,
  },
  {
    'title': 'Чистый код',
    'author': 'Р. Мартин',
    'year': 2008,
    'pages': 464,
    'genre': 'учебник',
    'read': true,
  },
];

// ==================== ЗАДАНИЕ 6. Функции высшего порядка ====================
typedef BookPredicate = bool Function(Book book);

List<Book> filter(List<Book> books, BookPredicate test) =>
    books.where(test).toList();

Function makeCounter() {
  int count = 0;
  return () {
    count++;
    return count;
  };
}

// ==================== ЗАДАНИЕ 5. Надёжный ввод с обработкой EOF ====================
int askInt(String prompt, {int min = 1, int? max}) {
  int? value;
  do {
    stdout.write('$prompt: ');
    final input = readLine();
    if (input == null) exitOnEof();
    value = int.tryParse(input.trim());
    if (value == null || value < min || (max != null && value > max)) {
      final range = max == null
          ? 'целое число не меньше $min'
          : 'целое число от $min до $max';
      print('Некорректное значение. Ожидается $range.');
      value = null;
    }
  } while (value == null);
  return value;
}

bool askYesNo(String prompt) {
  while (true) {
    stdout.write('$prompt (да/нет): ');
    final input = readLine();
    if (input == null) exitOnEof();
    final ans = input.trim().toLowerCase();
    if (ans == 'да' || ans == 'д' || ans == 'yes' || ans == 'y') return true;
    if (ans == 'нет' || ans == 'н' || ans == 'no' || ans == 'n') return false;
    print('Некорректный ответ. Введите «да» или «нет».');
  }
}

String askNonEmpty(String prompt) {
  while (true) {
    stdout.write('$prompt: ');
    final input = readLine();
    if (input == null) exitOnEof();
    final value = input.trim();
    if (value.isNotEmpty) return value;
    print('Ошибка: поле не может быть пустым.');
  }
}

// ==================== ЗАДАНИЕ 3. Вывод, поиск, фильтр, сортировка ====================
void printAll(List<Book> books, {String emptyMessage = 'Ничего не найдено.'}) {
  if (books.isEmpty) {
    print(emptyMessage);
    return;
  }
  for (var i = 0; i < books.length; i++) {
    final b = books[i];
    final mark = b['read'] == true ? '✓' : '✗';
    print(
      '${i + 1}. [$mark] "${b['title']}" — ${b['author']} '
      '(${b['year']}, ${b['pages']} стр., жанр: ${b['genre']})',
    );
  }
}

List<Book> searchByField(List<Book> books, String field, String query) {
  final q = query.toLowerCase();
  return books
      .where((b) => (b[field]?.toString().toLowerCase() ?? '').contains(q))
      .toList();
}

List<Book> filterByRead(List<Book> books, bool isRead) =>
    books.where((b) => (b['read'] == true) == isRead).toList();

List<Book> sortBy(List<Book> books, String field, {bool descending = false}) {
  final copy = [...books];
  copy.sort((a, b) {
    final va = a[field];
    final vb = b[field];
    final int cmp;
    if (va is num && vb is num) {
      cmp = va.compareTo(vb);
    } else {
      cmp = (va?.toString() ?? '').compareTo(vb?.toString() ?? '');
    }
    return descending ? -cmp : cmp;
  });
  return copy;
}

List<Book> sortByYearAndTitle(List<Book> books, {bool descending = false}) {
  final copy = [...books];
  copy.sort((a, b) {
    final y = (a['year'] as int).compareTo(b['year'] as int);
    if (y != 0) return descending ? -y : y;
    final t = (a['title'] as String).compareTo(b['title'] as String);
    return descending ? -t : t;
  });
  return copy;
}

// ==================== ЗАДАНИЕ 4. Статистика ====================
void printStatistics(List<Book> books) {
  if (books.isEmpty) {
    print('Каталог пуст.');
    return;
  }

  final total = books.length;
  final readCount = books.where((b) => b['read'] == true).length;
  final totalPages = books.fold<int>(0, (sum, b) => sum + (b['pages'] as int));
  final avgPages = totalPages / total;

  final oldest = books.reduce(
    (a, b) => (a['year'] as int) < (b['year'] as int) ? a : b,
  );
  final newest = books.reduce(
    (a, b) => (a['year'] as int) > (b['year'] as int) ? a : b,
  );
  final thickest = books.reduce(
    (a, b) => (a['pages'] as int) > (b['pages'] as int) ? a : b,
  );

  final genres = books.map((b) => b['genre']).toSet();

  final genreCount = genres.fold<Map<String, int>>({}, (acc, g) {
    acc[g.toString()] = books.where((b) => b['genre'] == g).length;
    return acc;
  });

  final readPercent = (readCount / total * 100).toStringAsFixed(1);

  print('=== Статистика каталога ===');
  print('Всего книг: $total');
  print('Прочитано: $readCount ($readPercent%)');
  print('Суммарно страниц: $totalPages');
  print('Среднее количество страниц: ${avgPages.toStringAsFixed(1)}');
  print('Самая старая книга: "${oldest['title']}" (${oldest['year']})');
  print('Самая новая книга: "${newest['title']}" (${newest['year']})');
  print(
    'Самая объёмная книга: "${thickest['title']}" (${thickest['pages']} стр.)',
  );
  print('Уникальные жанры: ${genres.join(', ')}');
  print('Книг по жанрам: $genreCount');

  final hasOld = books.any((b) => (b['year'] as int) < 1950);
  final allHavePages = books.every((b) => (b['pages'] as int) > 0);
  print('Есть книги старше 1950 года: $hasOld');
  print('У всех книг указано число страниц: $allHavePages');
}

// ==================== ЗАДАНИЕ 5. Добавление и удаление ====================
void addBook(List<Book> books) {
  final title = askNonEmpty('Название книги');
  final author = askNonEmpty('Автор');
  final year = askInt('Год издания', min: 1, max: DateTime.now().year);
  final pages = askInt('Количество страниц', min: 1);
  final genre = askNonEmpty('Жанр');
  final isRead = askYesNo('Книга прочитана?');

  books.add({
    'title': title,
    'author': author,
    'year': year,
    'pages': pages,
    'genre': genre,
    'read': isRead,
  });
  print('Книга добавлена.');
}

void deleteBook(List<Book> books) {
  if (books.isEmpty) {
    print('Каталог пуст.');
    return;
  }
  printAll(books);
  final index = askInt('Номер книги для удаления', min: 1, max: books.length);
  final book = books[index - 1];
  if (askYesNo('Удалить "${book['title']}"?')) {
    books.removeAt(index - 1);
    print('Книга удалена.');
  } else {
    print('Удаление отменено.');
  }
}

// ==================== Повышенная сложность ====================
void printAsTable(List<Book> books) {
  if (books.isEmpty) {
    print('Ничего не найдено.');
    return;
  }
  print(
    '${'№'.padRight(3)}'
    '${'Название'.padRight(35)}'
    '${'Автор'.padRight(22)}'
    '${'Год'.padRight(6)}'
    '${'Стр.'.padRight(6)}'
    'Жанр',
  );
  print('-' * 95);
  for (var i = 0; i < books.length; i++) {
    final b = books[i];
    final title = (b['title'] ?? '').toString();
    final author = (b['author'] ?? '').toString();
    final year = (b['year'] ?? '').toString();
    final pages = (b['pages'] ?? '').toString();
    final genre = (b['genre'] ?? '').toString();
    print(
      '${(i + 1).toString().padRight(3)}'
      '${title.padRight(35)}'
      '${author.padRight(22)}'
      '${year.padRight(6)}'
      '${pages.padRight(6)}'
      '$genre',
    );
  }
}

String shelfFor(Book book) {
  final genre = book['genre'].toString().toLowerCase();
  final pages = book['pages'] as int;
  return switch (genre) {
    'учебник' => pages > 400 ? 'Учебная полка (толстые)' : 'Учебная полка',
    'роман' => 'Художественная полка',
    'фантастика' || 'фэнтези' => 'Фантастика и фэнтези',
    _ => 'Разное',
  };
}

// ==================== МЕНЮ ====================
void printMenu() {
  print('\n=== BookShelf: Лабораторная работа №2 ===');
  print('1. Показать весь каталог');
  print('2. Поиск по автору');
  print('3. Поиск по названию');
  print('4. Фильтр по жанру');
  print('5. Фильтр по признаку «прочитана»');
  print('6. Сортировка');
  print('7. Статистика каталога');
  print('8. Добавить книгу');
  print('9. Удалить книгу по номеру');
  print('10. Таблица каталога');
  print('11. Демонстрация функций высшего порядка');
  print('0. Выход');
}

// ==================== MAIN ====================
void main() {
  stdout.encoding = utf8;
  stderr.encoding = utf8;

  final counter = makeCounter();
  var running = true;

  while (running) {
    printMenu();
    stdout.write('> ');
    final command = readLine();
    if (command == null) {
      print('\nВвод закрыт (EOF). Завершение работы.');
      break;
    }
    counter();

    switch (command.trim()) {
      case '1':
        printAll(library);
      case '2':
        final q = askNonEmpty('Введите часть имени автора');
        printAll(searchByField(library, 'author', q));
      case '3':
        final q = askNonEmpty('Введите часть названия');
        printAll(searchByField(library, 'title', q));
      case '4':
        final g = askNonEmpty('Введите жанр');
        printAll(searchByField(library, 'genre', g));
      case '5':
        final showRead = askYesNo('Показать прочитанные?');
        printAll(filterByRead(library, showRead));
      case '6':
        final field = askNonEmpty('Сортировать по (title/author/year/pages)');
        final desc = askYesNo('По убыванию?');
        printAll(sortBy(library, field, descending: desc));
      case '7':
        printStatistics(library);
      case '8':
        addBook(library);
      case '9':
        deleteBook(library);
      case '10':
        printAsTable(library);
      case '11':
        print('Толстые книги (>500 стр.):');
        printAll(filter(library, (b) => (b['pages'] as int) > 500));
        print('Книги XXI века:');
        printAll(filter(library, (b) => (b['year'] as int) >= 2000));
        print('Непрочитанные романы:');
        printAll(
          filter(library, (b) => b['genre'] == 'роман' && b['read'] == false),
        );
        print('Сортировка по году и названию:');
        printAll(sortByYearAndTitle(library));
        print('Полка для первой книги: ${shelfFor(library.first)}');
      case '0':
        running = false;
        print('Работа завершена.');
      default:
        print('Неизвестная команда. Повторите ввод.');
    }
  }
}

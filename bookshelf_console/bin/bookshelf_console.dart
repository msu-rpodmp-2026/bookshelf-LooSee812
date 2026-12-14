import 'dart:convert';
import 'dart:io';

import 'package:bookshelf_console/models/book.dart';
import 'package:bookshelf_console/models/library.dart';
import 'package:bookshelf_console/models/reading_status.dart';

String? readLine() => stdin.readLineSync(encoding: utf8);

Never exitOnEof() {
  print('\nВвод закрыт (EOF). Завершение работы.');
  exit(0);
}

String askNonEmpty(String prompt) {
  while (true) {
    stdout.write('$prompt: ');
    final input = readLine();
    if (input == null) exitOnEof();
    final v = input.trim();
    if (v.isNotEmpty) return v;
    print('Ошибка: поле не может быть пустым.');
  }
}

int askInt(String prompt, {int min = 1, int? max}) {
  int? value;
  do {
    stdout.write('$prompt: ');
    final input = readLine();
    if (input == null) exitOnEof();
    value = int.tryParse(input.trim());
    if (value == null || value < min || (max != null && value > max)) {
      print('Некорректное значение.');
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
    final a = input.trim().toLowerCase();
    if (a == 'да' || a == 'д' || a == 'yes' || a == 'y') return true;
    if (a == 'нет' || a == 'н' || a == 'no' || a == 'n') return false;
    print('Введите «да» или «нет».');
  }
}

final library = Library<Book>();

void initLibrary() {
  library.add(
    PaperBook(
      title: 'Основы Dart',
      author: 'С. А. Чернышев',
      year: 2024,
      pages: 521,
      genres: {'учебник'},
      status: ReadingStatus.finished,
      rating: 4.5,
    ),
  );
  library.add(
    EBook(
      title: 'Flutter на практике',
      author: 'Ф. Заметти',
      year: 2020,
      pages: 328,
      genres: {'учебник'},
      status: ReadingStatus.reading,
      format: 'pdf',
      sizeMb: 12.3,
    ),
  );
  library.add(
    AudioBook(
      title: 'Мастер и Маргарита',
      author: 'М. А. Булгаков',
      year: 1967,
      pages: 480,
      genres: {'роман'},
      status: ReadingStatus.finished,
      duration: const Duration(minutes: 600),
      narrator: 'А. Клюквин',
    ),
  );
  library.add(
    PaperBook(
      title: 'Дюна',
      author: 'Ф. Герберт',
      year: 1965,
      pages: 700,
      genres: {'фантастика'},
      status: ReadingStatus.reading,
      shelf: 'B2',
    ),
  );
}

void printMenu() {
  print('\n=== BookShelf: Лабораторная работа №3 (ООП) ===');
  print('1. Показать весь каталог');
  print('2. Поиск (matches)');
  print('3. Фильтр по статусу');
  print('4. Статистика жанров');
  print('5. Добавить PaperBook');
  print('6. Выдать/вернуть книгу');
  print('7. Демонстрация == / hashCode / sort / copyWith');
  print('0. Выход');
}

void main() {
  stdout.encoding = utf8;
  stderr.encoding = utf8;
  initLibrary();
  var running = true;

  while (running) {
    printMenu();
    stdout.write('> ');
    final cmd = readLine();
    if (cmd == null) {
      print('\nВвод закрыт (EOF). Завершение работы.');
      break;
    }
    switch (cmd.trim()) {
      case '1':
        for (var i = 0; i < library.items.length; i++) {
          print('${i + 1}. ${library.items[i].describe()}');
        }
      case '2':
        final q = askNonEmpty('Запрос');
        final res = library.search(q).toList();
        if (res.isEmpty) print('Ничего не найдено.');
        for (final b in res) {
          print(b.describe());
        }
      case '3':
        stdout.write('Статус (planned/reading/finished/abandoned): ');
        final s = readLine();
        if (s == null) exitOnEof();
        final st = ReadingStatus.fromName(s.trim());
        final res = library.where((b) => b.status == st).toList();
        if (res.isEmpty) print('Нет книг.');
        for (final b in res) {
          print(b.describe());
        }
      case '4':
        print('Жанры: ${library.countByGenre()}');
      case '5':
        final title = askNonEmpty('Название');
        final author = askNonEmpty('Автор');
        final year = askInt('Год', min: 1, max: DateTime.now().year);
        final pages = askInt('Страниц', min: 1);
        final shelf = askNonEmpty('Полка');
        final genresStr = askNonEmpty('Жанры через запятую');
        library.add(
          PaperBook(
            title: title,
            author: author,
            year: year,
            pages: pages,
            shelf: shelf,
            genres: genresStr.split(',').map((e) => e.trim()).toSet(),
          ),
        );
        print('Добавлено.');
      case '6':
        final paperBooks = library.where((b) => b is PaperBook).toList();
        if (paperBooks.isEmpty) {
          print('Нет бумажных книг.');
          break;
        }
        final b = paperBooks.first as PaperBook;
        if (b.isBorrowed) {
          b.giveBack();
        } else {
          b.borrow(14);
        }
      case '7':
        final a = Book(title: 'Тест', author: 'Автор', year: 2020);
        final b = Book(title: 'Тест', author: 'Автор', year: 2020);
        print('a == b: ${a == b}');
        print(
          'hash: ${a.hashCode} == ${b.hashCode}: ${a.hashCode == b.hashCode}',
        );
        final set = {a, b};
        print('Размер Set: ${set.length} (должен быть 1)');
        final list = [...library.items];
        list.sort();
        print('После sort(): ${list.map((e) => e.title).toList()}');
        print('copyWith: ${a.copyWith(year: 2021).describe()}');
      case '0':
        running = false;
        print('Работа завершена.');
      default:
        print('Неизвестная команда.');
    }
  }
}

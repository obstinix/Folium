// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortTitleMeta = const VerificationMeta(
    'sortTitle',
  );
  @override
  late final GeneratedColumn<String> sortTitle = GeneratedColumn<String>(
    'sort_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publisherMeta = const VerificationMeta(
    'publisher',
  );
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publishedMeta = const VerificationMeta(
    'published',
  );
  @override
  late final GeneratedColumn<String> published = GeneratedColumn<String>(
    'published',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isbnMeta = const VerificationMeta('isbn');
  @override
  late final GeneratedColumn<String> isbn = GeneratedColumn<String>(
    'isbn',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingPathMeta = const VerificationMeta(
    'readingPath',
  );
  @override
  late final GeneratedColumn<String> readingPath = GeneratedColumn<String>(
    'reading_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverAspectMeta = const VerificationMeta(
    'coverAspect',
  );
  @override
  late final GeneratedColumn<double> coverAspect = GeneratedColumn<double>(
    'cover_aspect',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.68),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checksumMeta = const VerificationMeta(
    'checksum',
  );
  @override
  late final GeneratedColumn<String> checksum = GeneratedColumn<String>(
    'checksum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _reflowableMeta = const VerificationMeta(
    'reflowable',
  );
  @override
  late final GeneratedColumn<bool> reflowable = GeneratedColumn<bool>(
    'reflowable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reflowable" IN (0, 1))',
    ),
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favouriteMeta = const VerificationMeta(
    'favourite',
  );
  @override
  late final GeneratedColumn<bool> favourite = GeneratedColumn<bool>(
    'favourite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favourite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<int> section = GeneratedColumn<int>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _offsetMeta = const VerificationMeta('offset');
  @override
  late final GeneratedColumn<int> offset = GeneratedColumn<int>(
    'offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _picturesMeta = const VerificationMeta(
    'pictures',
  );
  @override
  late final GeneratedColumn<int> pictures = GeneratedColumn<int>(
    'pictures',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(fromStart),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    sortTitle,
    author,
    publisher,
    published,
    language,
    isbn,
    description,
    format,
    fileName,
    filePath,
    readingPath,
    coverPath,
    coverAspect,
    sizeBytes,
    checksum,
    reflowable,
    pageCount,
    favourite,
    addedAt,
    openedAt,
    finishedAt,
    progress,
    section,
    offset,
    pictures,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(
    Insertable<Book> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('sort_title')) {
      context.handle(
        _sortTitleMeta,
        sortTitle.isAcceptableOrUnknown(data['sort_title']!, _sortTitleMeta),
      );
    } else if (isInserting) {
      context.missing(_sortTitleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('publisher')) {
      context.handle(
        _publisherMeta,
        publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta),
      );
    }
    if (data.containsKey('published')) {
      context.handle(
        _publishedMeta,
        published.isAcceptableOrUnknown(data['published']!, _publishedMeta),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('isbn')) {
      context.handle(
        _isbnMeta,
        isbn.isAcceptableOrUnknown(data['isbn']!, _isbnMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('reading_path')) {
      context.handle(
        _readingPathMeta,
        readingPath.isAcceptableOrUnknown(
          data['reading_path']!,
          _readingPathMeta,
        ),
      );
    }
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('cover_aspect')) {
      context.handle(
        _coverAspectMeta,
        coverAspect.isAcceptableOrUnknown(
          data['cover_aspect']!,
          _coverAspectMeta,
        ),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('checksum')) {
      context.handle(
        _checksumMeta,
        checksum.isAcceptableOrUnknown(data['checksum']!, _checksumMeta),
      );
    } else if (isInserting) {
      context.missing(_checksumMeta);
    }
    if (data.containsKey('reflowable')) {
      context.handle(
        _reflowableMeta,
        reflowable.isAcceptableOrUnknown(data['reflowable']!, _reflowableMeta),
      );
    } else if (isInserting) {
      context.missing(_reflowableMeta);
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('favourite')) {
      context.handle(
        _favouriteMeta,
        favourite.isAcceptableOrUnknown(data['favourite']!, _favouriteMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    }
    if (data.containsKey('offset')) {
      context.handle(
        _offsetMeta,
        offset.isAcceptableOrUnknown(data['offset']!, _offsetMeta),
      );
    }
    if (data.containsKey('pictures')) {
      context.handle(
        _picturesMeta,
        pictures.isAcceptableOrUnknown(data['pictures']!, _picturesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sortTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sort_title'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      publisher: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publisher'],
      ),
      published: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}published'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      isbn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}isbn'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      readingPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading_path'],
      ),
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      ),
      coverAspect: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cover_aspect'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      checksum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum'],
      )!,
      reflowable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reflowable'],
      )!,
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      ),
      favourite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favourite'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      ),
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}section'],
      )!,
      offset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset'],
      )!,
      pictures: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pictures'],
      )!,
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }
}

class Book extends DataClass implements Insertable<Book> {
  final String id;
  final String title;
  final String sortTitle;
  final String? author;
  final String? publisher;
  final String? published;
  final String? language;
  final String? isbn;
  final String? description;
  final String format;
  final String fileName;

  /// Paths are relative to the library folder: iOS moves the app container
  /// between updates, so absolute paths would break.
  final String filePath;
  final String? readingPath;
  final String? coverPath;
  final double coverAspect;
  final int sizeBytes;
  final String checksum;
  final bool reflowable;
  final int? pageCount;
  final bool favourite;
  final DateTime addedAt;
  final DateTime? openedAt;
  final DateTime? finishedAt;

  /// Reading position. For reflowable books [section] is a chapter and
  /// [offset] counts significant characters; otherwise [section] is the page.
  final double progress;
  final int section;
  final int offset;

  /// Pages without text between the position and the character at [offset].
  /// The default stands for "from the very start".
  final int pictures;
  const Book({
    required this.id,
    required this.title,
    required this.sortTitle,
    this.author,
    this.publisher,
    this.published,
    this.language,
    this.isbn,
    this.description,
    required this.format,
    required this.fileName,
    required this.filePath,
    this.readingPath,
    this.coverPath,
    required this.coverAspect,
    required this.sizeBytes,
    required this.checksum,
    required this.reflowable,
    this.pageCount,
    required this.favourite,
    required this.addedAt,
    this.openedAt,
    this.finishedAt,
    required this.progress,
    required this.section,
    required this.offset,
    required this.pictures,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['sort_title'] = Variable<String>(sortTitle);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || publisher != null) {
      map['publisher'] = Variable<String>(publisher);
    }
    if (!nullToAbsent || published != null) {
      map['published'] = Variable<String>(published);
    }
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    if (!nullToAbsent || isbn != null) {
      map['isbn'] = Variable<String>(isbn);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['format'] = Variable<String>(format);
    map['file_name'] = Variable<String>(fileName);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || readingPath != null) {
      map['reading_path'] = Variable<String>(readingPath);
    }
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    map['cover_aspect'] = Variable<double>(coverAspect);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['checksum'] = Variable<String>(checksum);
    map['reflowable'] = Variable<bool>(reflowable);
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    map['favourite'] = Variable<bool>(favourite);
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || openedAt != null) {
      map['opened_at'] = Variable<DateTime>(openedAt);
    }
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    map['progress'] = Variable<double>(progress);
    map['section'] = Variable<int>(section);
    map['offset'] = Variable<int>(offset);
    map['pictures'] = Variable<int>(pictures);
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      id: Value(id),
      title: Value(title),
      sortTitle: Value(sortTitle),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      publisher: publisher == null && nullToAbsent
          ? const Value.absent()
          : Value(publisher),
      published: published == null && nullToAbsent
          ? const Value.absent()
          : Value(published),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      isbn: isbn == null && nullToAbsent ? const Value.absent() : Value(isbn),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      format: Value(format),
      fileName: Value(fileName),
      filePath: Value(filePath),
      readingPath: readingPath == null && nullToAbsent
          ? const Value.absent()
          : Value(readingPath),
      coverPath: coverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPath),
      coverAspect: Value(coverAspect),
      sizeBytes: Value(sizeBytes),
      checksum: Value(checksum),
      reflowable: Value(reflowable),
      pageCount: pageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(pageCount),
      favourite: Value(favourite),
      addedAt: Value(addedAt),
      openedAt: openedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(openedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      progress: Value(progress),
      section: Value(section),
      offset: Value(offset),
      pictures: Value(pictures),
    );
  }

  factory Book.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      sortTitle: serializer.fromJson<String>(json['sortTitle']),
      author: serializer.fromJson<String?>(json['author']),
      publisher: serializer.fromJson<String?>(json['publisher']),
      published: serializer.fromJson<String?>(json['published']),
      language: serializer.fromJson<String?>(json['language']),
      isbn: serializer.fromJson<String?>(json['isbn']),
      description: serializer.fromJson<String?>(json['description']),
      format: serializer.fromJson<String>(json['format']),
      fileName: serializer.fromJson<String>(json['fileName']),
      filePath: serializer.fromJson<String>(json['filePath']),
      readingPath: serializer.fromJson<String?>(json['readingPath']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      coverAspect: serializer.fromJson<double>(json['coverAspect']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      checksum: serializer.fromJson<String>(json['checksum']),
      reflowable: serializer.fromJson<bool>(json['reflowable']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
      favourite: serializer.fromJson<bool>(json['favourite']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      openedAt: serializer.fromJson<DateTime?>(json['openedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      progress: serializer.fromJson<double>(json['progress']),
      section: serializer.fromJson<int>(json['section']),
      offset: serializer.fromJson<int>(json['offset']),
      pictures: serializer.fromJson<int>(json['pictures']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'sortTitle': serializer.toJson<String>(sortTitle),
      'author': serializer.toJson<String?>(author),
      'publisher': serializer.toJson<String?>(publisher),
      'published': serializer.toJson<String?>(published),
      'language': serializer.toJson<String?>(language),
      'isbn': serializer.toJson<String?>(isbn),
      'description': serializer.toJson<String?>(description),
      'format': serializer.toJson<String>(format),
      'fileName': serializer.toJson<String>(fileName),
      'filePath': serializer.toJson<String>(filePath),
      'readingPath': serializer.toJson<String?>(readingPath),
      'coverPath': serializer.toJson<String?>(coverPath),
      'coverAspect': serializer.toJson<double>(coverAspect),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'checksum': serializer.toJson<String>(checksum),
      'reflowable': serializer.toJson<bool>(reflowable),
      'pageCount': serializer.toJson<int?>(pageCount),
      'favourite': serializer.toJson<bool>(favourite),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'openedAt': serializer.toJson<DateTime?>(openedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'progress': serializer.toJson<double>(progress),
      'section': serializer.toJson<int>(section),
      'offset': serializer.toJson<int>(offset),
      'pictures': serializer.toJson<int>(pictures),
    };
  }

  Book copyWith({
    String? id,
    String? title,
    String? sortTitle,
    Value<String?> author = const Value.absent(),
    Value<String?> publisher = const Value.absent(),
    Value<String?> published = const Value.absent(),
    Value<String?> language = const Value.absent(),
    Value<String?> isbn = const Value.absent(),
    Value<String?> description = const Value.absent(),
    String? format,
    String? fileName,
    String? filePath,
    Value<String?> readingPath = const Value.absent(),
    Value<String?> coverPath = const Value.absent(),
    double? coverAspect,
    int? sizeBytes,
    String? checksum,
    bool? reflowable,
    Value<int?> pageCount = const Value.absent(),
    bool? favourite,
    DateTime? addedAt,
    Value<DateTime?> openedAt = const Value.absent(),
    Value<DateTime?> finishedAt = const Value.absent(),
    double? progress,
    int? section,
    int? offset,
    int? pictures,
  }) => Book(
    id: id ?? this.id,
    title: title ?? this.title,
    sortTitle: sortTitle ?? this.sortTitle,
    author: author.present ? author.value : this.author,
    publisher: publisher.present ? publisher.value : this.publisher,
    published: published.present ? published.value : this.published,
    language: language.present ? language.value : this.language,
    isbn: isbn.present ? isbn.value : this.isbn,
    description: description.present ? description.value : this.description,
    format: format ?? this.format,
    fileName: fileName ?? this.fileName,
    filePath: filePath ?? this.filePath,
    readingPath: readingPath.present ? readingPath.value : this.readingPath,
    coverPath: coverPath.present ? coverPath.value : this.coverPath,
    coverAspect: coverAspect ?? this.coverAspect,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    checksum: checksum ?? this.checksum,
    reflowable: reflowable ?? this.reflowable,
    pageCount: pageCount.present ? pageCount.value : this.pageCount,
    favourite: favourite ?? this.favourite,
    addedAt: addedAt ?? this.addedAt,
    openedAt: openedAt.present ? openedAt.value : this.openedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    progress: progress ?? this.progress,
    section: section ?? this.section,
    offset: offset ?? this.offset,
    pictures: pictures ?? this.pictures,
  );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      sortTitle: data.sortTitle.present ? data.sortTitle.value : this.sortTitle,
      author: data.author.present ? data.author.value : this.author,
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      published: data.published.present ? data.published.value : this.published,
      language: data.language.present ? data.language.value : this.language,
      isbn: data.isbn.present ? data.isbn.value : this.isbn,
      description: data.description.present
          ? data.description.value
          : this.description,
      format: data.format.present ? data.format.value : this.format,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      readingPath: data.readingPath.present
          ? data.readingPath.value
          : this.readingPath,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      coverAspect: data.coverAspect.present
          ? data.coverAspect.value
          : this.coverAspect,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      checksum: data.checksum.present ? data.checksum.value : this.checksum,
      reflowable: data.reflowable.present
          ? data.reflowable.value
          : this.reflowable,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      favourite: data.favourite.present ? data.favourite.value : this.favourite,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      progress: data.progress.present ? data.progress.value : this.progress,
      section: data.section.present ? data.section.value : this.section,
      offset: data.offset.present ? data.offset.value : this.offset,
      pictures: data.pictures.present ? data.pictures.value : this.pictures,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('sortTitle: $sortTitle, ')
          ..write('author: $author, ')
          ..write('publisher: $publisher, ')
          ..write('published: $published, ')
          ..write('language: $language, ')
          ..write('isbn: $isbn, ')
          ..write('description: $description, ')
          ..write('format: $format, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('readingPath: $readingPath, ')
          ..write('coverPath: $coverPath, ')
          ..write('coverAspect: $coverAspect, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('checksum: $checksum, ')
          ..write('reflowable: $reflowable, ')
          ..write('pageCount: $pageCount, ')
          ..write('favourite: $favourite, ')
          ..write('addedAt: $addedAt, ')
          ..write('openedAt: $openedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('progress: $progress, ')
          ..write('section: $section, ')
          ..write('offset: $offset, ')
          ..write('pictures: $pictures')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    sortTitle,
    author,
    publisher,
    published,
    language,
    isbn,
    description,
    format,
    fileName,
    filePath,
    readingPath,
    coverPath,
    coverAspect,
    sizeBytes,
    checksum,
    reflowable,
    pageCount,
    favourite,
    addedAt,
    openedAt,
    finishedAt,
    progress,
    section,
    offset,
    pictures,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.id == this.id &&
          other.title == this.title &&
          other.sortTitle == this.sortTitle &&
          other.author == this.author &&
          other.publisher == this.publisher &&
          other.published == this.published &&
          other.language == this.language &&
          other.isbn == this.isbn &&
          other.description == this.description &&
          other.format == this.format &&
          other.fileName == this.fileName &&
          other.filePath == this.filePath &&
          other.readingPath == this.readingPath &&
          other.coverPath == this.coverPath &&
          other.coverAspect == this.coverAspect &&
          other.sizeBytes == this.sizeBytes &&
          other.checksum == this.checksum &&
          other.reflowable == this.reflowable &&
          other.pageCount == this.pageCount &&
          other.favourite == this.favourite &&
          other.addedAt == this.addedAt &&
          other.openedAt == this.openedAt &&
          other.finishedAt == this.finishedAt &&
          other.progress == this.progress &&
          other.section == this.section &&
          other.offset == this.offset &&
          other.pictures == this.pictures);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> sortTitle;
  final Value<String?> author;
  final Value<String?> publisher;
  final Value<String?> published;
  final Value<String?> language;
  final Value<String?> isbn;
  final Value<String?> description;
  final Value<String> format;
  final Value<String> fileName;
  final Value<String> filePath;
  final Value<String?> readingPath;
  final Value<String?> coverPath;
  final Value<double> coverAspect;
  final Value<int> sizeBytes;
  final Value<String> checksum;
  final Value<bool> reflowable;
  final Value<int?> pageCount;
  final Value<bool> favourite;
  final Value<DateTime> addedAt;
  final Value<DateTime?> openedAt;
  final Value<DateTime?> finishedAt;
  final Value<double> progress;
  final Value<int> section;
  final Value<int> offset;
  final Value<int> pictures;
  final Value<int> rowid;
  const BooksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.sortTitle = const Value.absent(),
    this.author = const Value.absent(),
    this.publisher = const Value.absent(),
    this.published = const Value.absent(),
    this.language = const Value.absent(),
    this.isbn = const Value.absent(),
    this.description = const Value.absent(),
    this.format = const Value.absent(),
    this.fileName = const Value.absent(),
    this.filePath = const Value.absent(),
    this.readingPath = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.coverAspect = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.checksum = const Value.absent(),
    this.reflowable = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.favourite = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.progress = const Value.absent(),
    this.section = const Value.absent(),
    this.offset = const Value.absent(),
    this.pictures = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BooksCompanion.insert({
    required String id,
    required String title,
    required String sortTitle,
    this.author = const Value.absent(),
    this.publisher = const Value.absent(),
    this.published = const Value.absent(),
    this.language = const Value.absent(),
    this.isbn = const Value.absent(),
    this.description = const Value.absent(),
    required String format,
    required String fileName,
    required String filePath,
    this.readingPath = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.coverAspect = const Value.absent(),
    required int sizeBytes,
    required String checksum,
    required bool reflowable,
    this.pageCount = const Value.absent(),
    this.favourite = const Value.absent(),
    required DateTime addedAt,
    this.openedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.progress = const Value.absent(),
    this.section = const Value.absent(),
    this.offset = const Value.absent(),
    this.pictures = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       sortTitle = Value(sortTitle),
       format = Value(format),
       fileName = Value(fileName),
       filePath = Value(filePath),
       sizeBytes = Value(sizeBytes),
       checksum = Value(checksum),
       reflowable = Value(reflowable),
       addedAt = Value(addedAt);
  static Insertable<Book> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? sortTitle,
    Expression<String>? author,
    Expression<String>? publisher,
    Expression<String>? published,
    Expression<String>? language,
    Expression<String>? isbn,
    Expression<String>? description,
    Expression<String>? format,
    Expression<String>? fileName,
    Expression<String>? filePath,
    Expression<String>? readingPath,
    Expression<String>? coverPath,
    Expression<double>? coverAspect,
    Expression<int>? sizeBytes,
    Expression<String>? checksum,
    Expression<bool>? reflowable,
    Expression<int>? pageCount,
    Expression<bool>? favourite,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? finishedAt,
    Expression<double>? progress,
    Expression<int>? section,
    Expression<int>? offset,
    Expression<int>? pictures,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (sortTitle != null) 'sort_title': sortTitle,
      if (author != null) 'author': author,
      if (publisher != null) 'publisher': publisher,
      if (published != null) 'published': published,
      if (language != null) 'language': language,
      if (isbn != null) 'isbn': isbn,
      if (description != null) 'description': description,
      if (format != null) 'format': format,
      if (fileName != null) 'file_name': fileName,
      if (filePath != null) 'file_path': filePath,
      if (readingPath != null) 'reading_path': readingPath,
      if (coverPath != null) 'cover_path': coverPath,
      if (coverAspect != null) 'cover_aspect': coverAspect,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (checksum != null) 'checksum': checksum,
      if (reflowable != null) 'reflowable': reflowable,
      if (pageCount != null) 'page_count': pageCount,
      if (favourite != null) 'favourite': favourite,
      if (addedAt != null) 'added_at': addedAt,
      if (openedAt != null) 'opened_at': openedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (progress != null) 'progress': progress,
      if (section != null) 'section': section,
      if (offset != null) 'offset': offset,
      if (pictures != null) 'pictures': pictures,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BooksCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? sortTitle,
    Value<String?>? author,
    Value<String?>? publisher,
    Value<String?>? published,
    Value<String?>? language,
    Value<String?>? isbn,
    Value<String?>? description,
    Value<String>? format,
    Value<String>? fileName,
    Value<String>? filePath,
    Value<String?>? readingPath,
    Value<String?>? coverPath,
    Value<double>? coverAspect,
    Value<int>? sizeBytes,
    Value<String>? checksum,
    Value<bool>? reflowable,
    Value<int?>? pageCount,
    Value<bool>? favourite,
    Value<DateTime>? addedAt,
    Value<DateTime?>? openedAt,
    Value<DateTime?>? finishedAt,
    Value<double>? progress,
    Value<int>? section,
    Value<int>? offset,
    Value<int>? pictures,
    Value<int>? rowid,
  }) {
    return BooksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      sortTitle: sortTitle ?? this.sortTitle,
      author: author ?? this.author,
      publisher: publisher ?? this.publisher,
      published: published ?? this.published,
      language: language ?? this.language,
      isbn: isbn ?? this.isbn,
      description: description ?? this.description,
      format: format ?? this.format,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      readingPath: readingPath ?? this.readingPath,
      coverPath: coverPath ?? this.coverPath,
      coverAspect: coverAspect ?? this.coverAspect,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      checksum: checksum ?? this.checksum,
      reflowable: reflowable ?? this.reflowable,
      pageCount: pageCount ?? this.pageCount,
      favourite: favourite ?? this.favourite,
      addedAt: addedAt ?? this.addedAt,
      openedAt: openedAt ?? this.openedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      progress: progress ?? this.progress,
      section: section ?? this.section,
      offset: offset ?? this.offset,
      pictures: pictures ?? this.pictures,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sortTitle.present) {
      map['sort_title'] = Variable<String>(sortTitle.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (published.present) {
      map['published'] = Variable<String>(published.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (isbn.present) {
      map['isbn'] = Variable<String>(isbn.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (readingPath.present) {
      map['reading_path'] = Variable<String>(readingPath.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (coverAspect.present) {
      map['cover_aspect'] = Variable<double>(coverAspect.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (checksum.present) {
      map['checksum'] = Variable<String>(checksum.value);
    }
    if (reflowable.present) {
      map['reflowable'] = Variable<bool>(reflowable.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (favourite.present) {
      map['favourite'] = Variable<bool>(favourite.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (section.present) {
      map['section'] = Variable<int>(section.value);
    }
    if (offset.present) {
      map['offset'] = Variable<int>(offset.value);
    }
    if (pictures.present) {
      map['pictures'] = Variable<int>(pictures.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('sortTitle: $sortTitle, ')
          ..write('author: $author, ')
          ..write('publisher: $publisher, ')
          ..write('published: $published, ')
          ..write('language: $language, ')
          ..write('isbn: $isbn, ')
          ..write('description: $description, ')
          ..write('format: $format, ')
          ..write('fileName: $fileName, ')
          ..write('filePath: $filePath, ')
          ..write('readingPath: $readingPath, ')
          ..write('coverPath: $coverPath, ')
          ..write('coverAspect: $coverAspect, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('checksum: $checksum, ')
          ..write('reflowable: $reflowable, ')
          ..write('pageCount: $pageCount, ')
          ..write('favourite: $favourite, ')
          ..write('addedAt: $addedAt, ')
          ..write('openedAt: $openedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('progress: $progress, ')
          ..write('section: $section, ')
          ..write('offset: $offset, ')
          ..write('pictures: $pictures, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShelvesTable extends Shelves with TableInfo<$ShelvesTable, Shelf> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShelvesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shelves';
  @override
  VerificationContext validateIntegrity(
    Insertable<Shelf> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Shelf map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Shelf(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ShelvesTable createAlias(String alias) {
    return $ShelvesTable(attachedDatabase, alias);
  }
}

class Shelf extends DataClass implements Insertable<Shelf> {
  final int id;
  final String name;
  final DateTime createdAt;
  const Shelf({required this.id, required this.name, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ShelvesCompanion toCompanion(bool nullToAbsent) {
    return ShelvesCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory Shelf.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Shelf(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Shelf copyWith({int? id, String? name, DateTime? createdAt}) => Shelf(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
  );
  Shelf copyWithCompanion(ShelvesCompanion data) {
    return Shelf(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Shelf(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Shelf &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class ShelvesCompanion extends UpdateCompanion<Shelf> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  const ShelvesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ShelvesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime createdAt,
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<Shelf> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ShelvesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
  }) {
    return ShelvesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShelvesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ShelfEntriesTable extends ShelfEntries
    with TableInfo<$ShelfEntriesTable, ShelfEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShelfEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shelfMeta = const VerificationMeta('shelf');
  @override
  late final GeneratedColumn<int> shelf = GeneratedColumn<int>(
    'shelf',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shelves (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [shelf, book];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shelf_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShelfEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('shelf')) {
      context.handle(
        _shelfMeta,
        shelf.isAcceptableOrUnknown(data['shelf']!, _shelfMeta),
      );
    } else if (isInserting) {
      context.missing(_shelfMeta);
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {shelf, book};
  @override
  ShelfEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShelfEntry(
      shelf: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shelf'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      )!,
    );
  }

  @override
  $ShelfEntriesTable createAlias(String alias) {
    return $ShelfEntriesTable(attachedDatabase, alias);
  }
}

class ShelfEntry extends DataClass implements Insertable<ShelfEntry> {
  final int shelf;
  final String book;
  const ShelfEntry({required this.shelf, required this.book});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['shelf'] = Variable<int>(shelf);
    map['book'] = Variable<String>(book);
    return map;
  }

  ShelfEntriesCompanion toCompanion(bool nullToAbsent) {
    return ShelfEntriesCompanion(shelf: Value(shelf), book: Value(book));
  }

  factory ShelfEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShelfEntry(
      shelf: serializer.fromJson<int>(json['shelf']),
      book: serializer.fromJson<String>(json['book']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shelf': serializer.toJson<int>(shelf),
      'book': serializer.toJson<String>(book),
    };
  }

  ShelfEntry copyWith({int? shelf, String? book}) =>
      ShelfEntry(shelf: shelf ?? this.shelf, book: book ?? this.book);
  ShelfEntry copyWithCompanion(ShelfEntriesCompanion data) {
    return ShelfEntry(
      shelf: data.shelf.present ? data.shelf.value : this.shelf,
      book: data.book.present ? data.book.value : this.book,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShelfEntry(')
          ..write('shelf: $shelf, ')
          ..write('book: $book')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(shelf, book);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShelfEntry &&
          other.shelf == this.shelf &&
          other.book == this.book);
}

class ShelfEntriesCompanion extends UpdateCompanion<ShelfEntry> {
  final Value<int> shelf;
  final Value<String> book;
  final Value<int> rowid;
  const ShelfEntriesCompanion({
    this.shelf = const Value.absent(),
    this.book = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShelfEntriesCompanion.insert({
    required int shelf,
    required String book,
    this.rowid = const Value.absent(),
  }) : shelf = Value(shelf),
       book = Value(book);
  static Insertable<ShelfEntry> custom({
    Expression<int>? shelf,
    Expression<String>? book,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shelf != null) 'shelf': shelf,
      if (book != null) 'book': book,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShelfEntriesCompanion copyWith({
    Value<int>? shelf,
    Value<String>? book,
    Value<int>? rowid,
  }) {
    return ShelfEntriesCompanion(
      shelf: shelf ?? this.shelf,
      book: book ?? this.book,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shelf.present) {
      map['shelf'] = Variable<int>(shelf.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShelfEntriesCompanion(')
          ..write('shelf: $shelf, ')
          ..write('book: $book, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MarksTable extends Marks with TableInfo<$MarksTable, Mark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<int> section = GeneratedColumn<int>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<int> start = GeneratedColumn<int>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<int> end = GeneratedColumn<int>(
    'end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quoteMeta = const VerificationMeta('quote');
  @override
  late final GeneratedColumn<String> quote = GeneratedColumn<String>(
    'quote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _chapterTitleMeta = const VerificationMeta(
    'chapterTitle',
  );
  @override
  late final GeneratedColumn<String> chapterTitle = GeneratedColumn<String>(
    'chapter_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    book,
    color,
    section,
    start,
    end,
    quote,
    note,
    chapterTitle,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Mark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(
        _endMeta,
        end.isAcceptableOrUnknown(data['end']!, _endMeta),
      );
    } else if (isInserting) {
      context.missing(_endMeta);
    }
    if (data.containsKey('quote')) {
      context.handle(
        _quoteMeta,
        quote.isAcceptableOrUnknown(data['quote']!, _quoteMeta),
      );
    } else if (isInserting) {
      context.missing(_quoteMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('chapter_title')) {
      context.handle(
        _chapterTitleMeta,
        chapterTitle.isAcceptableOrUnknown(
          data['chapter_title']!,
          _chapterTitleMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Mark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Mark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}section'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start'],
      )!,
      end: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end'],
      )!,
      quote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      chapterTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chapter_title'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MarksTable createAlias(String alias) {
    return $MarksTable(attachedDatabase, alias);
  }
}

class Mark extends DataClass implements Insertable<Mark> {
  final int id;
  final String book;

  /// Null for a bookmark; otherwise the highlight colour's name.
  final String? color;
  final int section;
  final int start;

  /// End of the highlight. A bookmark ends as many places before [start] as
  /// there are pages without text between it and the character at [start].
  final int end;
  final String quote;
  final String note;
  final String? chapterTitle;
  final DateTime createdAt;
  const Mark({
    required this.id,
    required this.book,
    this.color,
    required this.section,
    required this.start,
    required this.end,
    required this.quote,
    required this.note,
    this.chapterTitle,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book'] = Variable<String>(book);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['section'] = Variable<int>(section);
    map['start'] = Variable<int>(start);
    map['end'] = Variable<int>(end);
    map['quote'] = Variable<String>(quote);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || chapterTitle != null) {
      map['chapter_title'] = Variable<String>(chapterTitle);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MarksCompanion toCompanion(bool nullToAbsent) {
    return MarksCompanion(
      id: Value(id),
      book: Value(book),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      section: Value(section),
      start: Value(start),
      end: Value(end),
      quote: Value(quote),
      note: Value(note),
      chapterTitle: chapterTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterTitle),
      createdAt: Value(createdAt),
    );
  }

  factory Mark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Mark(
      id: serializer.fromJson<int>(json['id']),
      book: serializer.fromJson<String>(json['book']),
      color: serializer.fromJson<String?>(json['color']),
      section: serializer.fromJson<int>(json['section']),
      start: serializer.fromJson<int>(json['start']),
      end: serializer.fromJson<int>(json['end']),
      quote: serializer.fromJson<String>(json['quote']),
      note: serializer.fromJson<String>(json['note']),
      chapterTitle: serializer.fromJson<String?>(json['chapterTitle']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'book': serializer.toJson<String>(book),
      'color': serializer.toJson<String?>(color),
      'section': serializer.toJson<int>(section),
      'start': serializer.toJson<int>(start),
      'end': serializer.toJson<int>(end),
      'quote': serializer.toJson<String>(quote),
      'note': serializer.toJson<String>(note),
      'chapterTitle': serializer.toJson<String?>(chapterTitle),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Mark copyWith({
    int? id,
    String? book,
    Value<String?> color = const Value.absent(),
    int? section,
    int? start,
    int? end,
    String? quote,
    String? note,
    Value<String?> chapterTitle = const Value.absent(),
    DateTime? createdAt,
  }) => Mark(
    id: id ?? this.id,
    book: book ?? this.book,
    color: color.present ? color.value : this.color,
    section: section ?? this.section,
    start: start ?? this.start,
    end: end ?? this.end,
    quote: quote ?? this.quote,
    note: note ?? this.note,
    chapterTitle: chapterTitle.present ? chapterTitle.value : this.chapterTitle,
    createdAt: createdAt ?? this.createdAt,
  );
  Mark copyWithCompanion(MarksCompanion data) {
    return Mark(
      id: data.id.present ? data.id.value : this.id,
      book: data.book.present ? data.book.value : this.book,
      color: data.color.present ? data.color.value : this.color,
      section: data.section.present ? data.section.value : this.section,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      quote: data.quote.present ? data.quote.value : this.quote,
      note: data.note.present ? data.note.value : this.note,
      chapterTitle: data.chapterTitle.present
          ? data.chapterTitle.value
          : this.chapterTitle,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Mark(')
          ..write('id: $id, ')
          ..write('book: $book, ')
          ..write('color: $color, ')
          ..write('section: $section, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('quote: $quote, ')
          ..write('note: $note, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    book,
    color,
    section,
    start,
    end,
    quote,
    note,
    chapterTitle,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Mark &&
          other.id == this.id &&
          other.book == this.book &&
          other.color == this.color &&
          other.section == this.section &&
          other.start == this.start &&
          other.end == this.end &&
          other.quote == this.quote &&
          other.note == this.note &&
          other.chapterTitle == this.chapterTitle &&
          other.createdAt == this.createdAt);
}

class MarksCompanion extends UpdateCompanion<Mark> {
  final Value<int> id;
  final Value<String> book;
  final Value<String?> color;
  final Value<int> section;
  final Value<int> start;
  final Value<int> end;
  final Value<String> quote;
  final Value<String> note;
  final Value<String?> chapterTitle;
  final Value<DateTime> createdAt;
  const MarksCompanion({
    this.id = const Value.absent(),
    this.book = const Value.absent(),
    this.color = const Value.absent(),
    this.section = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.quote = const Value.absent(),
    this.note = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MarksCompanion.insert({
    this.id = const Value.absent(),
    required String book,
    this.color = const Value.absent(),
    required int section,
    required int start,
    required int end,
    required String quote,
    this.note = const Value.absent(),
    this.chapterTitle = const Value.absent(),
    required DateTime createdAt,
  }) : book = Value(book),
       section = Value(section),
       start = Value(start),
       end = Value(end),
       quote = Value(quote),
       createdAt = Value(createdAt);
  static Insertable<Mark> custom({
    Expression<int>? id,
    Expression<String>? book,
    Expression<String>? color,
    Expression<int>? section,
    Expression<int>? start,
    Expression<int>? end,
    Expression<String>? quote,
    Expression<String>? note,
    Expression<String>? chapterTitle,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (book != null) 'book': book,
      if (color != null) 'color': color,
      if (section != null) 'section': section,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (quote != null) 'quote': quote,
      if (note != null) 'note': note,
      if (chapterTitle != null) 'chapter_title': chapterTitle,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MarksCompanion copyWith({
    Value<int>? id,
    Value<String>? book,
    Value<String?>? color,
    Value<int>? section,
    Value<int>? start,
    Value<int>? end,
    Value<String>? quote,
    Value<String>? note,
    Value<String?>? chapterTitle,
    Value<DateTime>? createdAt,
  }) {
    return MarksCompanion(
      id: id ?? this.id,
      book: book ?? this.book,
      color: color ?? this.color,
      section: section ?? this.section,
      start: start ?? this.start,
      end: end ?? this.end,
      quote: quote ?? this.quote,
      note: note ?? this.note,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (section.present) {
      map['section'] = Variable<int>(section.value);
    }
    if (start.present) {
      map['start'] = Variable<int>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<int>(end.value);
    }
    if (quote.present) {
      map['quote'] = Variable<String>(quote.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (chapterTitle.present) {
      map['chapter_title'] = Variable<String>(chapterTitle.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarksCompanion(')
          ..write('id: $id, ')
          ..write('book: $book, ')
          ..write('color: $color, ')
          ..write('section: $section, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('quote: $quote, ')
          ..write('note: $note, ')
          ..write('chapterTitle: $chapterTitle, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, ReadingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagesMeta = const VerificationMeta('pages');
  @override
  late final GeneratedColumn<int> pages = GeneratedColumn<int>(
    'pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, book, startedAt, seconds, pages];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    if (data.containsKey('pages')) {
      context.handle(
        _pagesMeta,
        pages.isAcceptableOrUnknown(data['pages']!, _pagesMeta),
      );
    } else if (isInserting) {
      context.missing(_pagesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReadingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
      pages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class ReadingSession extends DataClass implements Insertable<ReadingSession> {
  final int id;
  final String book;
  final DateTime startedAt;
  final int seconds;
  final int pages;
  const ReadingSession({
    required this.id,
    required this.book,
    required this.startedAt,
    required this.seconds,
    required this.pages,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book'] = Variable<String>(book);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['seconds'] = Variable<int>(seconds);
    map['pages'] = Variable<int>(pages);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      book: Value(book),
      startedAt: Value(startedAt),
      seconds: Value(seconds),
      pages: Value(pages),
    );
  }

  factory ReadingSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingSession(
      id: serializer.fromJson<int>(json['id']),
      book: serializer.fromJson<String>(json['book']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      seconds: serializer.fromJson<int>(json['seconds']),
      pages: serializer.fromJson<int>(json['pages']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'book': serializer.toJson<String>(book),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'seconds': serializer.toJson<int>(seconds),
      'pages': serializer.toJson<int>(pages),
    };
  }

  ReadingSession copyWith({
    int? id,
    String? book,
    DateTime? startedAt,
    int? seconds,
    int? pages,
  }) => ReadingSession(
    id: id ?? this.id,
    book: book ?? this.book,
    startedAt: startedAt ?? this.startedAt,
    seconds: seconds ?? this.seconds,
    pages: pages ?? this.pages,
  );
  ReadingSession copyWithCompanion(SessionsCompanion data) {
    return ReadingSession(
      id: data.id.present ? data.id.value : this.id,
      book: data.book.present ? data.book.value : this.book,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
      pages: data.pages.present ? data.pages.value : this.pages,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingSession(')
          ..write('id: $id, ')
          ..write('book: $book, ')
          ..write('startedAt: $startedAt, ')
          ..write('seconds: $seconds, ')
          ..write('pages: $pages')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, book, startedAt, seconds, pages);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingSession &&
          other.id == this.id &&
          other.book == this.book &&
          other.startedAt == this.startedAt &&
          other.seconds == this.seconds &&
          other.pages == this.pages);
}

class SessionsCompanion extends UpdateCompanion<ReadingSession> {
  final Value<int> id;
  final Value<String> book;
  final Value<DateTime> startedAt;
  final Value<int> seconds;
  final Value<int> pages;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.book = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.seconds = const Value.absent(),
    this.pages = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required String book,
    required DateTime startedAt,
    required int seconds,
    required int pages,
  }) : book = Value(book),
       startedAt = Value(startedAt),
       seconds = Value(seconds),
       pages = Value(pages);
  static Insertable<ReadingSession> custom({
    Expression<int>? id,
    Expression<String>? book,
    Expression<DateTime>? startedAt,
    Expression<int>? seconds,
    Expression<int>? pages,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (book != null) 'book': book,
      if (startedAt != null) 'started_at': startedAt,
      if (seconds != null) 'seconds': seconds,
      if (pages != null) 'pages': pages,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? book,
    Value<DateTime>? startedAt,
    Value<int>? seconds,
    Value<int>? pages,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      book: book ?? this.book,
      startedAt: startedAt ?? this.startedAt,
      seconds: seconds ?? this.seconds,
      pages: pages ?? this.pages,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (pages.present) {
      map['pages'] = Variable<int>(pages.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('book: $book, ')
          ..write('startedAt: $startedAt, ')
          ..write('seconds: $seconds, ')
          ..write('pages: $pages')
          ..write(')'))
        .toString();
  }
}

class $ConversionsTable extends Conversions
    with TableInfo<$ConversionsTable, Conversion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ConversionStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ConversionStatus>($ConversionsTable.$converterstatus);
  static const VerificationMeta _optionsMeta = const VerificationMeta(
    'options',
  );
  @override
  late final GeneratedColumn<String> options = GeneratedColumn<String>(
    'options',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedToMeta = const VerificationMeta(
    'savedTo',
  );
  @override
  late final GeneratedColumn<String> savedTo = GeneratedColumn<String>(
    'saved_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outputPathMeta = const VerificationMeta(
    'outputPath',
  );
  @override
  late final GeneratedColumn<String> outputPath = GeneratedColumn<String>(
    'output_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pagesMeta = const VerificationMeta('pages');
  @override
  late final GeneratedColumn<int> pages = GeneratedColumn<int>(
    'pages',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    book,
    title,
    format,
    status,
    options,
    savedTo,
    outputPath,
    error,
    pages,
    sizeBytes,
    createdAt,
    finishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conversion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('options')) {
      context.handle(
        _optionsMeta,
        options.isAcceptableOrUnknown(data['options']!, _optionsMeta),
      );
    } else if (isInserting) {
      context.missing(_optionsMeta);
    }
    if (data.containsKey('saved_to')) {
      context.handle(
        _savedToMeta,
        savedTo.isAcceptableOrUnknown(data['saved_to']!, _savedToMeta),
      );
    }
    if (data.containsKey('output_path')) {
      context.handle(
        _outputPathMeta,
        outputPath.isAcceptableOrUnknown(data['output_path']!, _outputPathMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('pages')) {
      context.handle(
        _pagesMeta,
        pages.isAcceptableOrUnknown(data['pages']!, _pagesMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conversion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conversion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      status: $ConversionsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      options: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}options'],
      )!,
      savedTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_to'],
      ),
      outputPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}output_path'],
      ),
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      pages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
    );
  }

  @override
  $ConversionsTable createAlias(String alias) {
    return $ConversionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ConversionStatus, String, String> $converterstatus =
      const EnumNameConverter<ConversionStatus>(ConversionStatus.values);
}

class Conversion extends DataClass implements Insertable<Conversion> {
  final int id;
  final String? book;
  final String title;
  final String format;
  final ConversionStatus status;

  /// The chosen page setup, so that an interrupted conversion can be repeated.
  final String options;
  final String? savedTo;
  final String? outputPath;
  final String? error;
  final int? pages;
  final int? sizeBytes;
  final DateTime createdAt;
  final DateTime? finishedAt;
  const Conversion({
    required this.id,
    this.book,
    required this.title,
    required this.format,
    required this.status,
    required this.options,
    this.savedTo,
    this.outputPath,
    this.error,
    this.pages,
    this.sizeBytes,
    required this.createdAt,
    this.finishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || book != null) {
      map['book'] = Variable<String>(book);
    }
    map['title'] = Variable<String>(title);
    map['format'] = Variable<String>(format);
    {
      map['status'] = Variable<String>(
        $ConversionsTable.$converterstatus.toSql(status),
      );
    }
    map['options'] = Variable<String>(options);
    if (!nullToAbsent || savedTo != null) {
      map['saved_to'] = Variable<String>(savedTo);
    }
    if (!nullToAbsent || outputPath != null) {
      map['output_path'] = Variable<String>(outputPath);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    if (!nullToAbsent || pages != null) {
      map['pages'] = Variable<int>(pages);
    }
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    return map;
  }

  ConversionsCompanion toCompanion(bool nullToAbsent) {
    return ConversionsCompanion(
      id: Value(id),
      book: book == null && nullToAbsent ? const Value.absent() : Value(book),
      title: Value(title),
      format: Value(format),
      status: Value(status),
      options: Value(options),
      savedTo: savedTo == null && nullToAbsent
          ? const Value.absent()
          : Value(savedTo),
      outputPath: outputPath == null && nullToAbsent
          ? const Value.absent()
          : Value(outputPath),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      pages: pages == null && nullToAbsent
          ? const Value.absent()
          : Value(pages),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      createdAt: Value(createdAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
    );
  }

  factory Conversion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conversion(
      id: serializer.fromJson<int>(json['id']),
      book: serializer.fromJson<String?>(json['book']),
      title: serializer.fromJson<String>(json['title']),
      format: serializer.fromJson<String>(json['format']),
      status: $ConversionsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      options: serializer.fromJson<String>(json['options']),
      savedTo: serializer.fromJson<String?>(json['savedTo']),
      outputPath: serializer.fromJson<String?>(json['outputPath']),
      error: serializer.fromJson<String?>(json['error']),
      pages: serializer.fromJson<int?>(json['pages']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'book': serializer.toJson<String?>(book),
      'title': serializer.toJson<String>(title),
      'format': serializer.toJson<String>(format),
      'status': serializer.toJson<String>(
        $ConversionsTable.$converterstatus.toJson(status),
      ),
      'options': serializer.toJson<String>(options),
      'savedTo': serializer.toJson<String?>(savedTo),
      'outputPath': serializer.toJson<String?>(outputPath),
      'error': serializer.toJson<String?>(error),
      'pages': serializer.toJson<int?>(pages),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
    };
  }

  Conversion copyWith({
    int? id,
    Value<String?> book = const Value.absent(),
    String? title,
    String? format,
    ConversionStatus? status,
    String? options,
    Value<String?> savedTo = const Value.absent(),
    Value<String?> outputPath = const Value.absent(),
    Value<String?> error = const Value.absent(),
    Value<int?> pages = const Value.absent(),
    Value<int?> sizeBytes = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> finishedAt = const Value.absent(),
  }) => Conversion(
    id: id ?? this.id,
    book: book.present ? book.value : this.book,
    title: title ?? this.title,
    format: format ?? this.format,
    status: status ?? this.status,
    options: options ?? this.options,
    savedTo: savedTo.present ? savedTo.value : this.savedTo,
    outputPath: outputPath.present ? outputPath.value : this.outputPath,
    error: error.present ? error.value : this.error,
    pages: pages.present ? pages.value : this.pages,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    createdAt: createdAt ?? this.createdAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
  );
  Conversion copyWithCompanion(ConversionsCompanion data) {
    return Conversion(
      id: data.id.present ? data.id.value : this.id,
      book: data.book.present ? data.book.value : this.book,
      title: data.title.present ? data.title.value : this.title,
      format: data.format.present ? data.format.value : this.format,
      status: data.status.present ? data.status.value : this.status,
      options: data.options.present ? data.options.value : this.options,
      savedTo: data.savedTo.present ? data.savedTo.value : this.savedTo,
      outputPath: data.outputPath.present
          ? data.outputPath.value
          : this.outputPath,
      error: data.error.present ? data.error.value : this.error,
      pages: data.pages.present ? data.pages.value : this.pages,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conversion(')
          ..write('id: $id, ')
          ..write('book: $book, ')
          ..write('title: $title, ')
          ..write('format: $format, ')
          ..write('status: $status, ')
          ..write('options: $options, ')
          ..write('savedTo: $savedTo, ')
          ..write('outputPath: $outputPath, ')
          ..write('error: $error, ')
          ..write('pages: $pages, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    book,
    title,
    format,
    status,
    options,
    savedTo,
    outputPath,
    error,
    pages,
    sizeBytes,
    createdAt,
    finishedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conversion &&
          other.id == this.id &&
          other.book == this.book &&
          other.title == this.title &&
          other.format == this.format &&
          other.status == this.status &&
          other.options == this.options &&
          other.savedTo == this.savedTo &&
          other.outputPath == this.outputPath &&
          other.error == this.error &&
          other.pages == this.pages &&
          other.sizeBytes == this.sizeBytes &&
          other.createdAt == this.createdAt &&
          other.finishedAt == this.finishedAt);
}

class ConversionsCompanion extends UpdateCompanion<Conversion> {
  final Value<int> id;
  final Value<String?> book;
  final Value<String> title;
  final Value<String> format;
  final Value<ConversionStatus> status;
  final Value<String> options;
  final Value<String?> savedTo;
  final Value<String?> outputPath;
  final Value<String?> error;
  final Value<int?> pages;
  final Value<int?> sizeBytes;
  final Value<DateTime> createdAt;
  final Value<DateTime?> finishedAt;
  const ConversionsCompanion({
    this.id = const Value.absent(),
    this.book = const Value.absent(),
    this.title = const Value.absent(),
    this.format = const Value.absent(),
    this.status = const Value.absent(),
    this.options = const Value.absent(),
    this.savedTo = const Value.absent(),
    this.outputPath = const Value.absent(),
    this.error = const Value.absent(),
    this.pages = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
  });
  ConversionsCompanion.insert({
    this.id = const Value.absent(),
    this.book = const Value.absent(),
    required String title,
    required String format,
    required ConversionStatus status,
    required String options,
    this.savedTo = const Value.absent(),
    this.outputPath = const Value.absent(),
    this.error = const Value.absent(),
    this.pages = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required DateTime createdAt,
    this.finishedAt = const Value.absent(),
  }) : title = Value(title),
       format = Value(format),
       status = Value(status),
       options = Value(options),
       createdAt = Value(createdAt);
  static Insertable<Conversion> custom({
    Expression<int>? id,
    Expression<String>? book,
    Expression<String>? title,
    Expression<String>? format,
    Expression<String>? status,
    Expression<String>? options,
    Expression<String>? savedTo,
    Expression<String>? outputPath,
    Expression<String>? error,
    Expression<int>? pages,
    Expression<int>? sizeBytes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? finishedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (book != null) 'book': book,
      if (title != null) 'title': title,
      if (format != null) 'format': format,
      if (status != null) 'status': status,
      if (options != null) 'options': options,
      if (savedTo != null) 'saved_to': savedTo,
      if (outputPath != null) 'output_path': outputPath,
      if (error != null) 'error': error,
      if (pages != null) 'pages': pages,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (createdAt != null) 'created_at': createdAt,
      if (finishedAt != null) 'finished_at': finishedAt,
    });
  }

  ConversionsCompanion copyWith({
    Value<int>? id,
    Value<String?>? book,
    Value<String>? title,
    Value<String>? format,
    Value<ConversionStatus>? status,
    Value<String>? options,
    Value<String?>? savedTo,
    Value<String?>? outputPath,
    Value<String?>? error,
    Value<int?>? pages,
    Value<int?>? sizeBytes,
    Value<DateTime>? createdAt,
    Value<DateTime?>? finishedAt,
  }) {
    return ConversionsCompanion(
      id: id ?? this.id,
      book: book ?? this.book,
      title: title ?? this.title,
      format: format ?? this.format,
      status: status ?? this.status,
      options: options ?? this.options,
      savedTo: savedTo ?? this.savedTo,
      outputPath: outputPath ?? this.outputPath,
      error: error ?? this.error,
      pages: pages ?? this.pages,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ConversionsTable.$converterstatus.toSql(status.value),
      );
    }
    if (options.present) {
      map['options'] = Variable<String>(options.value);
    }
    if (savedTo.present) {
      map['saved_to'] = Variable<String>(savedTo.value);
    }
    if (outputPath.present) {
      map['output_path'] = Variable<String>(outputPath.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (pages.present) {
      map['pages'] = Variable<int>(pages.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversionsCompanion(')
          ..write('id: $id, ')
          ..write('book: $book, ')
          ..write('title: $title, ')
          ..write('format: $format, ')
          ..write('status: $status, ')
          ..write('options: $options, ')
          ..write('savedTo: $savedTo, ')
          ..write('outputPath: $outputPath, ')
          ..write('error: $error, ')
          ..write('pages: $pages, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String key;
  final String value;
  const Preference({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Preference copyWith({String? key, String? value}) =>
      Preference(key: key ?? this.key, value: value ?? this.value);
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preference &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Preference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LayoutCachesTable extends LayoutCaches
    with TableInfo<$LayoutCachesTable, LayoutCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LayoutCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookMeta = const VerificationMeta('book');
  @override
  late final GeneratedColumn<String> book = GeneratedColumn<String>(
    'book',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES books (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _layoutMeta = const VerificationMeta('layout');
  @override
  late final GeneratedColumn<String> layout = GeneratedColumn<String>(
    'layout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countsMeta = const VerificationMeta('counts');
  @override
  late final GeneratedColumn<String> counts = GeneratedColumn<String>(
    'counts',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [book, layout, counts];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'layout_caches';
  @override
  VerificationContext validateIntegrity(
    Insertable<LayoutCache> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book')) {
      context.handle(
        _bookMeta,
        book.isAcceptableOrUnknown(data['book']!, _bookMeta),
      );
    } else if (isInserting) {
      context.missing(_bookMeta);
    }
    if (data.containsKey('layout')) {
      context.handle(
        _layoutMeta,
        layout.isAcceptableOrUnknown(data['layout']!, _layoutMeta),
      );
    } else if (isInserting) {
      context.missing(_layoutMeta);
    }
    if (data.containsKey('counts')) {
      context.handle(
        _countsMeta,
        counts.isAcceptableOrUnknown(data['counts']!, _countsMeta),
      );
    } else if (isInserting) {
      context.missing(_countsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {book};
  @override
  LayoutCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LayoutCache(
      book: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book'],
      )!,
      layout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layout'],
      )!,
      counts: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}counts'],
      )!,
    );
  }

  @override
  $LayoutCachesTable createAlias(String alias) {
    return $LayoutCachesTable(attachedDatabase, alias);
  }
}

class LayoutCache extends DataClass implements Insertable<LayoutCache> {
  final String book;
  final String layout;
  final String counts;
  const LayoutCache({
    required this.book,
    required this.layout,
    required this.counts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book'] = Variable<String>(book);
    map['layout'] = Variable<String>(layout);
    map['counts'] = Variable<String>(counts);
    return map;
  }

  LayoutCachesCompanion toCompanion(bool nullToAbsent) {
    return LayoutCachesCompanion(
      book: Value(book),
      layout: Value(layout),
      counts: Value(counts),
    );
  }

  factory LayoutCache.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LayoutCache(
      book: serializer.fromJson<String>(json['book']),
      layout: serializer.fromJson<String>(json['layout']),
      counts: serializer.fromJson<String>(json['counts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book': serializer.toJson<String>(book),
      'layout': serializer.toJson<String>(layout),
      'counts': serializer.toJson<String>(counts),
    };
  }

  LayoutCache copyWith({String? book, String? layout, String? counts}) =>
      LayoutCache(
        book: book ?? this.book,
        layout: layout ?? this.layout,
        counts: counts ?? this.counts,
      );
  LayoutCache copyWithCompanion(LayoutCachesCompanion data) {
    return LayoutCache(
      book: data.book.present ? data.book.value : this.book,
      layout: data.layout.present ? data.layout.value : this.layout,
      counts: data.counts.present ? data.counts.value : this.counts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LayoutCache(')
          ..write('book: $book, ')
          ..write('layout: $layout, ')
          ..write('counts: $counts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(book, layout, counts);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LayoutCache &&
          other.book == this.book &&
          other.layout == this.layout &&
          other.counts == this.counts);
}

class LayoutCachesCompanion extends UpdateCompanion<LayoutCache> {
  final Value<String> book;
  final Value<String> layout;
  final Value<String> counts;
  final Value<int> rowid;
  const LayoutCachesCompanion({
    this.book = const Value.absent(),
    this.layout = const Value.absent(),
    this.counts = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LayoutCachesCompanion.insert({
    required String book,
    required String layout,
    required String counts,
    this.rowid = const Value.absent(),
  }) : book = Value(book),
       layout = Value(layout),
       counts = Value(counts);
  static Insertable<LayoutCache> custom({
    Expression<String>? book,
    Expression<String>? layout,
    Expression<String>? counts,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (book != null) 'book': book,
      if (layout != null) 'layout': layout,
      if (counts != null) 'counts': counts,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LayoutCachesCompanion copyWith({
    Value<String>? book,
    Value<String>? layout,
    Value<String>? counts,
    Value<int>? rowid,
  }) {
    return LayoutCachesCompanion(
      book: book ?? this.book,
      layout: layout ?? this.layout,
      counts: counts ?? this.counts,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (book.present) {
      map['book'] = Variable<String>(book.value);
    }
    if (layout.present) {
      map['layout'] = Variable<String>(layout.value);
    }
    if (counts.present) {
      map['counts'] = Variable<String>(counts.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LayoutCachesCompanion(')
          ..write('book: $book, ')
          ..write('layout: $layout, ')
          ..write('counts: $counts, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BooksTable books = $BooksTable(this);
  late final $ShelvesTable shelves = $ShelvesTable(this);
  late final $ShelfEntriesTable shelfEntries = $ShelfEntriesTable(this);
  late final $MarksTable marks = $MarksTable(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $ConversionsTable conversions = $ConversionsTable(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $LayoutCachesTable layoutCaches = $LayoutCachesTable(this);
  late final Index marksBook = Index(
    'marks_book',
    'CREATE INDEX marks_book ON marks (book, section, start)',
  );
  late final Index sessionsStarted = Index(
    'sessions_started',
    'CREATE INDEX sessions_started ON sessions (started_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    books,
    shelves,
    shelfEntries,
    marks,
    sessions,
    conversions,
    preferences,
    layoutCaches,
    marksBook,
    sessionsStarted,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shelves',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shelf_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('shelf_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('marks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sessions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('conversions', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'books',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('layout_caches', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$BooksTableCreateCompanionBuilder = BooksCompanion Function({
  required String id,
  required String title,
  required String sortTitle,
  Value<String?> author,
  Value<String?> publisher,
  Value<String?> published,
  Value<String?> language,
  Value<String?> isbn,
  Value<String?> description,
  required String format,
  required String fileName,
  required String filePath,
  Value<String?> readingPath,
  Value<String?> coverPath,
  Value<double> coverAspect,
  required int sizeBytes,
  required String checksum,
  required bool reflowable,
  Value<int?> pageCount,
  Value<bool> favourite,
  required DateTime addedAt,
  Value<DateTime?> openedAt,
  Value<DateTime?> finishedAt,
  Value<double> progress,
  Value<int> section,
  Value<int> offset,
  Value<int> pictures,
  Value<int> rowid,
});
typedef $$BooksTableUpdateCompanionBuilder = BooksCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> sortTitle,
  Value<String?> author,
  Value<String?> publisher,
  Value<String?> published,
  Value<String?> language,
  Value<String?> isbn,
  Value<String?> description,
  Value<String> format,
  Value<String> fileName,
  Value<String> filePath,
  Value<String?> readingPath,
  Value<String?> coverPath,
  Value<double> coverAspect,
  Value<int> sizeBytes,
  Value<String> checksum,
  Value<bool> reflowable,
  Value<int?> pageCount,
  Value<bool> favourite,
  Value<DateTime> addedAt,
  Value<DateTime?> openedAt,
  Value<DateTime?> finishedAt,
  Value<double> progress,
  Value<int> section,
  Value<int> offset,
  Value<int> pictures,
  Value<int> rowid,
});

final class $$BooksTableReferences
    extends BaseReferences<_$AppDatabase, $BooksTable, Book> {
  $$BooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ShelfEntriesTable, List<ShelfEntry>>
  _shelfEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.shelfEntries,
    aliasName: 'books__id__shelf_entries__book',
  );

  $$ShelfEntriesTableProcessedTableManager get shelfEntriesRefs {
    final manager = $$ShelfEntriesTableTableManager(
      $_db,
      $_db.shelfEntries,
    ).filter((f) => f.book.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_shelfEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MarksTable, List<Mark>> _marksRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.marks,
    aliasName: 'books__id__marks__book',
  );

  $$MarksTableProcessedTableManager get marksRefs {
    final manager = $$MarksTableTableManager(
      $_db,
      $_db.marks,
    ).filter((f) => f.book.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_marksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionsTable, List<ReadingSession>>
  _sessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessions,
    aliasName: 'books__id__sessions__book',
  );

  $$SessionsTableProcessedTableManager get sessionsRefs {
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.book.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ConversionsTable, List<Conversion>>
  _conversionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.conversions,
    aliasName: 'books__id__conversions__book',
  );

  $$ConversionsTableProcessedTableManager get conversionsRefs {
    final manager = $$ConversionsTableTableManager(
      $_db,
      $_db.conversions,
    ).filter((f) => f.book.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_conversionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LayoutCachesTable, List<LayoutCache>>
  _layoutCachesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.layoutCaches,
    aliasName: 'books__id__layout_caches__book',
  );

  $$LayoutCachesTableProcessedTableManager get layoutCachesRefs {
    final manager = $$LayoutCachesTableTableManager(
      $_db,
      $_db.layoutCaches,
    ).filter((f) => f.book.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_layoutCachesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BooksTableFilterComposer extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sortTitle => $composableBuilder(
    column: $table.sortTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get published => $composableBuilder(
    column: $table.published,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get isbn => $composableBuilder(
    column: $table.isbn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get readingPath => $composableBuilder(
    column: $table.readingPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get coverAspect => $composableBuilder(
    column: $table.coverAspect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reflowable => $composableBuilder(
    column: $table.reflowable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favourite => $composableBuilder(
    column: $table.favourite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offset => $composableBuilder(
    column: $table.offset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pictures => $composableBuilder(
    column: $table.pictures,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> shelfEntriesRefs(
    Expression<bool> Function($$ShelfEntriesTableFilterComposer f) f,
  ) {
    final $$ShelfEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shelfEntries,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelfEntriesTableFilterComposer(
            $db: $db,
            $table: $db.shelfEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> marksRefs(
    Expression<bool> Function($$MarksTableFilterComposer f) f,
  ) {
    final $$MarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marks,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarksTableFilterComposer(
            $db: $db,
            $table: $db.marks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionsRefs(
    Expression<bool> Function($$SessionsTableFilterComposer f) f,
  ) {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> conversionsRefs(
    Expression<bool> Function($$ConversionsTableFilterComposer f) f,
  ) {
    final $$ConversionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conversions,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversionsTableFilterComposer(
            $db: $db,
            $table: $db.conversions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> layoutCachesRefs(
    Expression<bool> Function($$LayoutCachesTableFilterComposer f) f,
  ) {
    final $$LayoutCachesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.layoutCaches,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LayoutCachesTableFilterComposer(
            $db: $db,
            $table: $db.layoutCaches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableOrderingComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortTitle => $composableBuilder(
    column: $table.sortTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publisher => $composableBuilder(
    column: $table.publisher,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get published => $composableBuilder(
    column: $table.published,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get isbn => $composableBuilder(
    column: $table.isbn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get readingPath => $composableBuilder(
    column: $table.readingPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get coverAspect => $composableBuilder(
    column: $table.coverAspect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksum => $composableBuilder(
    column: $table.checksum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reflowable => $composableBuilder(
    column: $table.reflowable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favourite => $composableBuilder(
    column: $table.favourite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offset => $composableBuilder(
    column: $table.offset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pictures => $composableBuilder(
    column: $table.pictures,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get sortTitle =>
      $composableBuilder(column: $table.sortTitle, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get published =>
      $composableBuilder(column: $table.published, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get isbn =>
      $composableBuilder(column: $table.isbn, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get readingPath => $composableBuilder(
    column: $table.readingPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<double> get coverAspect => $composableBuilder(
    column: $table.coverAspect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get checksum =>
      $composableBuilder(column: $table.checksum, builder: (column) => column);

  GeneratedColumn<bool> get reflowable => $composableBuilder(
    column: $table.reflowable,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<bool> get favourite =>
      $composableBuilder(column: $table.favourite, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<int> get offset =>
      $composableBuilder(column: $table.offset, builder: (column) => column);

  GeneratedColumn<int> get pictures =>
      $composableBuilder(column: $table.pictures, builder: (column) => column);

  Expression<T> shelfEntriesRefs<T extends Object>(
    Expression<T> Function($$ShelfEntriesTableAnnotationComposer a) f,
  ) {
    final $$ShelfEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shelfEntries,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelfEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.shelfEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> marksRefs<T extends Object>(
    Expression<T> Function($$MarksTableAnnotationComposer a) f,
  ) {
    final $$MarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.marks,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MarksTableAnnotationComposer(
            $db: $db,
            $table: $db.marks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sessionsRefs<T extends Object>(
    Expression<T> Function($$SessionsTableAnnotationComposer a) f,
  ) {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> conversionsRefs<T extends Object>(
    Expression<T> Function($$ConversionsTableAnnotationComposer a) f,
  ) {
    final $$ConversionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conversions,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversionsTableAnnotationComposer(
            $db: $db,
            $table: $db.conversions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> layoutCachesRefs<T extends Object>(
    Expression<T> Function($$LayoutCachesTableAnnotationComposer a) f,
  ) {
    final $$LayoutCachesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.layoutCaches,
      getReferencedColumn: (t) => t.book,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LayoutCachesTableAnnotationComposer(
            $db: $db,
            $table: $db.layoutCaches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BooksTable,
          Book,
          $$BooksTableFilterComposer,
          $$BooksTableOrderingComposer,
          $$BooksTableAnnotationComposer,
          $$BooksTableCreateCompanionBuilder,
          $$BooksTableUpdateCompanionBuilder,
          (Book, $$BooksTableReferences),
          Book,
          PrefetchHooks Function({
            bool shelfEntriesRefs,
            bool marksRefs,
            bool sessionsRefs,
            bool conversionsRefs,
            bool layoutCachesRefs,
          })
        > {
  $$BooksTableTableManager(_$AppDatabase db, $BooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> sortTitle = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<String?> published = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> isbn = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String?> readingPath = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<double> coverAspect = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> checksum = const Value.absent(),
                Value<bool> reflowable = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<bool> favourite = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> section = const Value.absent(),
                Value<int> offset = const Value.absent(),
                Value<int> pictures = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion(
                id: id,
                title: title,
                sortTitle: sortTitle,
                author: author,
                publisher: publisher,
                published: published,
                language: language,
                isbn: isbn,
                description: description,
                format: format,
                fileName: fileName,
                filePath: filePath,
                readingPath: readingPath,
                coverPath: coverPath,
                coverAspect: coverAspect,
                sizeBytes: sizeBytes,
                checksum: checksum,
                reflowable: reflowable,
                pageCount: pageCount,
                favourite: favourite,
                addedAt: addedAt,
                openedAt: openedAt,
                finishedAt: finishedAt,
                progress: progress,
                section: section,
                offset: offset,
                pictures: pictures,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String sortTitle,
                Value<String?> author = const Value.absent(),
                Value<String?> publisher = const Value.absent(),
                Value<String?> published = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String?> isbn = const Value.absent(),
                Value<String?> description = const Value.absent(),
                required String format,
                required String fileName,
                required String filePath,
                Value<String?> readingPath = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<double> coverAspect = const Value.absent(),
                required int sizeBytes,
                required String checksum,
                required bool reflowable,
                Value<int?> pageCount = const Value.absent(),
                Value<bool> favourite = const Value.absent(),
                required DateTime addedAt,
                Value<DateTime?> openedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int> section = const Value.absent(),
                Value<int> offset = const Value.absent(),
                Value<int> pictures = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BooksCompanion.insert(
                id: id,
                title: title,
                sortTitle: sortTitle,
                author: author,
                publisher: publisher,
                published: published,
                language: language,
                isbn: isbn,
                description: description,
                format: format,
                fileName: fileName,
                filePath: filePath,
                readingPath: readingPath,
                coverPath: coverPath,
                coverAspect: coverAspect,
                sizeBytes: sizeBytes,
                checksum: checksum,
                reflowable: reflowable,
                pageCount: pageCount,
                favourite: favourite,
                addedAt: addedAt,
                openedAt: openedAt,
                finishedAt: finishedAt,
                progress: progress,
                section: section,
                offset: offset,
                pictures: pictures,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BooksTable, Book>(table),
                  $$BooksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                shelfEntriesRefs = false,
                marksRefs = false,
                sessionsRefs = false,
                conversionsRefs = false,
                layoutCachesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (shelfEntriesRefs) db.shelfEntries,
                    if (marksRefs) db.marks,
                    if (sessionsRefs) db.sessions,
                    if (conversionsRefs) db.conversions,
                    if (layoutCachesRefs) db.layoutCaches,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (shelfEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          ShelfEntry,
                          $ShelfEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._shelfEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).shelfEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'book',
                          typedResults: items,
                        ),
                      if (marksRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          Mark,
                          $MarksTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._marksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(db, table, p0).marksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'book',
                          typedResults: items,
                        ),
                      if (sessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          ReadingSession,
                          $SessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._sessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'book',
                          typedResults: items,
                        ),
                      if (conversionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          Conversion,
                          $ConversionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._conversionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).conversionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'book',
                          typedResults: items,
                        ),
                      if (layoutCachesRefs)
                        await $_getPrefetchedDataByColumns<
                          Book,
                          $BooksTable,
                          LayoutCache,
                          $LayoutCachesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BooksTableReferences
                              ._layoutCachesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BooksTableReferences(
                                db,
                                table,
                                p0,
                              ).layoutCachesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'book',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BooksTable,
      Book,
      $$BooksTableFilterComposer,
      $$BooksTableOrderingComposer,
      $$BooksTableAnnotationComposer,
      $$BooksTableCreateCompanionBuilder,
      $$BooksTableUpdateCompanionBuilder,
      (Book, $$BooksTableReferences),
      Book,
      PrefetchHooks Function({
        bool shelfEntriesRefs,
        bool marksRefs,
        bool sessionsRefs,
        bool conversionsRefs,
        bool layoutCachesRefs,
      })
    >;
typedef $$ShelvesTableCreateCompanionBuilder = ShelvesCompanion Function({
  Value<int> id,
  required String name,
  required DateTime createdAt,
});
typedef $$ShelvesTableUpdateCompanionBuilder = ShelvesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<DateTime> createdAt,
});

final class $$ShelvesTableReferences
    extends BaseReferences<_$AppDatabase, $ShelvesTable, Shelf> {
  $$ShelvesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ShelfEntriesTable, List<ShelfEntry>>
  _shelfEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.shelfEntries,
    aliasName: 'shelves__id__shelf_entries__shelf',
  );

  $$ShelfEntriesTableProcessedTableManager get shelfEntriesRefs {
    final manager = $$ShelfEntriesTableTableManager(
      $_db,
      $_db.shelfEntries,
    ).filter((f) => f.shelf.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_shelfEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ShelvesTableFilterComposer
    extends Composer<_$AppDatabase, $ShelvesTable> {
  $$ShelvesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> shelfEntriesRefs(
    Expression<bool> Function($$ShelfEntriesTableFilterComposer f) f,
  ) {
    final $$ShelfEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shelfEntries,
      getReferencedColumn: (t) => t.shelf,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelfEntriesTableFilterComposer(
            $db: $db,
            $table: $db.shelfEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShelvesTableOrderingComposer
    extends Composer<_$AppDatabase, $ShelvesTable> {
  $$ShelvesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShelvesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShelvesTable> {
  $$ShelvesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> shelfEntriesRefs<T extends Object>(
    Expression<T> Function($$ShelfEntriesTableAnnotationComposer a) f,
  ) {
    final $$ShelfEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shelfEntries,
      getReferencedColumn: (t) => t.shelf,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelfEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.shelfEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ShelvesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShelvesTable,
          Shelf,
          $$ShelvesTableFilterComposer,
          $$ShelvesTableOrderingComposer,
          $$ShelvesTableAnnotationComposer,
          $$ShelvesTableCreateCompanionBuilder,
          $$ShelvesTableUpdateCompanionBuilder,
          (Shelf, $$ShelvesTableReferences),
          Shelf,
          PrefetchHooks Function({bool shelfEntriesRefs})
        > {
  $$ShelvesTableTableManager(_$AppDatabase db, $ShelvesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShelvesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShelvesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShelvesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) => ShelvesCompanion(id: id, name: name, createdAt: createdAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime createdAt,
              }) => ShelvesCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShelvesTable, Shelf>(table),
                  $$ShelvesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shelfEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (shelfEntriesRefs) db.shelfEntries],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (shelfEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      Shelf,
                      $ShelvesTable,
                      ShelfEntry,
                      $ShelfEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ShelvesTableReferences
                          ._shelfEntriesRefsTable(db),
                      managerFromTypedResult: (p0) => $$ShelvesTableReferences(
                        db,
                        table,
                        p0,
                      ).shelfEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'shelf',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ShelvesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShelvesTable,
      Shelf,
      $$ShelvesTableFilterComposer,
      $$ShelvesTableOrderingComposer,
      $$ShelvesTableAnnotationComposer,
      $$ShelvesTableCreateCompanionBuilder,
      $$ShelvesTableUpdateCompanionBuilder,
      (Shelf, $$ShelvesTableReferences),
      Shelf,
      PrefetchHooks Function({bool shelfEntriesRefs})
    >;
typedef $$ShelfEntriesTableCreateCompanionBuilder =
    ShelfEntriesCompanion Function({
      required int shelf,
      required String book,
      Value<int> rowid,
    });
typedef $$ShelfEntriesTableUpdateCompanionBuilder =
    ShelfEntriesCompanion Function({
      Value<int> shelf,
      Value<String> book,
      Value<int> rowid,
    });

final class $$ShelfEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $ShelfEntriesTable, ShelfEntry> {
  $$ShelfEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ShelvesTable _shelfTable(_$AppDatabase db) =>
      db.shelves.createAlias('shelf_entries__shelf__shelves__id');

  $$ShelvesTableProcessedTableManager get shelf {
    final $_column = $_itemColumn<int>('shelf')!;

    final manager = $$ShelvesTableTableManager(
      $_db,
      $_db.shelves,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_shelfTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BooksTable _bookTable(_$AppDatabase db) =>
      db.books.createAlias('shelf_entries__book__books__id');

  $$BooksTableProcessedTableManager get book {
    final $_column = $_itemColumn<String>('book')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShelfEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ShelfEntriesTable> {
  $$ShelfEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ShelvesTableFilterComposer get shelf {
    final $$ShelvesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shelf,
      referencedTable: $db.shelves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelvesTableFilterComposer(
            $db: $db,
            $table: $db.shelves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BooksTableFilterComposer get book {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShelfEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ShelfEntriesTable> {
  $$ShelfEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ShelvesTableOrderingComposer get shelf {
    final $$ShelvesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shelf,
      referencedTable: $db.shelves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelvesTableOrderingComposer(
            $db: $db,
            $table: $db.shelves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BooksTableOrderingComposer get book {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShelfEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShelfEntriesTable> {
  $$ShelfEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ShelvesTableAnnotationComposer get shelf {
    final $$ShelvesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.shelf,
      referencedTable: $db.shelves,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShelvesTableAnnotationComposer(
            $db: $db,
            $table: $db.shelves,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BooksTableAnnotationComposer get book {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShelfEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShelfEntriesTable,
          ShelfEntry,
          $$ShelfEntriesTableFilterComposer,
          $$ShelfEntriesTableOrderingComposer,
          $$ShelfEntriesTableAnnotationComposer,
          $$ShelfEntriesTableCreateCompanionBuilder,
          $$ShelfEntriesTableUpdateCompanionBuilder,
          (ShelfEntry, $$ShelfEntriesTableReferences),
          ShelfEntry,
          PrefetchHooks Function({bool shelf, bool book})
        > {
  $$ShelfEntriesTableTableManager(_$AppDatabase db, $ShelfEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShelfEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShelfEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShelfEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> shelf = const Value.absent(),
            Value<String> book = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ShelfEntriesCompanion(shelf: shelf, book: book, rowid: rowid),
          createCompanionCallback:
              ({
                required int shelf,
                required String book,
                Value<int> rowid = const Value.absent(),
              }) => ShelfEntriesCompanion.insert(
                shelf: shelf,
                book: book,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShelfEntriesTable, ShelfEntry>(table),
                  $$ShelfEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({shelf = false, book = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (shelf) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.shelf,
                        referencedTable: $$ShelfEntriesTableReferences
                            ._shelfTable(db),
                        referencedColumn: $$ShelfEntriesTableReferences
                            ._shelfTable(db)
                            .id,
                      ) as T;
                    }
                    if (book) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.book,
                        referencedTable: $$ShelfEntriesTableReferences
                            ._bookTable(db),
                        referencedColumn: $$ShelfEntriesTableReferences
                            ._bookTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShelfEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShelfEntriesTable,
      ShelfEntry,
      $$ShelfEntriesTableFilterComposer,
      $$ShelfEntriesTableOrderingComposer,
      $$ShelfEntriesTableAnnotationComposer,
      $$ShelfEntriesTableCreateCompanionBuilder,
      $$ShelfEntriesTableUpdateCompanionBuilder,
      (ShelfEntry, $$ShelfEntriesTableReferences),
      ShelfEntry,
      PrefetchHooks Function({bool shelf, bool book})
    >;
typedef $$MarksTableCreateCompanionBuilder = MarksCompanion Function({
  Value<int> id,
  required String book,
  Value<String?> color,
  required int section,
  required int start,
  required int end,
  required String quote,
  Value<String> note,
  Value<String?> chapterTitle,
  required DateTime createdAt,
});
typedef $$MarksTableUpdateCompanionBuilder = MarksCompanion Function({
  Value<int> id,
  Value<String> book,
  Value<String?> color,
  Value<int> section,
  Value<int> start,
  Value<int> end,
  Value<String> quote,
  Value<String> note,
  Value<String?> chapterTitle,
  Value<DateTime> createdAt,
});

final class $$MarksTableReferences
    extends BaseReferences<_$AppDatabase, $MarksTable, Mark> {
  $$MarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookTable(_$AppDatabase db) =>
      db.books.createAlias('marks__book__books__id');

  $$BooksTableProcessedTableManager get book {
    final $_column = $_itemColumn<String>('book')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MarksTableFilterComposer extends Composer<_$AppDatabase, $MarksTable> {
  $$MarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get book {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MarksTableOrderingComposer
    extends Composer<_$AppDatabase, $MarksTable> {
  $$MarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get end => $composableBuilder(
    column: $table.end,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get book {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $MarksTable> {
  $$MarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<int> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<int> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<String> get quote =>
      $composableBuilder(column: $table.quote, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get chapterTitle => $composableBuilder(
    column: $table.chapterTitle,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get book {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MarksTable,
          Mark,
          $$MarksTableFilterComposer,
          $$MarksTableOrderingComposer,
          $$MarksTableAnnotationComposer,
          $$MarksTableCreateCompanionBuilder,
          $$MarksTableUpdateCompanionBuilder,
          (Mark, $$MarksTableReferences),
          Mark,
          PrefetchHooks Function({bool book})
        > {
  $$MarksTableTableManager(_$AppDatabase db, $MarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> book = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> section = const Value.absent(),
                Value<int> start = const Value.absent(),
                Value<int> end = const Value.absent(),
                Value<String> quote = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> chapterTitle = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MarksCompanion(
                id: id,
                book: book,
                color: color,
                section: section,
                start: start,
                end: end,
                quote: quote,
                note: note,
                chapterTitle: chapterTitle,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String book,
                Value<String?> color = const Value.absent(),
                required int section,
                required int start,
                required int end,
                required String quote,
                Value<String> note = const Value.absent(),
                Value<String?> chapterTitle = const Value.absent(),
                required DateTime createdAt,
              }) => MarksCompanion.insert(
                id: id,
                book: book,
                color: color,
                section: section,
                start: start,
                end: end,
                quote: quote,
                note: note,
                chapterTitle: chapterTitle,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MarksTable, Mark>(table),
                  $$MarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({book = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (book) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.book,
                        referencedTable: $$MarksTableReferences._bookTable(db),
                        referencedColumn: $$MarksTableReferences
                            ._bookTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MarksTable,
      Mark,
      $$MarksTableFilterComposer,
      $$MarksTableOrderingComposer,
      $$MarksTableAnnotationComposer,
      $$MarksTableCreateCompanionBuilder,
      $$MarksTableUpdateCompanionBuilder,
      (Mark, $$MarksTableReferences),
      Mark,
      PrefetchHooks Function({bool book})
    >;
typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  required String book,
  required DateTime startedAt,
  required int seconds,
  required int pages,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<String> book,
  Value<DateTime> startedAt,
  Value<int> seconds,
  Value<int> pages,
});

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, ReadingSession> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookTable(_$AppDatabase db) =>
      db.books.createAlias('sessions__book__books__id');

  $$BooksTableProcessedTableManager get book {
    final $_column = $_itemColumn<String>('book')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get book {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get book {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);

  GeneratedColumn<int> get pages =>
      $composableBuilder(column: $table.pages, builder: (column) => column);

  $$BooksTableAnnotationComposer get book {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          ReadingSession,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (ReadingSession, $$SessionsTableReferences),
          ReadingSession,
          PrefetchHooks Function({bool book})
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> book = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<int> pages = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                book: book,
                startedAt: startedAt,
                seconds: seconds,
                pages: pages,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String book,
                required DateTime startedAt,
                required int seconds,
                required int pages,
              }) => SessionsCompanion.insert(
                id: id,
                book: book,
                startedAt: startedAt,
                seconds: seconds,
                pages: pages,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionsTable, ReadingSession>(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({book = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (book) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.book,
                        referencedTable: $$SessionsTableReferences._bookTable(
                          db,
                        ),
                        referencedColumn: $$SessionsTableReferences
                            ._bookTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      ReadingSession,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (ReadingSession, $$SessionsTableReferences),
      ReadingSession,
      PrefetchHooks Function({bool book})
    >;
typedef $$ConversionsTableCreateCompanionBuilder =
    ConversionsCompanion Function({
      Value<int> id,
      Value<String?> book,
      required String title,
      required String format,
      required ConversionStatus status,
      required String options,
      Value<String?> savedTo,
      Value<String?> outputPath,
      Value<String?> error,
      Value<int?> pages,
      Value<int?> sizeBytes,
      required DateTime createdAt,
      Value<DateTime?> finishedAt,
    });
typedef $$ConversionsTableUpdateCompanionBuilder =
    ConversionsCompanion Function({
      Value<int> id,
      Value<String?> book,
      Value<String> title,
      Value<String> format,
      Value<ConversionStatus> status,
      Value<String> options,
      Value<String?> savedTo,
      Value<String?> outputPath,
      Value<String?> error,
      Value<int?> pages,
      Value<int?> sizeBytes,
      Value<DateTime> createdAt,
      Value<DateTime?> finishedAt,
    });

final class $$ConversionsTableReferences
    extends BaseReferences<_$AppDatabase, $ConversionsTable, Conversion> {
  $$ConversionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookTable(_$AppDatabase db) =>
      db.books.createAlias('conversions__book__books__id');

  $$BooksTableProcessedTableManager? get book {
    final $_column = $_itemColumn<String>('book');
    if ($_column == null) return null;
    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ConversionsTableFilterComposer
    extends Composer<_$AppDatabase, $ConversionsTable> {
  $$ConversionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ConversionStatus, ConversionStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get options => $composableBuilder(
    column: $table.options,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedTo => $composableBuilder(
    column: $table.savedTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get book {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConversionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConversionsTable> {
  $$ConversionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get options => $composableBuilder(
    column: $table.options,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedTo => $composableBuilder(
    column: $table.savedTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get book {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConversionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConversionsTable> {
  $$ConversionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ConversionStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get options =>
      $composableBuilder(column: $table.options, builder: (column) => column);

  GeneratedColumn<String> get savedTo =>
      $composableBuilder(column: $table.savedTo, builder: (column) => column);

  GeneratedColumn<String> get outputPath => $composableBuilder(
    column: $table.outputPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<int> get pages =>
      $composableBuilder(column: $table.pages, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  $$BooksTableAnnotationComposer get book {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ConversionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConversionsTable,
          Conversion,
          $$ConversionsTableFilterComposer,
          $$ConversionsTableOrderingComposer,
          $$ConversionsTableAnnotationComposer,
          $$ConversionsTableCreateCompanionBuilder,
          $$ConversionsTableUpdateCompanionBuilder,
          (Conversion, $$ConversionsTableReferences),
          Conversion,
          PrefetchHooks Function({bool book})
        > {
  $$ConversionsTableTableManager(_$AppDatabase db, $ConversionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> book = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<ConversionStatus> status = const Value.absent(),
                Value<String> options = const Value.absent(),
                Value<String?> savedTo = const Value.absent(),
                Value<String?> outputPath = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int?> pages = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
              }) => ConversionsCompanion(
                id: id,
                book: book,
                title: title,
                format: format,
                status: status,
                options: options,
                savedTo: savedTo,
                outputPath: outputPath,
                error: error,
                pages: pages,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                finishedAt: finishedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> book = const Value.absent(),
                required String title,
                required String format,
                required ConversionStatus status,
                required String options,
                Value<String?> savedTo = const Value.absent(),
                Value<String?> outputPath = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int?> pages = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> finishedAt = const Value.absent(),
              }) => ConversionsCompanion.insert(
                id: id,
                book: book,
                title: title,
                format: format,
                status: status,
                options: options,
                savedTo: savedTo,
                outputPath: outputPath,
                error: error,
                pages: pages,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                finishedAt: finishedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConversionsTable, Conversion>(table),
                  $$ConversionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({book = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (book) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.book,
                        referencedTable: $$ConversionsTableReferences
                            ._bookTable(db),
                        referencedColumn: $$ConversionsTableReferences
                            ._bookTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ConversionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConversionsTable,
      Conversion,
      $$ConversionsTableFilterComposer,
      $$ConversionsTableOrderingComposer,
      $$ConversionsTableAnnotationComposer,
      $$ConversionsTableCreateCompanionBuilder,
      $$ConversionsTableUpdateCompanionBuilder,
      (Conversion, $$ConversionsTableReferences),
      Conversion,
      PrefetchHooks Function({bool book})
    >;
typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferencesTable,
          Preference,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (
            Preference,
            BaseReferences<_$AppDatabase, $PreferencesTable, Preference>,
          ),
          Preference,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableManager(_$AppDatabase db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, Preference>(table),
                  BaseReferences<_$AppDatabase, $PreferencesTable, Preference>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferencesTable,
      Preference,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (
        Preference,
        BaseReferences<_$AppDatabase, $PreferencesTable, Preference>,
      ),
      Preference,
      PrefetchHooks Function()
    >;
typedef $$LayoutCachesTableCreateCompanionBuilder =
    LayoutCachesCompanion Function({
      required String book,
      required String layout,
      required String counts,
      Value<int> rowid,
    });
typedef $$LayoutCachesTableUpdateCompanionBuilder =
    LayoutCachesCompanion Function({
      Value<String> book,
      Value<String> layout,
      Value<String> counts,
      Value<int> rowid,
    });

final class $$LayoutCachesTableReferences
    extends BaseReferences<_$AppDatabase, $LayoutCachesTable, LayoutCache> {
  $$LayoutCachesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookTable(_$AppDatabase db) =>
      db.books.createAlias('layout_caches__book__books__id');

  $$BooksTableProcessedTableManager get book {
    final $_column = $_itemColumn<String>('book')!;

    final manager = $$BooksTableTableManager(
      $_db,
      $_db.books,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LayoutCachesTableFilterComposer
    extends Composer<_$AppDatabase, $LayoutCachesTable> {
  $$LayoutCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get layout => $composableBuilder(
    column: $table.layout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get counts => $composableBuilder(
    column: $table.counts,
    builder: (column) => ColumnFilters(column),
  );

  $$BooksTableFilterComposer get book {
    final $$BooksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableFilterComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LayoutCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $LayoutCachesTable> {
  $$LayoutCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get layout => $composableBuilder(
    column: $table.layout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get counts => $composableBuilder(
    column: $table.counts,
    builder: (column) => ColumnOrderings(column),
  );

  $$BooksTableOrderingComposer get book {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableOrderingComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LayoutCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LayoutCachesTable> {
  $$LayoutCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get layout =>
      $composableBuilder(column: $table.layout, builder: (column) => column);

  GeneratedColumn<String> get counts =>
      $composableBuilder(column: $table.counts, builder: (column) => column);

  $$BooksTableAnnotationComposer get book {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.book,
      referencedTable: $db.books,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BooksTableAnnotationComposer(
            $db: $db,
            $table: $db.books,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LayoutCachesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LayoutCachesTable,
          LayoutCache,
          $$LayoutCachesTableFilterComposer,
          $$LayoutCachesTableOrderingComposer,
          $$LayoutCachesTableAnnotationComposer,
          $$LayoutCachesTableCreateCompanionBuilder,
          $$LayoutCachesTableUpdateCompanionBuilder,
          (LayoutCache, $$LayoutCachesTableReferences),
          LayoutCache,
          PrefetchHooks Function({bool book})
        > {
  $$LayoutCachesTableTableManager(_$AppDatabase db, $LayoutCachesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LayoutCachesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LayoutCachesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LayoutCachesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> book = const Value.absent(),
                Value<String> layout = const Value.absent(),
                Value<String> counts = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LayoutCachesCompanion(
                book: book,
                layout: layout,
                counts: counts,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String book,
                required String layout,
                required String counts,
                Value<int> rowid = const Value.absent(),
              }) => LayoutCachesCompanion.insert(
                book: book,
                layout: layout,
                counts: counts,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LayoutCachesTable, LayoutCache>(table),
                  $$LayoutCachesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({book = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (book) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.book,
                        referencedTable: $$LayoutCachesTableReferences
                            ._bookTable(db),
                        referencedColumn: $$LayoutCachesTableReferences
                            ._bookTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LayoutCachesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LayoutCachesTable,
      LayoutCache,
      $$LayoutCachesTableFilterComposer,
      $$LayoutCachesTableOrderingComposer,
      $$LayoutCachesTableAnnotationComposer,
      $$LayoutCachesTableCreateCompanionBuilder,
      $$LayoutCachesTableUpdateCompanionBuilder,
      (LayoutCache, $$LayoutCachesTableReferences),
      LayoutCache,
      PrefetchHooks Function({bool book})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$ShelvesTableTableManager get shelves =>
      $$ShelvesTableTableManager(_db, _db.shelves);
  $$ShelfEntriesTableTableManager get shelfEntries =>
      $$ShelfEntriesTableTableManager(_db, _db.shelfEntries);
  $$MarksTableTableManager get marks =>
      $$MarksTableTableManager(_db, _db.marks);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$ConversionsTableTableManager get conversions =>
      $$ConversionsTableTableManager(_db, _db.conversions);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
  $$LayoutCachesTableTableManager get layoutCaches =>
      $$LayoutCachesTableTableManager(_db, _db.layoutCaches);
}

enum DocumentFormat {
  txt,
  markdown,
  pdf,
  epub,
  docx;

  String get displayName {
    switch (this) {
      case DocumentFormat.txt:
        return 'TXT文本';
      case DocumentFormat.markdown:
        return 'Markdown';
      case DocumentFormat.pdf:
        return 'PDF文档';
      case DocumentFormat.epub:
        return 'EPUB电子书';
      case DocumentFormat.docx:
        return 'Word文档';
    }
  }

  List<String> get extensions {
    switch (this) {
      case DocumentFormat.txt:
        return ['txt'];
      case DocumentFormat.markdown:
        return ['md', 'markdown'];
      case DocumentFormat.pdf:
        return ['pdf'];
      case DocumentFormat.epub:
        return ['epub'];
      case DocumentFormat.docx:
        return ['docx', 'doc'];
    }
  }

  static DocumentFormat? fromExtension(String extension) {
    for (final format in DocumentFormat.values) {
      if (format.extensions.contains(extension.toLowerCase())) {
        return format;
      }
    }
    return null;
  }
}
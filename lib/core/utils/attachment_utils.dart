const allowedDocumentExtensions = <String>[
  'pdf',
  'doc',
  'docx',
  'txt',
  'ppt',
  'pptx',
];

const _imageExtensions = <String>{
  'jpg',
  'jpeg',
  'png',
  'gif',
  'webp',
  'bmp',
  'heic',
  'heif',
};

/// Returns the filename portion of a local path or server relative path.
String attachmentFileName(String path) {
  final normalized = path.split('?').first;
  final segments = normalized.split(RegExp(r'[\\/]'));
  return segments.isEmpty ? path : segments.last;
}

/// Returns the uppercase extension (without dot) of [path], or empty string.
String attachmentExtension(String path) {
  final name = attachmentFileName(path);
  final dot = name.lastIndexOf('.');
  if (dot <= 0 || dot == name.length - 1) return '';
  return name.substring(dot + 1).toUpperCase();
}

/// Returns `true` when [path] points to a common image format.
bool isImageFilePath(String path) {
  final ext = attachmentExtension(path).toLowerCase();
  return _imageExtensions.contains(ext);
}

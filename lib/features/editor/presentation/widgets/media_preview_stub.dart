import 'package:flutter/widgets.dart';

/// File-backed preview for stored photos / thumbnails.
Widget thumbnailImage(String file) => Image.asset(file, fit: BoxFit.cover);

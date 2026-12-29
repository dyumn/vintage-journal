import 'dart:io';

import 'package:flutter/material.dart';

/// File-backed preview for stored photos / thumbnails.
Widget thumbnailImage(String file) => Image.file(File(file), fit: BoxFit.cover, errorBuilder: (_, _, _) => const Icon(Icons.image_outlined, size: 28));

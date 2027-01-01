import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vintage_journal/core/db/app_database.dart';
import 'package:vintage_journal/core/db/database_providers.dart';
import 'package:vintage_journal/core/navigation/app_routes.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/application/editor_args.dart';
import 'package:vintage_journal/features/editor/application/editor_media_actions.dart';
import 'package:vintage_journal/features/editor/application/editor_metadata_actions.dart';
import 'package:vintage_journal/features/editor/application/entry_save_service.dart';
import 'package:vintage_journal/features/editor/application/quill_text.dart';
import 'package:vintage_journal/features/editor/domain/editor_options.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_canvas.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_date_header.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_folio.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_status_footer.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_top_bar.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/editor_toolbar.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/toolbar_sheets.dart';
import 'package:vintage_journal/features/timeline/presentation/widgets/date_labels.dart';

part 'entry_editor_state.dart';
part 'entry_editor_actions.dart';
part 'entry_editor_persistence.dart';

/// Rich entry editor (plan §3.2-3). New entry, edit existing
/// ([EditorArgs.entryId]) or pre-filled from a Template / Inspiration bundle.
class EntryEditorScreen extends ConsumerStatefulWidget {
  const EntryEditorScreen({super.key, this.args = EditorArgs.today});

  final EditorArgs args;

  @override
  ConsumerState<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

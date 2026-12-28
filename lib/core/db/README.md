# core/db

Local-first store (drift + SQLite + FTS5), plan section 4. app_database.dart (schemaVersion 1, FTS5 index), tables/ (one per plan table), repositories/ (entry, notebook, mood, tag, template, settings), seed/ (notebook, 8 moods, 4 templates, 5 inspiration categories), database_providers.dart, database_connection*.dart (native vs web stub).

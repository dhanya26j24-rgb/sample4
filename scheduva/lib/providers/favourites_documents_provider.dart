import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../storage/local_storage.dart';

class DocumentItem {
  final String id;
  final String name;
  final bool isReady;

  const DocumentItem({
    required this.id,
    required this.name,
    this.isReady = false,
  });

  DocumentItem copyWith({bool? isReady}) {
    return DocumentItem(
      id: id,
      name: name,
      isReady: isReady ?? this.isReady,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'isReady': isReady};

  factory DocumentItem.fromJson(Map<String, dynamic> json) => DocumentItem(
        id: json['id'] as String,
        name: json['name'] as String,
        isReady: (json['isReady'] as bool?) ?? false,
      );
}

class FavouritesDocumentsProvider extends ChangeNotifier {
  FavouritesDocumentsProvider({
    LocalStorage? storage,
    Uuid? uuid,
  })  : _storage = storage ?? const LocalStorage(),
        _uuid = uuid ?? const Uuid();

  static const String _favouritesKey = 'scheduva_favourite_schemes';
  static const String _documentsKey = 'scheduva_documents_checklist';

  final LocalStorage _storage;
  final Uuid _uuid;

  Set<String> _favouriteIds = {};
  List<DocumentItem> _documents = [];

  Set<String> get favouriteIds => Set.unmodifiable(_favouriteIds);
  List<DocumentItem> get documents => List.unmodifiable(_documents);

  int get completedDocumentsCount => _documents.where((d) => d.isReady).length;
  int get totalDocumentsCount => _documents.length;
  double get documentCompletionRate => _documents.isEmpty
      ? 0.0
      : completedDocumentsCount / _documents.length;
  int get documentCompletionPercentage => (documentCompletionRate * 100).round();

  bool isFavourite(String schemeId) => _favouriteIds.contains(schemeId);

  Future<void> loadAll() async {
    final favRaw = await _storage.readString(_favouritesKey);
    if (favRaw != null && favRaw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(favRaw) as List<dynamic>;
      _favouriteIds = decoded.cast<String>().toSet();
    }

    final docRaw = await _storage.readString(_documentsKey);
    if (docRaw != null && docRaw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(docRaw) as List<dynamic>;
      _documents = decoded
          .map((e) => DocumentItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _documents = [
        DocumentItem(id: _uuid.v4(), name: 'Government Photo ID (Aadhaar / Passport)'),
        DocumentItem(id: _uuid.v4(), name: 'Address Proof (Utility Bill / Ration Card)'),
        DocumentItem(id: _uuid.v4(), name: 'Income Certificate'),
        DocumentItem(id: _uuid.v4(), name: 'Bank Passbook Copy'),
        DocumentItem(id: _uuid.v4(), name: 'Passport-size Photograph'),
      ];
    }
    notifyListeners();
  }

  Future<void> toggleFavourite(String schemeId) async {
    if (_favouriteIds.contains(schemeId)) {
      _favouriteIds.remove(schemeId);
    } else {
      _favouriteIds.add(schemeId);
    }
    notifyListeners();
    await _storage.writeString(
      _favouritesKey,
      jsonEncode(_favouriteIds.toList()),
    );
  }

  Future<void> toggleDocument(String id) async {
    final index = _documents.indexWhere((d) => d.id == id);
    if (index == -1) return;
    _documents[index] = _documents[index].copyWith(
      isReady: !_documents[index].isReady,
    );
    notifyListeners();
    await _saveDocuments();
  }

  Future<void> addDocument(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _documents = [
      ..._documents,
      DocumentItem(id: _uuid.v4(), name: trimmed),
    ];
    notifyListeners();
    await _saveDocuments();
  }

  Future<void> deleteDocument(String id) async {
    _documents.removeWhere((d) => d.id == id);
    notifyListeners();
    await _saveDocuments();
  }

  Future<void> _saveDocuments() async {
    await _storage.writeString(
      _documentsKey,
      jsonEncode(_documents.map((d) => d.toJson()).toList()),
    );
  }
}

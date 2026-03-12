import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_browser/main.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_browser/models/webview_model.dart';
import 'package:flutter_browser/models/tab_group.dart';
import 'package:flutter_browser/webview_tab.dart';
import 'package:uuid/uuid.dart';
import 'package:collection/collection.dart';

import '../util.dart';

class WindowModel extends ChangeNotifier {
  String _id;
  String _name = '';
  DateTime _updatedTime;
  final DateTime _createdTime;
  final List<WebViewTab> _webViewTabs = [];
  final List<Map<String, dynamic>> _recentlyClosedTabs = [];
  final List<TabGroup> _tabGroups = [];
  int _currentTabIndex = -1;
  late WebViewModel _currentWebViewModel;
  bool _shouldSave = false;
  bool _showTabScroller = false;
  String _searchQuery = '';
  bool _isSearching = false;
  String _viewMode = 'grid'; // 'grid' or 'list'

  bool get showTabScroller => _showTabScroller;

  set showTabScroller(bool value) {
    if (value != _showTabScroller) {
      _showTabScroller = value;
      notifyListeners();
    }
  }

  String get searchQuery => _searchQuery;

  set searchQuery(String value) {
    if (value != _searchQuery) {
      _searchQuery = value;
      notifyListeners();
    }
  }

  bool get isSearching => _isSearching;

  set isSearching(bool value) {
    if (value != _isSearching) {
      _isSearching = value;
      if (!value) {
        _searchQuery = '';
      }
      notifyListeners();
    }
  }

  String get viewMode => _viewMode;

  set viewMode(String value) {
    if (value != _viewMode) {
      _viewMode = value;
      notifyListeners();
    }
  }

  List<WebViewTab> get filteredWebViewTabs {
    if (_searchQuery.isEmpty) {
      return _webViewTabs;
    }
    final query = _searchQuery.toLowerCase();
    return _webViewTabs.where((tab) {
      final title = tab.webViewModel.title?.toLowerCase() ?? '';
      final url = tab.webViewModel.url?.toString().toLowerCase() ?? '';
      return title.contains(query) || url.contains(query);
    }).toList();
  }

  bool get shouldSave => _shouldSave;

  set shouldSave(bool value) {
    _shouldSave = value;
    if (_shouldSave) {
      saveInfo();
    } else {
      removeInfo();
    }
    notifyListeners();
  }

  DateTime get createdTime => _createdTime;

  DateTime get updatedTime => _updatedTime;

  WindowModel(
      {String? id,
      String? name,
      bool? shouldSave,
      DateTime? updatedTime,
      DateTime? createdTime})
      : _id = id ?? 'window_${const Uuid().v4()}',
        _name = name ?? '',
        _shouldSave = Util.isMobile() ? true : (shouldSave ?? false),
        _createdTime = createdTime ?? DateTime.now(),
        _updatedTime = updatedTime ?? DateTime.now() {
    _currentWebViewModel = WebViewModel();
  }

  String get id => _id;

  UnmodifiableListView<WebViewTab> get webViewTabs =>
      UnmodifiableListView(_webViewTabs);

  UnmodifiableListView<Map<String, dynamic>> get recentlyClosedTabs =>
      UnmodifiableListView(_recentlyClosedTabs);

  UnmodifiableListView<TabGroup> get tabGroups =>
      UnmodifiableListView(_tabGroups);

  String get name => _name;

  set name(String value) {
    _name = value;

    notifyListeners();
  }

  void addTab(WebViewTab webViewTab) {
    _webViewTabs.add(webViewTab);
    _currentTabIndex = _webViewTabs.length - 1;
    webViewTab.webViewModel.tabIndex = _currentTabIndex;
    webViewTab.webViewModel.lastOpenedTime = DateTime.now();

    _currentWebViewModel.updateWithValue(webViewTab.webViewModel);

    notifyListeners();
  }

  void addTabs(List<WebViewTab> webViewTabs) {
    for (var webViewTab in webViewTabs) {
      _webViewTabs.add(webViewTab);
      webViewTab.webViewModel.tabIndex = _webViewTabs.length - 1;
    }
    _currentTabIndex = _webViewTabs.length - 1;
    if (_currentTabIndex >= 0) {
      webViewTabs.last.webViewModel.lastOpenedTime = DateTime.now();
      _currentWebViewModel.updateWithValue(webViewTabs.last.webViewModel);
    }

    notifyListeners();
  }

  void closeTab(int index) {
    final webViewTab = _webViewTabs[index];

    // Save to recently closed (max 10)
    _recentlyClosedTabs.insert(0, {
      'webViewModel': webViewTab.webViewModel.toMap(),
      'closedTime': DateTime.now().toIso8601String(),
    });
    if (_recentlyClosedTabs.length > 10) {
      _recentlyClosedTabs.removeLast();
    }

    _webViewTabs.removeAt(index);
    InAppWebViewController.disposeKeepAlive(webViewTab.webViewModel.keepAlive);

    if (Util.isMobile() || _currentTabIndex >= _webViewTabs.length) {
      _currentTabIndex = _webViewTabs.length - 1;
    }

    for (int i = index; i < _webViewTabs.length; i++) {
      _webViewTabs[i].webViewModel.tabIndex = i;
    }

    if (_currentTabIndex >= 0) {
      _currentWebViewModel
          .updateWithValue(_webViewTabs[_currentTabIndex].webViewModel);
    } else {
      _currentWebViewModel.updateWithValue(WebViewModel());
    }

    notifyListeners();
  }

  void showTab(int index) {
    if (_currentTabIndex != index) {
      _currentTabIndex = index;
      final webViewModel = _webViewTabs[_currentTabIndex].webViewModel;
      webViewModel.lastOpenedTime = DateTime.now();
      _currentWebViewModel.updateWithValue(webViewModel);

      notifyListeners();
    }
  }

  void restoreRecentlyClosedTab(int index) {
    if (index >= 0 && index < _recentlyClosedTabs.length) {
      final closedTab = _recentlyClosedTabs.removeAt(index);
      final webViewModel = WebViewModel.fromMap(closedTab['webViewModel']);
      if (webViewModel != null) {
        addTab(WebViewTab(
          key: GlobalKey(),
          webViewModel: webViewModel,
        ));
      }
    }
  }

  void closeAllTabs() {
    for (final webViewTab in _webViewTabs) {
      InAppWebViewController.disposeKeepAlive(
          webViewTab.webViewModel.keepAlive);
    }
    _webViewTabs.clear();
    _currentTabIndex = -1;
    _currentWebViewModel.updateWithValue(WebViewModel());

    notifyListeners();
  }

  void duplicateTab(int index) {
    if (index >= 0 && index < _webViewTabs.length) {
      final originalTab = _webViewTabs[index];
      final newWebViewModel = WebViewModel(
        url: originalTab.webViewModel.url,
        isDesktopMode: originalTab.webViewModel.isDesktopMode,
        isIncognitoMode: originalTab.webViewModel.isIncognitoMode,
      );
      addTab(WebViewTab(
        key: GlobalKey(),
        webViewModel: newWebViewModel,
      ));
    }
  }

  void closeOtherTabs(int index) {
    if (index >= 0 && index < _webViewTabs.length) {
      final keepTab = _webViewTabs[index];
      for (int i = _webViewTabs.length - 1; i >= 0; i--) {
        if (i != index) {
          InAppWebViewController.disposeKeepAlive(_webViewTabs[i].webViewModel.keepAlive);
        }
      }
      _webViewTabs.clear();
      _webViewTabs.add(keepTab);
      _currentTabIndex = 0;
      keepTab.webViewModel.tabIndex = 0;
      _currentWebViewModel.updateWithValue(keepTab.webViewModel);
      notifyListeners();
    }
  }

  void closeTabsToRight(int index) {
    if (index >= 0 && index < _webViewTabs.length - 1) {
      for (int i = _webViewTabs.length - 1; i > index; i--) {
        InAppWebViewController.disposeKeepAlive(_webViewTabs[i].webViewModel.keepAlive);
        _webViewTabs.removeAt(i);
      }
      if (_currentTabIndex > index) {
        _currentTabIndex = index;
        _currentWebViewModel.updateWithValue(_webViewTabs[_currentTabIndex].webViewModel);
      }
      notifyListeners();
    }
  }

  TabGroup createGroup(String name, Color color, List<int> tabIndices) {
    final group = TabGroup(
      id: 'group_${const Uuid().v4()}',
      name: name,
      color: color,
    );
    _tabGroups.add(group);
    for (var index in tabIndices) {
      if (index >= 0 && index < _webViewTabs.length) {
        _webViewTabs[index].webViewModel.groupId = group.id;
      }
    }
    notifyListeners();
    return group;
  }

  void deleteGroup(String groupId) {
    _tabGroups.removeWhere((g) => g.id == groupId);
    for (var tab in _webViewTabs) {
      if (tab.webViewModel.groupId == groupId) {
        tab.webViewModel.groupId = null;
      }
    }
    notifyListeners();
  }

  void renameGroup(String groupId, String newName) {
    final group = _tabGroups.firstWhereOrNull((g) => g.id == groupId);
    if (group != null) {
      group.name = newName;
      notifyListeners();
    }
  }

  void toggleGroupCollapse(String groupId) {
    final group = _tabGroups.firstWhereOrNull((g) => g.id == groupId);
    if (group != null) {
      group.isCollapsed = !group.isCollapsed;
      notifyListeners();
    }
  }

  void moveTabToGroup(int tabIndex, String? groupId) {
    if (tabIndex >= 0 && tabIndex < _webViewTabs.length) {
      _webViewTabs[tabIndex].webViewModel.groupId = groupId;
      notifyListeners();
    }
  }

  void reorderTab(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _webViewTabs.length ||
        newIndex < 0 || newIndex >= _webViewTabs.length) {
      return;
    }

    final tab = _webViewTabs.removeAt(oldIndex);
    _webViewTabs.insert(newIndex, tab);

    for (int i = 0; i < _webViewTabs.length; i++) {
      _webViewTabs[i].webViewModel.tabIndex = i;
    }

    if (_currentTabIndex == oldIndex) {
      _currentTabIndex = newIndex;
    } else if (oldIndex < _currentTabIndex && newIndex >= _currentTabIndex) {
      _currentTabIndex--;
    } else if (oldIndex > _currentTabIndex && newIndex <= _currentTabIndex) {
      _currentTabIndex++;
    }

    notifyListeners();
  }

  int getCurrentTabIndex() {
    return _currentTabIndex;
  }

  WebViewTab? getCurrentTab() {
    return _currentTabIndex >= 0 ? _webViewTabs[_currentTabIndex] : null;
  }

  void notifyWebViewTabUpdated() {
    notifyListeners();
  }

  void setCurrentWebViewModel(WebViewModel webViewModel) {
    _currentWebViewModel = webViewModel;
  }

  DateTime _lastTrySave = DateTime.now();
  Timer? _timerSave;

  Future<void> saveInfo() async {
    _timerSave?.cancel();

    if (!_shouldSave) {
      return;
    }

    if (DateTime.now().difference(_lastTrySave) >=
        const Duration(milliseconds: 400)) {
      _lastTrySave = DateTime.now();
      await flushInfo();
    } else {
      _lastTrySave = DateTime.now();
      _timerSave = Timer(const Duration(milliseconds: 500), () {
        saveInfo();
      });
    }
  }

  Future<void> removeInfo() async {
    final count = await db?.rawDelete('DELETE FROM windows WHERE id = ?', [id]);
    if ((count == null || count == 0) && kDebugMode) {
      print("Cannot delete window $id");
    }
  }

  Future<void> flushInfo() async {
    if (!_shouldSave) {
      return;
    }
    _updatedTime = DateTime.now();
    final window =
        await db?.rawQuery('SELECT * FROM windows WHERE id = ?', [id]);
    int? count;
    if (window == null || window.isEmpty) {
      count = await db?.rawInsert('INSERT INTO windows(id, json) VALUES(?, ?)',
          [id, json.encode(toJson())]);
    } else {
      count = await db?.rawUpdate('UPDATE windows SET json = ? WHERE id = ?',
          [json.encode(toJson()), id]);
    }
    if ((count == null || count == 0) && kDebugMode) {
      print("Cannot insert/update window $id");
    }
  }

  Future<void> restoreInfo() async {
    try {
      List<Map<String, Object?>>? windows;

      if (Util.isDesktop()) {
        if (windowModelId != null) {
          windows = await db
              ?.rawQuery('SELECT * FROM windows WHERE id = ?', [windowModelId]);
        } else {
          return;
        }
      } else {
        windows = await db?.rawQuery('SELECT * FROM windows');
      }

      if (windows == null || windows.isEmpty) {
        return;
      }

      final w = windows[0];
      _id = w['id'] as String;

      final source = w['json'] as String;
      final browserData = json.decode(source);

      _shouldSave = browserData["shouldSave"] ?? false;

      closeAllTabs();

      List<Map<String, dynamic>> webViewTabList =
          browserData["webViewTabs"]?.cast<Map<String, dynamic>>() ?? [];
      List<WebViewTab> webViewTabs = webViewTabList
          .map((e) => WebViewTab(
                key: GlobalKey(),
                webViewModel: WebViewModel.fromMap(e)!,
              ))
          .toList();
      webViewTabs.sort((a, b) =>
          a.webViewModel.tabIndex!.compareTo(b.webViewModel.tabIndex!));

      List<Map<String, dynamic>> tabGroupList =
          browserData["tabGroups"]?.cast<Map<String, dynamic>>() ?? [];
      _tabGroups.clear();
      _tabGroups.addAll(tabGroupList.map((e) => TabGroup.fromMap(e)!));

      addTabs(webViewTabs);

      int currentTabIndex = browserData["currentTabIndex"] ?? _currentTabIndex;
      currentTabIndex = min(currentTabIndex, _webViewTabs.length - 1);

      if (currentTabIndex >= 0) {
        showTab(currentTabIndex);
      }

      await flushInfo();
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      return;
    }
  }

  static WindowModel fromMap(Map<String, dynamic> map) {
    final window = WindowModel(
        id: map["id"],
        name: map["name"],
        shouldSave: map["shouldSave"],
        updatedTime: map["updatedTime"] != null
            ? DateTime.tryParse(map["updatedTime"])
            : null,
        createdTime: map["createdTime"] != null
            ? DateTime.tryParse(map["createdTime"])
            : null);
    List<Map<String, dynamic>> webViewTabList =
        map["webViewTabs"]?.cast<Map<String, dynamic>>() ?? [];
    List<WebViewTab> webViewTabs = webViewTabList
        .map((e) => WebViewTab(
              key: GlobalKey(),
              webViewModel: WebViewModel.fromMap(e)!,
            ))
        .toList();
    webViewTabs.sort(
        (a, b) => a.webViewModel.tabIndex!.compareTo(b.webViewModel.tabIndex!));
    window.addTabs(webViewTabs);
    return window;
  }

  Map<String, dynamic> toMap() {
    return {
      "id": _id,
      "name": _name,
      "webViewTabs": _webViewTabs.map((e) => e.webViewModel.toMap()).toList(),
      "tabGroups": _tabGroups.map((e) => e.toMap()).toList(),
      "currentTabIndex": _currentTabIndex,
      "currentWebViewModel": _currentWebViewModel.toMap(),
      "shouldSave": _shouldSave,
      "updatedTime": _updatedTime.toIso8601String(),
      "createdTime": _createdTime.toIso8601String()
    };
  }

  Map<String, dynamic> toJson() {
    return toMap();
  }

  @override
  String toString() {
    return toMap().toString();
  }
}

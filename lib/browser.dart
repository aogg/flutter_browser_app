import 'dart:async';
import 'dart:typed_data';

// import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_browser/custom_image.dart';
import 'package:flutter_browser/tab_viewer.dart';
import 'package:flutter_browser/app_bar/browser_app_bar.dart';
import 'package:flutter_browser/models/webview_model.dart';
import 'package:flutter_browser/util.dart';
import 'package:flutter_browser/webview_tab.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';

import 'app_bar/tab_viewer_app_bar.dart';
import 'empty_tab.dart';
import 'models/browser_model.dart';
import 'models/window_model.dart';

class Browser extends StatefulWidget {
  const Browser({super.key});

  @override
  State<Browser> createState() => _BrowserState();
}

class _BrowserState extends State<Browser> with SingleTickerProviderStateMixin {
  static const platform =
      MethodChannel('com.pichillilorenzo.flutter_browser.intent_data');

  var _isRestored = false;

  @override
  void initState() {
    super.initState();
    getIntentData();
  }

  getIntentData() async {
    if (Util.isAndroid()) {
      String? url = await platform.invokeMethod("getIntentData");
      if (url != null) {
        if (mounted) {
          final windowModel = Provider.of<WindowModel>(context, listen: false);
          windowModel.addTab(WebViewTab(
            key: GlobalKey(),
            webViewModel: WebViewModel(url: WebUri(url)),
          ));
        }
      }
    }
  }

  restore() async {
    final browserModel = Provider.of<BrowserModel>(context, listen: false);
    final windowModel = Provider.of<WindowModel>(context, listen: false);
    browserModel.restore();
    windowModel.restoreInfo();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isRestored) {
      _isRestored = true;
      restore();
    }
    precacheImage(const AssetImage("assets/icon/icon.png"), context);
  }

  @override
  Widget build(BuildContext context) {
    return _buildBrowser();
  }

  Widget _buildBrowser() {
    final currentWebViewModel = Provider.of<WebViewModel>(context, listen: true);
    final browserModel = Provider.of<BrowserModel>(context, listen: true);
    final windowModel = Provider.of<WindowModel>(context, listen: true);

    browserModel.addListener(() {
      browserModel.save();
    });
    windowModel.addListener(() {
      windowModel.saveInfo();
    });
    currentWebViewModel.addListener(() {
      windowModel.saveInfo();
    });

    var canShowTabScroller =
        browserModel.showTabScroller && windowModel.webViewTabs.isNotEmpty;

    return IndexedStack(
      index: canShowTabScroller ? 1 : 0,
      children: [
        _buildWebViewTabs(),
        canShowTabScroller ? _buildWebViewTabsViewer() : Container()
      ],
    );
  }

  Widget _buildWebViewTabs() {
    return WillPopScope(
        onWillPop: () async {
          final windowModel = Provider.of<WindowModel>(context, listen: false);
          final webViewModel = windowModel.getCurrentTab()?.webViewModel;
          final webViewController = webViewModel?.webViewController;

          if (webViewController != null) {
            if (await webViewController.canGoBack()) {
              webViewController.goBack();
              return false;
            }
          }

          if (webViewModel != null && webViewModel.tabIndex != null) {
            setState(() {
              windowModel.closeTab(webViewModel.tabIndex!);
            });
            if (mounted) {
              FocusScope.of(context).unfocus();
            }
            return false;
          }

          return windowModel.webViewTabs.isEmpty;
        },
        child: Listener(
          onPointerUp: (_) {
            if (Util.isIOS() || Util.isAndroid()) {
              FocusScopeNode currentFocus = FocusScope.of(context);
              if (!currentFocus.hasPrimaryFocus &&
                  currentFocus.focusedChild != null) {
                currentFocus.focusedChild!.unfocus();
              }
            }
          },
          child: Scaffold(
              appBar: BrowserAppBar(), body: _buildWebViewTabsContent()),
        ));
  }

  Widget _buildWebViewTabsContent() {
    final windowModel = Provider.of<WindowModel>(context, listen: true);

    if (windowModel.webViewTabs.isEmpty) {
      return const EmptyTab();
    }

    for (final webViewTab in windowModel.webViewTabs) {
      var isCurrentTab =
          webViewTab.webViewModel.tabIndex == windowModel.getCurrentTabIndex();

      if (isCurrentTab) {
        Future.delayed(const Duration(milliseconds: 100), () {
          webViewTabStateKey.currentState?.onShowTab();
        });
      } else {
        webViewTabStateKey.currentState?.onHideTab();
      }
    }

    var stackChildren = <Widget>[
      windowModel.getCurrentTab() ?? Container(),
      _createProgressIndicator()
    ];

    return Column(
      children: [
        Expanded(
            child: Stack(
          children: stackChildren,
        ))
      ],
    );
  }

  Widget _createProgressIndicator() {
    return Selector<WebViewModel, double>(
        selector: (context, webViewModel) => webViewModel.progress,
        builder: (context, progress, child) {
          if (progress >= 1.0) {
            return Container();
          }
          return PreferredSize(
              preferredSize: const Size(double.infinity, 4.0),
              child: SizedBox(
                  height: 4.0,
                  child: LinearProgressIndicator(
                    value: progress,
                  )));
        });
  }

  List<WebViewTab> _buildSortedTabList(WindowModel windowModel) {
    final tabs = windowModel.filteredWebViewTabs.toList();
    tabs.sort((a, b) {
      if (a.webViewModel.isPinned && !b.webViewModel.isPinned) return -1;
      if (!a.webViewModel.isPinned && b.webViewModel.isPinned) return 1;
      if (a.webViewModel.groupId != null && b.webViewModel.groupId == null) return 1;
      if (a.webViewModel.groupId == null && b.webViewModel.groupId != null) return -1;
      return 0;
    });
    return tabs;
  }

  Widget _buildListView() {
    final browserModel = Provider.of<BrowserModel>(context, listen: true);
    final windowModel = Provider.of<WindowModel>(context, listen: true);
    final tabs = windowModel.filteredWebViewTabs;

    return WillPopScope(
        onWillPop: () async {
          browserModel.showTabScroller = false;
          return false;
        },
        child: Scaffold(
            appBar: const TabViewerAppBar(),
            body: ListView.builder(
              itemCount: tabs.length,
              itemBuilder: (context, index) {
                final webViewTab = tabs[index];
                var url = webViewTab.webViewModel.url;
                var faviconUrl = webViewTab.webViewModel.favicon != null
                    ? webViewTab.webViewModel.favicon!.url
                    : (url != null && ["http", "https"].contains(url.scheme)
                        ? Uri.parse("${url.origin}/favicon.ico")
                        : null);
                var isCurrentTab = windowModel.getCurrentTabIndex() == webViewTab.webViewModel.tabIndex;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: GestureDetector(
                    onTap: () {
                      browserModel.showTabScroller = false;
                      if (webViewTab.webViewModel.tabIndex != null) {
                        windowModel.showTab(webViewTab.webViewModel.tabIndex!);
                      }
                    },
                    onLongPress: () {
                      _showTabOptionsMenu(context, webViewTab, windowModel);
                    },
                    child: Material(
                      color: isCurrentTab
                          ? Colors.blue
                          : (webViewTab.webViewModel.isIncognitoMode
                              ? Colors.black
                              : Colors.white),
                      child: ListTile(
                        leading: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (webViewTab.webViewModel.isPinned)
                              const Icon(Icons.push_pin, size: 16),
                            CustomImage(url: faviconUrl, maxWidth: 30.0, height: 30.0)
                          ],
                        ),
                        title: Row(
                          children: [
                            if (webViewTab.webViewModel.isMuted)
                              const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: Icon(Icons.volume_off, size: 16),
                              )
                            else if (webViewTab.webViewModel.isPlayingAudio)
                              const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: Icon(Icons.volume_up, size: 16),
                              ),
                            Expanded(
                              child: Text(
                                webViewTab.webViewModel.title ??
                                    webViewTab.webViewModel.url?.toString() ??
                                    "",
                                maxLines: 1,
                                style: TextStyle(
                                  color: webViewTab.webViewModel.isIncognitoMode || isCurrentTab
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(webViewTab.webViewModel.url?.toString() ?? "",
                            style: TextStyle(
                              color: webViewTab.webViewModel.isIncognitoMode || isCurrentTab
                                  ? Colors.white60
                                  : Colors.black54,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          icon: Icon(
                            Icons.close,
                            size: 20.0,
                            color: webViewTab.webViewModel.isIncognitoMode || isCurrentTab
                                ? Colors.white60
                                : Colors.black54,
                          ),
                          onPressed: () {
                            setState(() {
                              if (webViewTab.webViewModel.tabIndex != null) {
                                windowModel.closeTab(webViewTab.webViewModel.tabIndex!);
                                if (windowModel.webViewTabs.isEmpty) {
                                  browserModel.showTabScroller = false;
                                }
                              }
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            )));
  }

  Widget _buildGroupHeader(String groupId, WindowModel windowModel) {
    final group = windowModel.tabGroups.firstWhere((g) => g.id == groupId);
    return DragTarget<int>(
      onAccept: (tabIndex) {
        windowModel.moveTabToGroup(tabIndex, groupId);
      },
      builder: (context, candidateData, rejectedData) {
        return Material(
          color: candidateData.isNotEmpty
              ? group.color.withOpacity(0.5)
              : group.color.withOpacity(0.2),
          child: ListTile(
            leading: Icon(group.isCollapsed ? Icons.arrow_right : Icons.arrow_drop_down),
            title: Text(group.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () => _showGroupOptionsMenu(context, group, windowModel),
            ),
            onTap: () {
              setState(() {
                windowModel.toggleGroupCollapse(groupId);
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildWebViewTabsViewer() {
    final browserModel = Provider.of<BrowserModel>(context, listen: true);
    final windowModel = Provider.of<WindowModel>(context, listen: true);

    if (windowModel.viewMode == 'list') {
      return _buildListView();
    }

    if (windowModel.tabGroups.isEmpty || windowModel.isSearching) {
      return _buildWebViewTabsViewerOriginal();
    }

    return WillPopScope(
        onWillPop: () async {
          browserModel.showTabScroller = false;
          return false;
        },
        child: Scaffold(
            appBar: const TabViewerAppBar(),
            body: ListView(
              children: _buildGroupedTabList(windowModel, browserModel),
            )));
  }

  List<Widget> _buildGroupedTabList(WindowModel windowModel, BrowserModel browserModel) {
    final widgets = <Widget>[];
    final ungroupedTabs = <WebViewTab>[];
    final tabs = windowModel.filteredWebViewTabs;

    if (windowModel.isSearching && tabs.isNotEmpty) {
      widgets.add(Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text('搜索结果 (${tabs.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
      ));
    }

    for (var tab in tabs) {
      if (tab.webViewModel.groupId == null) {
        ungroupedTabs.add(tab);
      }
    }

    for (var tab in ungroupedTabs) {
      widgets.add(_buildTabCard(tab, windowModel, browserModel));
    }

    if (!windowModel.isSearching) {
      for (var group in windowModel.tabGroups) {
        widgets.add(_buildGroupHeader(group.id, windowModel));

        if (!group.isCollapsed) {
          final groupTabs = tabs
              .where((tab) => tab.webViewModel.groupId == group.id)
              .toList();

          for (var tab in groupTabs) {
            widgets.add(_buildTabCard(tab, windowModel, browserModel));
          }
        }
      }
    } else {
      for (var group in windowModel.tabGroups) {
        final groupTabs = tabs
            .where((tab) => tab.webViewModel.groupId == group.id)
            .toList();

        for (var tab in groupTabs) {
          widgets.add(_buildTabCard(tab, windowModel, browserModel));
        }
      }
    }

    return widgets;
  }

  Widget _buildTabCard(WebViewTab webViewTab, WindowModel windowModel, BrowserModel browserModel) {
    var screenshotData = webViewTab.webViewModel.screenshot;
    var url = webViewTab.webViewModel.url;
    var faviconUrl = webViewTab.webViewModel.favicon != null
        ? webViewTab.webViewModel.favicon!.url
        : (url != null && ["http", "https"].contains(url.scheme)
            ? Uri.parse("${url.origin}/favicon.ico")
            : null);

    var isCurrentTab = windowModel.getCurrentTabIndex() == webViewTab.webViewModel.tabIndex;
    final tabIndex = webViewTab.webViewModel.tabIndex!;

    return LongPressDraggable<int>(
      data: tabIndex,
      feedback: Material(
        elevation: 8,
        child: Opacity(
          opacity: 0.7,
          child: SizedBox(
            width: MediaQuery.of(context).size.width - 16,
            child: _buildTabCardContent(webViewTab, windowModel, browserModel, isCurrentTab, url, faviconUrl, screenshotData),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Container(height: 80),
        ),
      ),
      child: DragTarget<int>(
        onAccept: (draggedIndex) {
          windowModel.reorderTab(draggedIndex, tabIndex);
        },
        builder: (context, candidateData, rejectedData) {
          return Container(
            decoration: candidateData.isNotEmpty
                ? BoxDecoration(
                    border: Border.all(color: Colors.blue, width: 2),
                    borderRadius: BorderRadius.circular(4),
                  )
                : null,
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: _buildTabCardContent(webViewTab, windowModel, browserModel, isCurrentTab, url, faviconUrl, screenshotData),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabCardContent(WebViewTab webViewTab, WindowModel windowModel, BrowserModel browserModel, bool isCurrentTab, WebUri? url, Uri? faviconUrl, Uint8List? screenshotData) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            browserModel.showTabScroller = false;
            if (webViewTab.webViewModel.tabIndex != null) {
              windowModel.showTab(webViewTab.webViewModel.tabIndex!);
            }
          },
          onLongPress: () {
            _showTabOptionsMenu(context, webViewTab, windowModel);
          },
          child: Material(
            color: isCurrentTab
                ? Colors.blue
                : (webViewTab.webViewModel.isIncognitoMode
                    ? Colors.black
                    : Colors.white),
            child: ListTile(
              leading: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (webViewTab.webViewModel.isPinned)
                    const Icon(Icons.push_pin, size: 16),
                  CustomImage(url: faviconUrl, maxWidth: 30.0, height: 30.0)
                ],
              ),
              title: Row(
                children: [
                  if (webViewTab.webViewModel.isMuted)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(Icons.volume_off, size: 16),
                    )
                  else if (webViewTab.webViewModel.isPlayingAudio)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(Icons.volume_up, size: 16),
                    ),
                  Expanded(
                    child: Text(
                      webViewTab.webViewModel.title ??
                          webViewTab.webViewModel.url?.toString() ??
                          "",
                      maxLines: 2,
                      style: TextStyle(
                        color: webViewTab.webViewModel.isIncognitoMode || isCurrentTab
                            ? Colors.white
                            : Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              subtitle: Text(webViewTab.webViewModel.url?.toString() ?? "",
                  style: TextStyle(
                    color: webViewTab.webViewModel.isIncognitoMode || isCurrentTab
                        ? Colors.white60
                        : Colors.black54,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                icon: Icon(
                  Icons.close,
                  size: 20.0,
                  color: webViewTab.webViewModel.isIncognitoMode || isCurrentTab
                      ? Colors.white60
                      : Colors.black54,
                ),
                onPressed: () {
                  setState(() {
                    if (webViewTab.webViewModel.tabIndex != null) {
                      windowModel.closeTab(webViewTab.webViewModel.tabIndex!);
                      if (windowModel.webViewTabs.isEmpty) {
                        browserModel.showTabScroller = false;
                      }
                    }
                  });
                },
              ),
            ),
          ),
        ),
        if (screenshotData != null)
          Container(
            height: 150,
            decoration: const BoxDecoration(color: Colors.white),
            width: double.infinity,
            child: Image.memory(screenshotData, fit: BoxFit.cover),
          ),
      ],
    );
  }

  Widget _buildWebViewTabsViewerOriginal() {
    final browserModel = Provider.of<BrowserModel>(context, listen: true);
    final windowModel = Provider.of<WindowModel>(context, listen: true);
    final tabs = windowModel.filteredWebViewTabs;

    return WillPopScope(
        onWillPop: () async {
          browserModel.showTabScroller = false;
          return false;
        },
        child: Scaffold(
            appBar: const TabViewerAppBar(),
            body: Column(
              children: [
                if (windowModel.isSearching && tabs.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text('搜索结果 (${tabs.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                Expanded(
                  child: TabViewer(
                    currentIndex: windowModel.getCurrentTabIndex(),
                    children: _buildSortedTabList(windowModel).map((webViewTab) {
                webViewTabStateKey.currentState?.pause();
                var screenshotData = webViewTab.webViewModel.screenshot;
                Widget screenshotImage = Container(
                  decoration: const BoxDecoration(color: Colors.white),
                  width: double.infinity,
                  child: screenshotData != null
                      ? Image.memory(screenshotData)
                      : null,
                );

                var url = webViewTab.webViewModel.url;
                var faviconUrl = webViewTab.webViewModel.favicon != null
                    ? webViewTab.webViewModel.favicon!.url
                    : (url != null && ["http", "https"].contains(url.scheme)
                        ? Uri.parse("${url.origin}/favicon.ico")
                        : null);

                var isCurrentTab = windowModel.getCurrentTabIndex() ==
                    webViewTab.webViewModel.tabIndex;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    GestureDetector(
                      onTap: () {
                        browserModel.showTabScroller = false;
                        if (webViewTab.webViewModel.tabIndex != null) {
                          windowModel.showTab(webViewTab.webViewModel.tabIndex!);
                        }
                      },
                      onLongPress: () {
                        _showTabOptionsMenu(context, webViewTab, windowModel);
                      },
                      child: Material(
                        color: isCurrentTab
                            ? Colors.blue
                            : (webViewTab.webViewModel.isIncognitoMode
                                ? Colors.black
                                : Colors.white),
                        child: ListTile(
                          leading: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              if (webViewTab.webViewModel.isPinned)
                                const Icon(Icons.push_pin, size: 16),
                              CustomImage(
                                  url: faviconUrl, maxWidth: 30.0, height: 30.0)
                            ],
                          ),
                          title: Row(
                            children: [
                            if (webViewTab.webViewModel.isMuted)
                              const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: Icon(Icons.volume_off, size: 16),
                              )
                            else if (webViewTab.webViewModel.isPlayingAudio)
                              const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: Icon(Icons.volume_up, size: 16),
                              ),
                            Expanded(
                              child: Text(
                                webViewTab.webViewModel.title ??
                                    webViewTab.webViewModel.url?.toString() ??
                                    "",
                                maxLines: 2,
                                style: TextStyle(
                                  color: webViewTab.webViewModel.isIncognitoMode ||
                                          isCurrentTab
                                      ? Colors.white
                                      : Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        subtitle:
                            Text(webViewTab.webViewModel.url?.toString() ?? "",
                                style: TextStyle(
                                  color:
                                      webViewTab.webViewModel.isIncognitoMode ||
                                              isCurrentTab
                                          ? Colors.white60
                                          : Colors.black54,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            IconButton(
                              icon: Icon(
                                Icons.close,
                                size: 20.0,
                                color:
                                    webViewTab.webViewModel.isIncognitoMode ||
                                            isCurrentTab
                                        ? Colors.white60
                                        : Colors.black54,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (webViewTab.webViewModel.tabIndex !=
                                      null) {
                                    windowModel.closeTab(
                                        webViewTab.webViewModel.tabIndex!);
                                    if (windowModel.webViewTabs.isEmpty) {
                                      browserModel.showTabScroller = false;
                                    }
                                  }
                                });
                              },
                            )
                          ],
                        ),
                      ),
                    ),
                    ),
                    Expanded(
                      child: screenshotImage,
                    )
                  ],
                );
              }).toList(),
              onTap: (index) async {
                browserModel.showTabScroller = false;
                windowModel.showTab(index);
              },
            ),
                ),
              ],
            )));
  }

  void _showTabOptionsMenu(BuildContext context, WebViewTab webViewTab, WindowModel windowModel) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(webViewTab.webViewModel.isPinned ? Icons.push_pin_outlined : Icons.push_pin),
                title: Text(webViewTab.webViewModel.isPinned ? '取消固定标签' : '固定标签'),
                onTap: () {
                  setState(() {
                    webViewTab.webViewModel.isPinned = !webViewTab.webViewModel.isPinned;
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(webViewTab.webViewModel.isMuted ? Icons.volume_up : Icons.volume_off),
                title: Text(webViewTab.webViewModel.isMuted ? '取消静音' : '静音标签'),
                onTap: () {
                  setState(() {
                    webViewTab.webViewModel.toggleMute();
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.content_copy),
                title: const Text('复制标签'),
                onTap: () {
                  Navigator.pop(context);
                  if (webViewTab.webViewModel.tabIndex != null) {
                    windowModel.duplicateTab(webViewTab.webViewModel.tabIndex!);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('关闭标签'),
                onTap: () {
                  Navigator.pop(context);
                  if (webViewTab.webViewModel.tabIndex != null) {
                    windowModel.closeTab(webViewTab.webViewModel.tabIndex!);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.close_fullscreen),
                title: const Text('关闭其他标签'),
                onTap: () {
                  Navigator.pop(context);
                  if (webViewTab.webViewModel.tabIndex != null) {
                    windowModel.closeOtherTabs(webViewTab.webViewModel.tabIndex!);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.arrow_forward),
                title: const Text('关闭右侧标签'),
                onTap: () {
                  Navigator.pop(context);
                  if (webViewTab.webViewModel.tabIndex != null) {
                    windowModel.closeTabsToRight(webViewTab.webViewModel.tabIndex!);
                  }
                },
              ),
              if (windowModel.tabGroups.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.folder),
                  title: const Text('添加到分组'),
                  onTap: () {
                    Navigator.pop(context);
                    _showMoveToGroupDialog(context, webViewTab, windowModel);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showGroupOptionsMenu(BuildContext context, group, WindowModel windowModel) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('删除分组'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    windowModel.deleteGroup(group.id);
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showMoveToGroupDialog(BuildContext context, WebViewTab webViewTab, WindowModel windowModel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('选择分组'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('无分组'),
                onTap: () {
                  Navigator.pop(context);
                  if (webViewTab.webViewModel.tabIndex != null) {
                    setState(() {
                      windowModel.moveTabToGroup(webViewTab.webViewModel.tabIndex!, null);
                    });
                  }
                },
              ),
              ...windowModel.tabGroups.map((group) {
                return ListTile(
                  leading: Icon(Icons.circle, color: group.color, size: 16),
                  title: Text(group.name),
                  onTap: () {
                    Navigator.pop(context);
                    if (webViewTab.webViewModel.tabIndex != null) {
                      setState(() {
                        windowModel.moveTabToGroup(webViewTab.webViewModel.tabIndex!, group.id);
                      });
                    }
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}

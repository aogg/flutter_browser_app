import 'package:flutter/material.dart';
import 'package:flutter_browser/models/window_model.dart';
import 'package:provider/provider.dart';

class CreateGroupDialog extends StatefulWidget {
  const CreateGroupDialog({super.key});

  @override
  State<CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<CreateGroupDialog> {
  final _nameController = TextEditingController(text: '新分组');
  Color _selectedColor = Colors.blue;
  final List<int> _selectedTabIndices = [];

  final List<Color> _colors = [
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.orange,
    Colors.red,
    Colors.purple,
    Colors.brown,
    Colors.grey,
  ];

  @override
  Widget build(BuildContext context) {
    final windowModel = Provider.of<WindowModel>(context, listen: false);

    return AlertDialog(
      title: const Text('创建标签分组'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: '分组名称'),
            ),
            const SizedBox(height: 16),
            const Text('选择颜色'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _colors.map((color) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: _selectedColor == color
                          ? Border.all(color: Colors.black, width: 2)
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            const Text('添加标签'),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: windowModel.webViewTabs.length,
                itemBuilder: (context, index) {
                  final tab = windowModel.webViewTabs[index];
                  final title = tab.webViewModel.title ??
                               tab.webViewModel.url?.toString() ??
                               '未命名';
                  return CheckboxListTile(
                    dense: true,
                    title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    value: _selectedTabIndices.contains(index),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedTabIndices.add(index);
                        } else {
                          _selectedTabIndices.remove(index);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () {
            if (_nameController.text.isNotEmpty) {
              windowModel.createGroup(
                _nameController.text,
                _selectedColor,
                _selectedTabIndices,
              );
              Navigator.pop(context);
            }
          },
          child: const Text('完成'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}

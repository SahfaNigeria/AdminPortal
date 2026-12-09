import 'package:flutter_test/flutter_test.dart';
import 'package:jambomama_nigeria_admin_portal/modules/contents/content_controller.dart';
import 'package:jambomama_nigeria_admin_portal/shared/model/content_model.dart';

void main() {
  test('content stats and filter metadata stay in sync', () {
    final controller = ContentController()
      ..contentsList.addAll([
        _content('one', 'mothers', 'educative', true),
        _content('two', 'mothers', 'warning', false),
        _content('three', 'babies', 'educative', true),
      ]);

    expect(controller.totalCount, 3);
    expect(controller.activeCount, 2);
    expect(controller.inactiveCount, 1);
    expect(controller.availableModules.toSet(), {'All', 'mothers', 'babies'});
    expect(controller.availableTypes.toSet(), {'All', 'educative', 'warning'});

    controller.contentsList[1] = _content('two', 'babies', 'warning', true);
    expect(controller.activeCount, 3);
    expect(controller.availableModules.toSet(), {'All', 'mothers', 'babies'});
  });

  test('content model normalizes malformed scalar fields', () {
    final content = ContentModel.fromJson({
      'displayOrder': '5',
      'imageUrl': 123,
      'isActive': 'inactive',
      'module': 456,
      'title': {'en': 789},
    }, 'content-one');

    expect(content.displayOrder, 5);
    expect(content.imageUrl, '123');
    expect(content.isActive, isFalse);
    expect(content.module, '456');
    expect(content.title['en'], '789');
  });
}

ContentModel _content(
  String id,
  String module,
  String type,
  bool isActive,
) {
  return ContentModel(
    id: id,
    displayOrder: 0,
    imageUrl: '',
    isActive: isActive,
    module: module,
    subType: '',
    type: type,
    title: const {},
    firstParagraph: const {},
    secParagraph: const {},
    thirdParagraph: const {},
    timeText: const {},
  );
}

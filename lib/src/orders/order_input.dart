import 'package:image_picker/image_picker.dart';

class ClothingItemInput {
  ClothingItemInput(this.id);

  final int id;
  String name = '';
  String details = '';
  XFile? photo;

  void changeName(String value) => name = value.trim();
  void changeDetails(String value) => details = value.trim();
  void selectPhoto(XFile selected) => photo = selected;
  void removePhoto() => photo = null;
}

class OrderInput {
  final List<ClothingItemInput> items = [ClothingItemInput(0)];
  int _nextId = 1;

  void addItem() {
    if (items.length < 30) items.add(ClothingItemInput(_nextId++));
  }

  void removeItem(ClothingItemInput item) {
    if (items.length > 1) items.remove(item);
  }
}

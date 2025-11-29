part of 'item_bloc.dart';

abstract class ItemEvent extends Equatable {
  const ItemEvent();

  @override
  List<Object> get props => [];
}

class LoadItems extends ItemEvent {}

class AddItem extends ItemEvent {
  final String title;
  final String description;
  final DateTime? dueDate;
  const AddItem({required this.title, required this.description, this.dueDate});

  @override
  List<Object> get props => [title, description, dueDate ?? ''];
}

class UpdateItem extends ItemEvent {
  final String id;
  const UpdateItem(this.id);
}

class DeleteItem extends ItemEvent {
  final String id;
  const DeleteItem(this.id);
}

class EditItem extends ItemEvent {
  final String id;
  final String newTitle;
  final String newDescription;
  final DateTime? newDueDate;

  const EditItem(
      {required this.id, required this.newTitle, required this.newDescription, this.newDueDate});

  @override
  List<Object> get props => [id, newTitle, newDescription, newDueDate ?? ''];
}

class ClearCompleted extends ItemEvent {}

class ReorderItem extends ItemEvent {
  final int oldIndex;
  final int newIndex;

  const ReorderItem({required this.oldIndex, required this.newIndex});

  @override
  List<Object> get props => [oldIndex, newIndex];
}
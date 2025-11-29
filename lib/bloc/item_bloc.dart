import 'dart:convert';
// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/item_model.dart';

part 'item_event.dart';
part 'item_state.dart';

class ItemBloc extends Bloc<ItemEvent, ItemState> {
  final Uuid _uuid;

  ItemBloc()
      : _uuid = const Uuid(),
        super(const ItemState()) {
    on<LoadItems>(_onLoadItems);
    on<AddItem>(_onAddItem);
    on<UpdateItem>(_onUpdateItem);
    on<DeleteItem>(_onDeleteItem);
    on<EditItem>(_onEditItem);
    on<ClearCompleted>(_onClearCompleted);
    on<ReorderItem>(_onReorderItem);
  }

  Future<void> _onLoadItems(LoadItems event, Emitter<ItemState> emit) async {
    emit(state.copyWith(status: ItemStatus.loading));
    try {
      final prefs = await SharedPreferences.getInstance();
      final itemsString = prefs.getString('items');
      if (itemsString != null) {
        final List<dynamic> itemsJson = jsonDecode(itemsString);
        final items = itemsJson.map((json) => Item.fromMap(json)).toList();
        emit(state.copyWith(items: items, status: ItemStatus.success));
      } else {
        emit(state.copyWith(items: [], status: ItemStatus.success));
      }
    } catch (e) {
      emit(state.copyWith(status: ItemStatus.failure));
    }
  }

  Future<void> _onAddItem(AddItem event, Emitter<ItemState> emit) async {
    final newItem = Item(
      id: _uuid.v4(),
      title: event.title,
      description: event.description,
      dueDate: event.dueDate,
    );
    final updatedItems = List<Item>.from(state.items)..add(newItem);
    await _saveItems(updatedItems);
    emit(state.copyWith(items: updatedItems));
  }

  Future<void> _onUpdateItem(UpdateItem event, Emitter<ItemState> emit) async {
    final updatedItems = state.items.map((item) {
      return item.id == event.id
          ? item.copyWith(isCompleted: !item.isCompleted)
          : item;
    }).toList();
    await _saveItems(updatedItems);
    emit(state.copyWith(items: updatedItems));
  }

  Future<void> _onDeleteItem(DeleteItem event, Emitter<ItemState> emit) async {
    final updatedItems =
        state.items.where((item) => item.id != event.id).toList();
    await _saveItems(updatedItems);
    emit(state.copyWith(items: updatedItems));
  }

  Future<void> _onEditItem(EditItem event, Emitter<ItemState> emit) async {
    final updatedItems = state.items.map((item) {
      return item.id == event.id
          ? item.copyWith(
              title: event.newTitle,
              description: event.newDescription,
              dueDate: event.newDueDate,
            )
          : item;
    }).toList();
    await _saveItems(updatedItems);
    emit(state.copyWith(items: updatedItems));
  }

  Future<void> _onClearCompleted(
      ClearCompleted event, Emitter<ItemState> emit) async {
    final updatedItems =
        state.items.where((item) => !item.isCompleted).toList();
    await _saveItems(updatedItems);
    emit(state.copyWith(items: updatedItems));
  }

  Future<void> _onReorderItem(
      ReorderItem event, Emitter<ItemState> emit) async {
    final newIndex =
        event.newIndex > event.oldIndex ? event.newIndex - 1 : event.newIndex;
    final items = List<Item>.from(state.items);
    final item = items.removeAt(event.oldIndex);
    items.insert(newIndex, item);

    // Emit the state optimistically before saving
    emit(state.copyWith(items: items));

    await _saveItems(items);
  }

  Future<void> _saveItems(List<Item> items) async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = items.map((item) => item.toMap()).toList();
    await prefs.setString('items', jsonEncode(itemsJson));
  }
}
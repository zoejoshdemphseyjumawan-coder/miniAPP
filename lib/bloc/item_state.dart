part of 'item_bloc.dart';

enum ItemStatus { initial, loading, success, failure }

class ItemState extends Equatable {
  final List<Item> items;
  final ItemStatus status;

  const ItemState({
    this.items = const <Item>[],
    this.status = ItemStatus.initial,
  });

  ItemState copyWith({
    List<Item>? items,
    ItemStatus? status,
  }) {
    return ItemState(
      items: items ?? this.items,
      status: status ?? this.status,
    );
  }

  @override
  List<Object> get props => [items, status];
}
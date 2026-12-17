import 'package:material_ui/material_ui.dart';

@immutable
class Dish {
  const Dish({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
  });

  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final int price;
  final String emoji;
}

@immutable
class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.distanceKm,
    required this.emoji,
    required this.dishes,
  });

  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final double distanceKm;
  final String emoji;
  final List<Dish> dishes;
}

@immutable
class Address {
  const Address({required this.id, required this.title, required this.line});

  final String id;
  final String title;
  final String line;

  @override
  bool operator ==(Object other) => other is Address && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

enum OrderStatus { active, done }

@immutable
class Order {
  const Order({
    required this.id,
    required this.summary,
    required this.total,
    required this.address,
    required this.status,
    this.comment = '',
  });

  final int id;
  final String summary;
  final int total;
  final Address address;
  final OrderStatus status;
  final String comment;

  Order copyWith({OrderStatus? status}) => Order(
        id: id,
        summary: summary,
        total: total,
        address: address,
        status: status ?? this.status,
        comment: comment,
      );
}

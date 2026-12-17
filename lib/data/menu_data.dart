import '../models/models.dart';

/// Тестові дані - у пам'яті, без мережі.
const restaurants = <Restaurant>[
  Restaurant(
    id: 'r1',
    name: 'Піцерія «Маргарита»',
    cuisine: 'Італійська',
    rating: 4.6,
    distanceKm: 1.2,
    emoji: '🍕',
    dishes: [
      Dish(id: 'd1', restaurantId: 'r1', name: 'Маргарита', description: 'Томати, моцарела, базилік', price: 180, emoji: '🍕'),
      Dish(id: 'd2', restaurantId: 'r1', name: 'Пепероні', description: 'Гостра ковбаска, сир', price: 220, emoji: '🌶️'),
      Dish(id: 'd3', restaurantId: 'r1', name: 'Тірамісу', description: 'Десерт на маскарпоне', price: 95, emoji: '🍰'),
    ],
  ),
  Restaurant(
    id: 'r2',
    name: 'Суші Ханако',
    cuisine: 'Японська',
    rating: 4.8,
    distanceKm: 3.5,
    emoji: '🍣',
    dishes: [
      Dish(id: 'd4', restaurantId: 'r2', name: 'Філадельфія', description: 'Лосось, сир, огірок', price: 260, emoji: '🍣'),
      Dish(id: 'd5', restaurantId: 'r2', name: 'Рамен', description: 'Курка, яйце, локшина', price: 210, emoji: '🍜'),
      Dish(id: 'd6', restaurantId: 'r2', name: 'Місо-суп', description: 'Тофу, водорості', price: 90, emoji: '🥣'),
      Dish(id: 'd7', restaurantId: 'r2', name: 'Моті', description: 'Рисові тістечка', price: 85, emoji: '🍡'),
    ],
  ),
  Restaurant(
    id: 'r3',
    name: 'Бургерна на розі',
    cuisine: 'Американська',
    rating: 4.1,
    distanceKm: 0.6,
    emoji: '🍔',
    dishes: [
      Dish(id: 'd8', restaurantId: 'r3', name: 'Чізбургер', description: 'Яловичина, чедар, соус', price: 150, emoji: '🍔'),
      Dish(id: 'd9', restaurantId: 'r3', name: 'Картопля фрі', description: 'Велика порція', price: 70, emoji: '🍟'),
      Dish(id: 'd10', restaurantId: 'r3', name: 'Мілкшейк', description: 'Ванільний', price: 85, emoji: '🥤'),
    ],
  ),
  Restaurant(
    id: 'r4',
    name: 'Борщ і вареники',
    cuisine: 'Українська',
    rating: 4.7,
    distanceKm: 2.1,
    emoji: '🥟',
    dishes: [
      Dish(id: 'd11', restaurantId: 'r4', name: 'Борщ з пампушками', description: 'З яловичиною і сметаною', price: 110, emoji: '🍲'),
      Dish(id: 'd12', restaurantId: 'r4', name: 'Вареники з картоплею', description: '8 штук, зі шкварками', price: 120, emoji: '🥟'),
      Dish(id: 'd13', restaurantId: 'r4', name: 'Сирники', description: 'Зі сметаною та варенням', price: 100, emoji: '🥞'),
    ],
  ),
];

const addresses = <Address>[
  Address(id: 'a1', title: 'Дім', line: 'вул. Соборна, 12, кв. 5'),
  Address(id: 'a2', title: 'Університет', line: 'бульв. Перемоги, 7, корп. 2'),
  Address(id: 'a3', title: 'Бабуся', line: 'вул. Шевченка, 44'),
];

Restaurant? restaurantById(String id) {
  for (final r in restaurants) {
    if (r.id == id) return r;
  }
  return null;
}

Dish? dishById(String restaurantId, String dishId) {
  final r = restaurantById(restaurantId);
  if (r == null) return null;
  for (final d in r.dishes) {
    if (d.id == dishId) return d;
  }
  return null;
}

Dish? dishByIdAnywhere(String dishId) {
  for (final r in restaurants) {
    for (final d in r.dishes) {
      if (d.id == dishId) return d;
    }
  }
  return null;
}

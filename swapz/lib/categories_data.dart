import 'package:flutter/material.dart';

class SubCategory {
  const SubCategory({
    required this.id,
    required this.name,
    required this.icon,
    this.itemCount,
  });

  final String id;
  final String name;
  final IconData icon;
  final int? itemCount;
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.subCategories,
    this.imageAsset,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final String? imageAsset;
  final List<SubCategory> subCategories;

  List<String> get subcategories =>
      subCategories.map((subCategory) => subCategory.name).toList();
}

typedef CategoryItem = Category;

const Color _purple = Color(0xFF5B0EA6);
const Color _orange = Color(0xFFFF8A00);
const Color _green = Color(0xFF7CB518);

const List<Category> kCategories = [
  Category(
    id: 'electronics',
    name: 'Electronics',
    icon: Icons.devices,
    imageAsset: 'assets/cat_electronics.png',
    color: _purple,
    subCategories: [
      SubCategory(id: 'mobiles', name: 'Mobiles', icon: Icons.smartphone),
      SubCategory(id: 'laptops', name: 'Laptops', icon: Icons.laptop),
      SubCategory(id: 'tablets', name: 'Tablets', icon: Icons.tablet),
      SubCategory(id: 'cameras', name: 'Cameras', icon: Icons.camera_alt),
      SubCategory(id: 'headphones', name: 'Headphones', icon: Icons.headphones),
      SubCategory(
        id: 'smart-watches',
        name: 'Smart Watches',
        icon: Icons.watch,
      ),
      SubCategory(id: 'tvs', name: 'TVs', icon: Icons.tv),
      SubCategory(
        id: 'gaming-consoles',
        name: 'Gaming Consoles',
        icon: Icons.sports_esports,
      ),
    ],
  ),
  Category(
    id: 'vehicles',
    name: 'Vehicles',
    icon: Icons.directions_car,
    imageAsset: 'assets/cat_vehicles.png',
    color: _orange,
    subCategories: [
      SubCategory(id: 'cars', name: 'Cars', icon: Icons.directions_car),
      SubCategory(id: 'bikes', name: 'Bikes', icon: Icons.two_wheeler),
      SubCategory(id: 'scooters', name: 'Scooters', icon: Icons.moped),
      SubCategory(id: 'bicycles', name: 'Bicycles', icon: Icons.pedal_bike),
      SubCategory(id: 'spare-parts', name: 'Spare Parts', icon: Icons.build),
    ],
  ),
  Category(
    id: 'home-appliances',
    name: 'Home Appliances',
    icon: Icons.kitchen,
    color: _green,
    subCategories: [
      SubCategory(
        id: 'refrigerators',
        name: 'Refrigerators',
        icon: Icons.kitchen,
      ),
      SubCategory(
        id: 'washing-machines',
        name: 'Washing Machines',
        icon: Icons.local_laundry_service,
      ),
      SubCategory(
        id: 'air-conditioners',
        name: 'Air Conditioners',
        icon: Icons.ac_unit,
      ),
      SubCategory(
        id: 'microwaves-ovens',
        name: 'Microwaves and Ovens',
        icon: Icons.microwave,
      ),
      SubCategory(
        id: 'fans-heaters',
        name: 'Fans and Heaters',
        icon: Icons.mode_fan_off,
      ),
      SubCategory(
        id: 'kitchen-appliances',
        name: 'Kitchen Appliances',
        icon: Icons.blender,
      ),
    ],
  ),
  Category(
    id: 'furniture',
    name: 'Furniture',
    icon: Icons.chair,
    imageAsset: 'assets/cat_furniture.png',
    color: _purple,
    subCategories: [
      SubCategory(
        id: 'sofas-chairs',
        name: 'Sofas and Chairs',
        icon: Icons.chair,
      ),
      SubCategory(
        id: 'beds-mattresses',
        name: 'Beds and Mattresses',
        icon: Icons.bed,
      ),
      SubCategory(
        id: 'tables-desks',
        name: 'Tables and Desks',
        icon: Icons.table_restaurant,
      ),
      SubCategory(
        id: 'wardrobes-storage',
        name: 'Wardrobes and Storage',
        icon: Icons.door_sliding,
      ),
      SubCategory(
        id: 'office-furniture',
        name: 'Office Furniture',
        icon: Icons.desk,
      ),
      SubCategory(id: 'home-decor', name: 'Home Decor', icon: Icons.weekend),
    ],
  ),
  Category(
    id: 'fashion',
    name: 'Fashion',
    icon: Icons.checkroom,
    imageAsset: 'assets/cat_fashion.png',
    color: _orange,
    subCategories: [
      SubCategory(id: 'mens-clothing', name: "Men's Clothing", icon: Icons.man),
      SubCategory(
        id: 'womens-clothing',
        name: "Women's Clothing",
        icon: Icons.woman,
      ),
      SubCategory(
        id: 'kids-clothing',
        name: "Kids' Clothing",
        icon: Icons.child_friendly,
      ),
      SubCategory(id: 'footwear', name: 'Footwear', icon: Icons.roller_skating),
      SubCategory(
        id: 'bags-wallets',
        name: 'Bags and Wallets',
        icon: Icons.backpack,
      ),
      SubCategory(id: 'watches', name: 'Watches', icon: Icons.watch),
      SubCategory(
        id: 'jewellery-accessories',
        name: 'Jewellery and Accessories',
        icon: Icons.diamond,
      ),
    ],
  ),
  Category(
    id: 'books-education',
    name: 'Books and Education',
    icon: Icons.menu_book,
    imageAsset: 'assets/cat_books.png',
    color: _green,
    subCategories: [
      SubCategory(
        id: 'school-textbooks',
        name: 'School and College Textbooks',
        icon: Icons.menu_book,
      ),
      SubCategory(
        id: 'competitive-exam-books',
        name: 'Competitive Exam Books',
        icon: Icons.school,
      ),
      SubCategory(
        id: 'novels-general-books',
        name: 'Novels and General Books',
        icon: Icons.auto_stories,
      ),
      SubCategory(id: 'stationery', name: 'Stationery', icon: Icons.edit),
      SubCategory(
        id: 'musical-instruments',
        name: 'Musical Instruments',
        icon: Icons.music_note,
      ),
    ],
  ),
  Category(
    id: 'kids-baby',
    name: 'Kids and Baby',
    icon: Icons.child_care,
    color: _purple,
    subCategories: [
      SubCategory(id: 'toys', name: 'Toys', icon: Icons.toys),
      SubCategory(
        id: 'strollers-prams',
        name: 'Strollers and Prams',
        icon: Icons.child_friendly,
      ),
      SubCategory(
        id: 'baby-furniture',
        name: 'Baby Furniture',
        icon: Icons.bed,
      ),
      SubCategory(id: 'school-bags', name: 'School Bags', icon: Icons.backpack),
      SubCategory(
        id: 'baby-care',
        name: 'Baby Care Items',
        icon: Icons.health_and_safety,
      ),
    ],
  ),
  Category(
    id: 'sports-fitness',
    name: 'Sports and Fitness',
    icon: Icons.fitness_center,
    color: _orange,
    subCategories: [
      SubCategory(
        id: 'gym-equipment',
        name: 'Gym Equipment',
        icon: Icons.fitness_center,
      ),
      SubCategory(
        id: 'cricket-sports-gear',
        name: 'Cricket and Sports Gear',
        icon: Icons.sports_cricket,
      ),
      SubCategory(
        id: 'cycling-gear',
        name: 'Cycling Gear',
        icon: Icons.pedal_bike,
      ),
      SubCategory(
        id: 'yoga-outdoor',
        name: 'Yoga and Outdoor Equipment',
        icon: Icons.self_improvement,
      ),
    ],
  ),
  Category(
    id: 'home-kitchen',
    name: 'Home and Kitchen',
    icon: Icons.countertops,
    color: _green,
    subCategories: [
      SubCategory(
        id: 'cookware-utensils',
        name: 'Cookware and Utensils',
        icon: Icons.soup_kitchen,
      ),
      SubCategory(
        id: 'crockery-cutlery',
        name: 'Crockery and Cutlery',
        icon: Icons.restaurant,
      ),
      SubCategory(
        id: 'storage-organizers',
        name: 'Storage and Organizers',
        icon: Icons.inventory_2,
      ),
      SubCategory(
        id: 'lighting-curtains',
        name: 'Lighting and Curtains',
        icon: Icons.light,
      ),
    ],
  ),
  Category(
    id: 'tools-industrial',
    name: 'Tools and Industrial',
    icon: Icons.construction,
    color: _purple,
    subCategories: [
      SubCategory(id: 'power-tools', name: 'Power Tools', icon: Icons.handyman),
      SubCategory(id: 'hand-tools', name: 'Hand Tools', icon: Icons.build),
      SubCategory(
        id: 'garden-equipment',
        name: 'Garden Equipment',
        icon: Icons.yard,
      ),
      SubCategory(
        id: 'shop-business-equipment',
        name: 'Shop and Business Equipment',
        icon: Icons.store,
      ),
    ],
  ),
  Category(
    id: 'collectibles-hobbies',
    name: 'Collectibles and Hobbies',
    icon: Icons.collections,
    color: _orange,
    subCategories: [
      SubCategory(id: 'antiques', name: 'Antiques', icon: Icons.history_edu),
      SubCategory(
        id: 'coins-stamps',
        name: 'Coins and Stamps',
        icon: Icons.monetization_on,
      ),
      SubCategory(
        id: 'art-handicrafts',
        name: 'Art and Handicrafts',
        icon: Icons.palette,
      ),
      SubCategory(
        id: 'board-games-puzzles',
        name: 'Board Games and Puzzles',
        icon: Icons.extension,
      ),
    ],
  ),
  Category(
    id: 'pets',
    name: 'Pets',
    icon: Icons.pets,
    color: _green,
    subCategories: [
      SubCategory(
        id: 'pet-accessories',
        name: 'Pet Accessories',
        icon: Icons.pets,
      ),
      SubCategory(
        id: 'cages-aquariums',
        name: 'Cages and Aquariums',
        icon: Icons.water,
      ),
      SubCategory(
        id: 'pet-food-supplies',
        name: 'Pet Food and Supplies',
        icon: Icons.restaurant,
      ),
    ],
  ),
  Category(
    id: 'tickets',
    name: 'Tickets',
    icon: Icons.confirmation_number,
    color: _purple,
    subCategories: [
      SubCategory(
        id: 'movie-tickets',
        name: 'Movie Tickets',
        icon: Icons.movie,
      ),
      SubCategory(
        id: 'match-tickets',
        name: 'Match Tickets',
        icon: Icons.sports,
      ),
    ],
  ),
  Category(
    id: 'others',
    name: 'Others',
    icon: Icons.more_horiz,
    color: _orange,
    subCategories: [],
  ),
];

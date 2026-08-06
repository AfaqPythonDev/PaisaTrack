import 'package:flutter/material.dart';

class CategoryItem {
  final String id;
  final String name;
  final String emoji;
  final Color color;
  final List<String> subcategories;

  const CategoryItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.subcategories,
  });
}

class AppCategories {
  static const List<CategoryItem> expenseCategories = [
    CategoryItem(
      id: 'traveling',
      name: 'Traveling',
      emoji: '🚗',
      color: Color(0xFF3B82F6),
      subcategories: [
        'InDrive',
        'Careem',
        'Uber',
        'Car',
        'BRT',
        'Bus',
        'Rickshaw',
        'Taxi',
        'Bike',
        'Motorcycle',
        'Train',
        'Flight',
        'Fuel',
        'Parking',
        'Toll',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'meals',
      name: 'Meals',
      emoji: '🍽️',
      color: Color(0xFFF59E0B),
      subcategories: [
        'Breakfast',
        'Lunch',
        'Dinner',
        'Snacks',
        'Tea/Chai',
        'Coffee',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'restaurant',
      name: 'Restaurant',
      emoji: '🍛',
      color: Color(0xFFEF4444),
      subcategories: [
        'Fish',
        'Grill Fish',
        'Chicken Karahi',
        'Mutton Karahi',
        'Haleem',
        'Daal',
        'Chawal',
        'Kabab',
        'Chicken Tikka',
        'Mutton Tikka',
        'Chicken',
        'Naan',
        'Lassi',
        'BBQ',
        'Biryani',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'entertainment',
      name: 'Entertainment',
      emoji: '🎬',
      color: Color(0xFF8B5CF6),
      subcategories: [
        'Movies',
        'Fast Food',
        'Cricket',
        'Dining Out',
        'Streaming Subscriptions',
        'Gaming',
        'Outings',
        'Events',
        'Concerts',
        'Amusement Park',
        'Sports',
        'Gym',
        'Books',
        'Music Subscriptions',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'grocery',
      name: 'Grocery',
      emoji: '🛒',
      color: Color(0xFF10B981),
      subcategories: [
        'Toothpaste & Toothbrush',
        'Soap / Body Wash',
        'Shampoo',
        'Vegetables',
        'Fruits',
        'Meat',
        'Rice',
        'Flour (Atta)',
        'Oil/Ghee',
        'Milk',
        'Eggs',
        'Sugar',
        'Tea',
        'Spices',
        'Cleaning Supplies',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'clothes',
      name: 'Clothes',
      emoji: '👕',
      color: Color(0xFFEC4899),
      subcategories: [
        'Shirt',
        'Trousers',
        'Jeans',
        'Shalwar Kameez',
        'Waistcoat',
        'Sweater',
        'Hoodie',
        'Jacket',
        'Sherwani',
        'Coat',
        'Blazer',
        'Vest',
        'Undershirt',
        'Socks',
        'Cap',
        'Topi',
        'Belt',
        'Scarf',
        'Muffler',
        'Shoes',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'accessories',
      name: 'Accessories',
      emoji: '⌚',
      color: Color(0xFF14B8A6),
      subcategories: [
        'Belt',
        'Cap',
        'Topi',
        'Scarf',
        'Muffler',
        'Sunglasses',
        'Wristwatch',
        'Wallet',
        'Tie',
        'Cufflinks',
        'Bracelet',
        'Ring',
        'Chain/Necklace',
        'Pocket Square',
        'Keychain',
        'Hat',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'personal_care',
      name: 'Personal Care',
      emoji: '💈',
      color: Color(0xFF06B6D4),
      subcategories: [
        'Salon',
        'Haircut',
        'Skincare',
        'Razor',
        'Shaving Cream',
        'Perfume',
        'Deodorant',
        'Toothpaste',
        'Oral Care',
        'Shampoo',
        'Hair Oil',
        'Cosmetics',
        'Makeup',
        'Soap / Body Wash',
        'Sunscreen',
        'Nail Care',
        'Hand Cream',
        'Lotion',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'health',
      name: 'Health',
      emoji: '🏥',
      color: Color(0xFFF43F5E),
      subcategories: [
        'Doctor Visits',
        'Medicine',
        'Pharmacy',
        'Health Insurance',
        'Supplements',
        'Physiotherapy',
        'Dental Checkup',
        'Eye Checkup',
        'Lab Tests',
        'Hospital Bills',
        'First Aid',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'bills',
      name: 'Bills & Utilities',
      emoji: '💡',
      color: Color(0xFFEAB308),
      subcategories: [
        'Electricity',
        'Gas',
        'Water',
        'Internet',
        'Mobile Load/Package',
        'Rent',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'education',
      name: 'Education',
      emoji: '📚',
      color: Color(0xFF6366F1),
      subcategories: [
        'Fees',
        'Books',
        'Stationery',
        'Courses',
        'Other'
      ],
    ),
    CategoryItem(
      id: 'other',
      name: 'Other',
      emoji: '📦',
      color: Color(0xFF64748B),
      subcategories: [
        'General',
        'Gifts',
        'Charity/Zakat',
        'Donations',
        'Other'
      ],
    ),
  ];

  static const List<CategoryItem> incomeCategories = [
    CategoryItem(
      id: 'salary',
      name: 'Salary',
      emoji: '💼',
      color: Color(0xFF10B981),
      subcategories: ['Regular Salary', 'Overtime', 'Stipend', 'Other'],
    ),
    CategoryItem(
      id: 'business',
      name: 'Business',
      emoji: '🧾',
      color: Color(0xFF3B82F6),
      subcategories: ['Sales Revenue', 'Services', 'Consulting', 'Other'],
    ),
    CategoryItem(
      id: 'freelance',
      name: 'Freelance',
      emoji: '💻',
      color: Color(0xFF8B5CF6),
      subcategories: ['Upwork', 'Fiverr', 'Direct Client', 'Project', 'Other'],
    ),
    CategoryItem(
      id: 'rental',
      name: 'Rental Income',
      emoji: '🏠',
      color: Color(0xFFF59E0B),
      subcategories: ['House Rent', 'Shop Rent', 'Land Rent', 'Other'],
    ),
    CategoryItem(
      id: 'gift',
      name: 'Gift',
      emoji: '🎁',
      color: Color(0xFFEC4899),
      subcategories: ['Eidi', 'Birthday', 'Family Support', 'Other'],
    ),
    CategoryItem(
      id: 'profit',
      name: 'Profit/Return',
      emoji: '📈',
      color: Color(0xFF14B8A6),
      subcategories: ['Dividend', 'Profit Sharing', 'Investment Return', 'Other'],
    ),
    CategoryItem(
      id: 'bonus',
      name: 'Bonus',
      emoji: '💰',
      color: Color(0xFFEAB308),
      subcategories: ['Annual Bonus', 'Performance Bonus', 'Eid Bonus', 'Other'],
    ),
    CategoryItem(
      id: 'other_income',
      name: 'Other',
      emoji: '📦',
      color: Color(0xFF64748B),
      subcategories: ['Cashback', 'Refund', 'Misc', 'Other'],
    ),
  ];

  static CategoryItem getExpenseCategory(String id) {
    return expenseCategories.firstWhere(
      (c) => c.id == id,
      orElse: () => expenseCategories.last,
    );
  }

  static CategoryItem getIncomeCategory(String id) {
    return incomeCategories.firstWhere(
      (c) => c.id == id,
      orElse: () => incomeCategories.last,
    );
  }
}

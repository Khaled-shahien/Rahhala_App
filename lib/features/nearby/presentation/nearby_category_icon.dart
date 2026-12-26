import 'package:flutter/material.dart';

/// The picture for a category name sent by the API.
IconData nearbyCategoryIcon(String category) => switch (category) {
      'Restaurant' => Icons.restaurant_rounded,
      'Cafe' => Icons.local_cafe_outlined,
      'Shopping' => Icons.shopping_bag_outlined,
      'Emergency' => Icons.local_hospital_outlined,
      'Supermarket' => Icons.local_grocery_store_outlined,
      _ => Icons.place_outlined,
    };

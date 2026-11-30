/// Ghar ki ek cheez jo user ko dhoondni hai.
class HuntItem {
  final String id; // DB mein yehi save hota hai
  final String name;
  final String emoji; // image na ho to yeh dikhega
  final List<String> keywords; // ML Kit labels (lowercase)

  const HuntItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.keywords,
  });

  /// `assets/hunt/<id>.png`
  String get asset => 'assets/hunt/$id.png';
}

const huntItems = [
  HuntItem(id: 'bottle', name: 'Water Bottle', emoji: '🧴', keywords: ['bottle', 'water bottle', 'plastic bottle']),
  HuntItem(id: 'cup', name: 'Cup / Mug', emoji: '☕', keywords: ['cup', 'mug', 'coffee cup']),
  HuntItem(id: 'shoe', name: 'Shoe', emoji: '👟', keywords: ['shoe', 'footwear', 'sneakers', 'sandal', 'slipper']),
  HuntItem(id: 'chair', name: 'Chair', emoji: '🪑', keywords: ['chair', 'office chair']),
  HuntItem(id: 'book', name: 'Book', emoji: '📖', keywords: ['book', 'publication']),
  HuntItem(id: 'spoon', name: 'Spoon / Fork', emoji: '🥄', keywords: ['spoon', 'fork', 'cutlery']),
  HuntItem(id: 'laptop', name: 'Laptop', emoji: '💻', keywords: ['laptop', 'netbook', 'computer']),
  HuntItem(id: 'plant', name: 'Plant', emoji: '🪴', keywords: ['plant', 'houseplant', 'flowerpot']),
  HuntItem(id: 'pillow', name: 'Pillow', emoji: '🛏️', keywords: ['pillow', 'cushion']),
  HuntItem(id: 'clock', name: 'Clock', emoji: '🕰️', keywords: ['clock', 'wall clock', 'alarm clock']),
  HuntItem(id: 'lamp', name: 'Lamp', emoji: '💡', keywords: ['lamp', 'light fixture', 'lighting']),
  HuntItem(id: 'bag', name: 'Bag', emoji: '🎒', keywords: ['bag', 'backpack', 'handbag']),
  HuntItem(id: 'glasses', name: 'Glasses', emoji: '👓', keywords: ['glasses', 'sunglasses', 'eyewear']),
  HuntItem(id: 'tv', name: 'Television', emoji: '📺', keywords: ['television', 'television set', 'tv']),
  HuntItem(id: 'table', name: 'Table', emoji: '🪵', keywords: ['table', 'desk', 'coffee table']),
  HuntItem(id: 'sofa', name: 'Sofa', emoji: '🛋️', keywords: ['couch', 'sofa']),
  HuntItem(id: 'plate', name: 'Plate / Bowl', emoji: '🍽️', keywords: ['plate', 'dish', 'bowl', 'tableware']),
  HuntItem(id: 'fridge', name: 'Fridge', emoji: '🧊', keywords: ['refrigerator', 'fridge', 'home appliance']),
  HuntItem(id: 'umbrella', name: 'Umbrella', emoji: '☂️', keywords: ['umbrella']),
  HuntItem(id: 'towel', name: 'Towel', emoji: '🧺', keywords: ['towel', 'textile']),
];

/// Id se item dhoondta hai. Na mile (ya id khali ho) to null = random.
HuntItem? huntItemById(String id) {
  for (final i in huntItems) {
    if (i.id == id) return i;
  }
  return null;
}
/// Ghar ki ek cheez jo user ko dhoondni hai.
class HuntItem {
  final String id; // DB mein yehi save hota hai
  final String name;
  final String emoji; // image na ho to yeh dikhega
  final String category;
  final List<String> keywords; // ML Kit labels (lowercase)

  const HuntItem({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.keywords,
  });

  /// `assets/hunt/<id>.png`
  String get asset => 'assets/hunt/$id.png';
}

/// Screen par sections isi tarteeb se dikhenge.
const huntCategories = [
  'Kitchen',
  'Living room',
  'My room',
  'My stuff',
  'Entrance',
  'Plants',
  'Animals',
  'Bathroom',
];

const huntItems = [
  // Kitchen
  HuntItem(id: 'bottle', name: 'Water Bottle', emoji: '🧴', category: 'Kitchen', keywords: ['bottle', 'water bottle', 'plastic bottle']),
  HuntItem(id: 'cup', name: 'Cup / Mug', emoji: '☕', category: 'Kitchen', keywords: ['cup', 'mug', 'coffee cup']),
  HuntItem(id: 'spoon', name: 'Spoon / Fork', emoji: '🥄', category: 'Kitchen', keywords: ['spoon', 'fork', 'cutlery']),
  HuntItem(id: 'plate', name: 'Plate / Bowl', emoji: '🍽️', category: 'Kitchen', keywords: ['plate', 'dish', 'bowl', 'tableware']),
  HuntItem(id: 'fridge', name: 'Fridge', emoji: '🧊', category: 'Kitchen', keywords: ['refrigerator', 'fridge', 'home appliance']),
  // Living room
  HuntItem(id: 'sofa', name: 'Sofa', emoji: '🛋️', category: 'Living room', keywords: ['couch', 'sofa']),
  HuntItem(id: 'tv', name: 'Television', emoji: '📺', category: 'Living room', keywords: ['television', 'television set', 'tv']),
  HuntItem(id: 'table', name: 'Table', emoji: '🪵', category: 'Living room', keywords: ['table', 'desk', 'coffee table']),
  HuntItem(id: 'clock', name: 'Clock', emoji: '🕰️', category: 'Living room', keywords: ['clock', 'wall clock', 'alarm clock']),
  // My room
  HuntItem(id: 'pillow', name: 'Pillow', emoji: '🛏️', category: 'My room', keywords: ['pillow', 'cushion']),
  HuntItem(id: 'chair', name: 'Chair', emoji: '🪑', category: 'My room', keywords: ['chair', 'office chair']),
  HuntItem(id: 'book', name: 'Book', emoji: '📖', category: 'My room', keywords: ['book', 'publication']),
  HuntItem(id: 'laptop', name: 'Laptop', emoji: '💻', category: 'My room', keywords: ['laptop', 'netbook', 'computer']),
  HuntItem(id: 'lamp', name: 'Lamp', emoji: '💡', category: 'My room', keywords: ['lamp', 'light fixture', 'lighting']),
  // My stuff
  HuntItem(id: 'glasses', name: 'Glasses', emoji: '👓', category: 'My stuff', keywords: ['glasses', 'sunglasses', 'eyewear']),
  HuntItem(id: 'bag', name: 'Bag', emoji: '🎒', category: 'My stuff', keywords: ['bag', 'backpack', 'handbag']),
  HuntItem(id: 'hat', name: 'Hat / Cap', emoji: '🧢', category: 'My stuff', keywords: ['hat', 'cap', 'headgear']),
  HuntItem(id: 'phone', name: 'Phone', emoji: '📱', category: 'My stuff', keywords: ['mobile phone', 'smartphone', 'gadget', 'telephone']),
  // Entrance
  HuntItem(id: 'shoe', name: 'Shoe', emoji: '👟', category: 'Entrance', keywords: ['shoe', 'footwear', 'sneakers', 'sandal', 'slipper']),
  HuntItem(id: 'umbrella', name: 'Umbrella', emoji: '☂️', category: 'Entrance', keywords: ['umbrella']),
  HuntItem(id: 'bicycle', name: 'Bicycle', emoji: '🚲', category: 'Entrance', keywords: ['bicycle', 'bike']),
  // Plants
  HuntItem(id: 'plant', name: 'Plant', emoji: '🪴', category: 'Plants', keywords: ['plant', 'houseplant', 'flowerpot']),
  HuntItem(id: 'flower', name: 'Flower', emoji: '🌸', category: 'Plants', keywords: ['flower', 'petal']),
  // Animals
  HuntItem(id: 'dog', name: 'Dog', emoji: '🐶', category: 'Animals', keywords: ['dog']),
  HuntItem(id: 'cat', name: 'Cat', emoji: '🐱', category: 'Animals', keywords: ['cat']),
  // Bathroom
  HuntItem(id: 'towel', name: 'Towel', emoji: '🧺', category: 'Bathroom', keywords: ['towel', 'textile']),
  HuntItem(id: 'sink', name: 'Sink', emoji: '🚰', category: 'Bathroom', keywords: ['sink', 'bathroom sink', 'tap', 'plumbing fixture']),
];

/// Id se item dhoondta hai. Na mile to null.
HuntItem? huntItemById(String id) {
  for (final i in huntItems) {
    if (i.id == id) return i;
  }
  return null;
}

/// "cup,shoe" -> {'cup','shoe'}. Khali string -> khali set.
Set<String> parseHuntIds(String csv) =>
    csv.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toSet();

/// Set -> DB string. Sab select hon to '' (yani sab items).
String joinHuntIds(Set<String> ids) {
  if (ids.length >= huntItems.length) return '';
  return (ids.toList()..sort()).join(',');
}

/// Alarm bajne par is list mein se random item aayega.
/// Khali ya galat ids ho to sab items.
List<HuntItem> huntPool(String? csv) {
  final ids = parseHuntIds(csv ?? '');
  final pool = huntItems.where((i) => ids.contains(i.id)).toList();
  return pool.isEmpty ? huntItems : pool;
}
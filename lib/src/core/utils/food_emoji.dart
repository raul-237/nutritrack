/// Returns the most visually accurate emoji for a given food name.
/// Falls back to category emoji, then a generic icon.
String foodEmoji(String name, {String category = ''}) {
  final n = name.toLowerCase();

  // ── Plats camerounais ──────────────────────────────────────────────────────
  if (n.contains('ndolé') || n.contains('ndole'))           return '🥬';
  if (n.contains('poulet dg'))                              return '🍗';
  if (n.contains('kondré') || n.contains('kondre'))         return '🐐';
  if (n.contains('mbongo'))                                 return '🫕';
  if (n.contains('mbanga'))                                 return '🌴';
  if (n.contains('ekwang'))                                 return '🌿';
  if (n.contains('eru') || n.contains('okok'))              return '🥬';
  if (n.contains('koki'))                                   return '🫘';
  if (n.contains('sanga'))                                  return '🌽';
  if (n.contains('nkui'))                                   return '🍲';
  if (n.contains('beignet') && n.contains('haricot'))       return '🍡';
  if (n.contains('bouillie') && n.contains('maïs'))         return '🥣';
  if (n.contains('bouillie') && n.contains('mil'))          return '🥣';
  if (n.contains('bouillie') && n.contains('sorgho'))       return '🥣';
  if (n.contains('bouillie'))                               return '🥣';
  if (n.contains('fufu'))                                   return '🫓';
  if (n.contains('miondo') || n.contains('bobolo'))         return '🥖';
  if (n.contains('bâton') || n.contains('baton'))           return '🥖';
  if (n.contains('sauce arachide'))                         return '🥜';
  if (n.contains('sauce gombo'))                            return '🐟';
  if (n.contains('sauce tomate'))                           return '🍅';
  if (n.contains('bouillon') && n.contains('bœuf'))        return '🍲';
  if (n.contains('bouillon'))                               return '🫕';
  if (n.contains('mbamba'))                                 return '🐟';

  // ── Féculents locaux ───────────────────────────────────────────────────────
  if (n.contains('plantain') && n.contains('mûr'))          return '🍌';
  if (n.contains('plantain'))                               return '🍌';
  if (n.contains('macabo'))                                 return '🌰';
  if (n.contains('taro'))                                   return '🥔';
  if (n.contains('igname'))                                 return '🍠';
  if (n.contains('manioc'))                                 return '🌾';
  if (n.contains('riz'))                                    return '🍚';

  // ── Protéines locales ──────────────────────────────────────────────────────
  if (n.contains('tilapia'))                                return '🐟';
  if (n.contains('capitaine') || n.contains('kongolo'))     return '🐠';
  if (n.contains('machoiron'))                              return '🐟';
  if (n.contains('crevette'))                               return '🦐';
  if (n.contains('poisson fumé'))                           return '🐡';
  if (n.contains('poisson braisé'))                         return '🐟';
  if (n.contains('poisson'))                                return '🐟';
  if (n.contains('poulet'))                                 return '🍗';
  if (n.contains('chèvre') || n.contains('chevre'))         return '🐐';
  if (n.contains('mouton'))                                 return '🐑';
  if (n.contains('bœuf') || n.contains('boeuf'))           return '🥩';
  if (n.contains('viande'))                                 return '🥩';
  if (n.contains('njama') || n.contains('njama-njama'))     return '🫛';

  // ── Légumes ────────────────────────────────────────────────────────────────
  if (n.contains('tomate'))                                 return '🍅';
  if (n.contains('oignon'))                                 return '🧅';
  if (n.contains('gombo') || n.contains('okra'))            return '🥒';
  if (n.contains('chou'))                                   return '🥬';
  if (n.contains('poivron'))                                return '🫑';
  if (n.contains('aubergine'))                              return '🍆';
  if (n.contains('feuille'))                                return '🌿';
  if (n.contains('épinard') || n.contains('epinard'))       return '🌿';
  if (n.contains('ail'))                                    return '🧄';
  if (n.contains('gingembre'))                              return '🫚';
  if (n.contains('piment'))                                 return '🌶';

  // ── Fruits locaux ──────────────────────────────────────────────────────────
  if (n.contains('mangue'))                                 return '🥭';
  if (n.contains('papaye'))                                 return '🍈';
  if (n.contains('goyave'))                                 return '🍏';
  if (n.contains('ananas'))                                 return '🍍';
  if (n.contains('banane'))                                 return '🍌';
  if (n.contains('orange'))                                 return '🍊';
  if (n.contains('citron'))                                 return '🍋';
  if (n.contains('noix de coco') || n.contains('coco'))    return '🥥';
  if (n.contains('avocat'))                                 return '🥑';
  if (n.contains('passion') || n.contains('maracuja'))      return '🍑';
  if (n.contains('fruit'))                                  return '🍓';

  // ── Petit-déjeuner / œufs ─────────────────────────────────────────────────
  if (n.contains('omelette'))                               return '🍳';
  if (n.contains('œuf') || n.contains('oeuf'))             return '🥚';
  if (n.contains('pain beurre') || n.contains('tartine'))   return '🍞';
  if (n.contains('pain'))                                   return '🍞';
  if (n.contains('beurre'))                                 return '🧈';

  // ── Boissons ───────────────────────────────────────────────────────────────
  if (n.contains('bissap') || n.contains('hibiscus'))       return '🌺';
  if (n.contains('jus de gingembre'))                       return '🫚';
  if (n.contains('jus') && n.contains('mangue'))            return '🥭';
  if (n.contains('jus'))                                    return '🧃';
  if (n.contains('café') || n.contains('cafe'))             return '☕';
  if (n.contains('thé') || n.contains('the'))              return '🍵';
  if (n.contains('kinkeliba'))                              return '🍵';
  if (n.contains('lait caillé') || n.contains('kossam'))   return '🥛';
  if (n.contains('lait'))                                   return '🥛';
  if (n.contains('eau'))                                    return '💧';

  // ── Céréales & graines ────────────────────────────────────────────────────
  if (n.contains('maïs') || n.contains('mais'))            return '🌽';
  if (n.contains('mil') || n.contains('sorgho'))            return '🌾';
  if (n.contains('arachide') || n.contains('cacahuète'))   return '🥜';
  if (n.contains('haricot'))                                return '🫘';
  if (n.contains('sésame') || n.contains('sesame'))        return '🌱';
  if (n.contains('farine'))                                 return '🌾';

  // ── Laitiers ──────────────────────────────────────────────────────────────
  if (n.contains('yaourt') || n.contains('yogurt'))        return '🫙';
  if (n.contains('fromage'))                                return '🧀';

  // ── Matières grasses ──────────────────────────────────────────────────────
  if (n.contains('huile de palme'))                         return '🫙';
  if (n.contains('huile'))                                  return '🫙';

  // ── Fallback by category ───────────────────────────────────────────────────
  switch (category) {
    case 'Plats camerounais': return '🍽';
    case 'Féculents locaux':  return '🌾';
    case 'Protéines locales': return '🐟';
    case 'Légumes locaux':    return '🥬';
    case 'Fruits locaux':     return '🍓';
    case 'Petit-déjeuner':    return '🍳';
    case 'Céréales':          return '🌾';
    case 'Protéines':         return '🥩';
    case 'Légumes':           return '🥦';
    case 'Laitiers':          return '🥛';
    case 'Boissons':          return '💧';
    case 'Matières grasses':  return '🫙';
  }
  return '🍴';
}

import 'package:flutter/widgets.dart';
import '../providers/language_provider.dart';
import 'package:provider/provider.dart';

/// App-wide translations.
/// Usage:  final t = Tr.of(context);   then  t.home,  t.save,  t.breakfast …
class Tr {
  final String _c; // language code
  const Tr._(this._c);

  static Tr of(BuildContext ctx) => Tr._(ctx.watch<LanguageProvider>().code);

  // ── Helper: pick the right string by code ──────────────────────────────────
  //    Order: fr · en · es · de · zh · ar · it · pt
  String _s(
    String fr,
    String en,
    String es,
    String de,
    String zh,
    String ar,
    String it,
    String pt,
  ) => switch (_c) {
    'en' => en,
    'es' => es,
    'de' => de,
    'zh' => zh,
    'ar' => ar,
    'it' => it,
    'pt' => pt,
    _ => fr,
  };

  // ── Navigation ─────────────────────────────────────────────────────────────

  String get home => _s(
    'Accueil',
    'Home',
    'Inicio',
    'Start',
    '主页',
    'الرئيسية',
    'Inizio',
    'Início',
  );
  String get plan =>
      _s('Plan', 'Plan', 'Plan', 'Plan', '计划', 'خطة', 'Piano', 'Plano');
  String get journal => _s(
    'Journal',
    'Journal',
    'Diario',
    'Tagebuch',
    '日记',
    'يوميات',
    'Diario',
    'Diário',
  );
  String get profile => _s(
    'Profil',
    'Profile',
    'Perfil',
    'Profil',
    '我的',
    'ملفي',
    'Profilo',
    'Perfil',
  );

  // ── Common actions ─────────────────────────────────────────────────────────

  String get next => _s(
    'Prochain',
    'Next',
    'Siguiente',
    'Nächste',
    '下一个',
    'التالي',
    'Prossimo',
    'Próximo',
  );

  String get save => _s(
    'Enregistrer',
    'Save',
    'Guardar',
    'Speichern',
    '保存',
    'حفظ',
    'Salva',
    'Salvar',
  );
  String get cancel => _s(
    'Annuler',
    'Cancel',
    'Cancelar',
    'Abbrechen',
    '取消',
    'إلغاء',
    'Annulla',
    'Cancelar',
  );
  String get back => _s(
    'Retour',
    'Back',
    'Volver',
    'Zurück',
    '返回',
    'رجوع',
    'Indietro',
    'Voltar',
  );
  String get edit => _s(
    'Modifier',
    'Edit',
    'Editar',
    'Bearbeiten',
    '编辑',
    'تعديل',
    'Modifica',
    'Editar',
  );
  String get add => _s(
    'Ajouter',
    'Add',
    'Añadir',
    'Hinzufügen',
    '添加',
    'إضافة',
    'Aggiungi',
    'Adicionar',
  );
  String get retry => _s(
    'Réessayer',
    'Retry',
    'Reintentar',
    'Wiederholen',
    '重试',
    'إعادة',
    'Riprova',
    'Tentar novamente',
  );
  String get logout => _s(
    'Se déconnecter',
    'Log out',
    'Cerrar sesión',
    'Abmelden',
    '退出',
    'تسجيل خروج',
    'Esci',
    'Sair',
  );
  String get quantity => _s(
    'Quantité',
    'Quantity',
    'Cantidad',
    'Menge',
    '数量',
    'الكمية',
    'Quantità',
    'Quantidade',
  );
  String get loading => _s(
    'Chargement…',
    'Loading…',
    'Cargando…',
    'Laden…',
    '加载中…',
    'جارٍ التحميل…',
    'Caricamento…',
    'Carregando…',
  );

  // ── Page titles ────────────────────────────────────────────────────────────

  String get pageAddMeal => _s(
    'Ajouter un repas',
    'Add a meal',
    'Añadir comida',
    'Mahlzeit hinzufügen',
    '添加餐食',
    'إضافة وجبة',
    'Aggiungi pasto',
    'Adicionar refeição',
  );
  String get pagePlan => _s(
    'Mon plan nutritionnel',
    'My nutrition plan',
    'Mi plan nutricional',
    'Mein Ernährungsplan',
    '我的营养计划',
    'خطتي الغذائية',
    'Il mio piano nutrizionale',
    'Meu plano nutricional',
  );
  String get pageProfile => _s(
    'Mon profil',
    'My profile',
    'Mi perfil',
    'Mein Profil',
    '我的资料',
    'ملفي الشخصي',
    'Il mio profilo',
    'Meu perfil',
  );
  String get pageJournal => _s(
    'Journal alimentaire',
    'Food journal',
    'Diario de comidas',
    'Ernährungstagebuch',
    '饮食日记',
    'يومية الطعام',
    'Diario alimentare',
    'Diário alimentar',
  );
  String get pageMealSummary => _s(
    'Résumé du repas',
    'Meal summary',
    'Resumen de comida',
    'Mahlzeitzusammenfassung',
    '餐食摘要',
    'ملخص الوجبة',
    'Riepilogo pasto',
    'Resumo da refeição',
  );
  String get pageSettings => _s(
    'Paramètres',
    'Settings',
    'Configuración',
    'Einstellungen',
    '设置',
    'الإعدادات',
    'Impostazioni',
    'Configurações',
  );

  // ── Dashboard ──────────────────────────────────────────────────────────────

  String get hello =>
      _s('Bonjour', 'Hello', 'Hola', 'Hallo', '你好', 'مرحباً', 'Ciao', 'Olá');
  String get todaySummary => _s(
    'Bilan du jour',
    "Today's summary",
    'Resumen del día',
    'Tageszusammenfassung',
    '今日总结',
    'ملخص اليوم',
    'Riepilogo del giorno',
    'Resumo de hoje',
  );
  String get caloriesGoal => _s(
    'Objectif',
    'Goal',
    'Objetivo',
    'Ziel',
    '目标',
    'هدف',
    'Obiettivo',
    'Meta',
  );
  String get remaining => _s(
    'Restantes',
    'Remaining',
    'Restantes',
    'Verbleibend',
    '剩余',
    'المتبقي',
    'Rimanenti',
    'Restantes',
  );
  String get consumed => _s(
    'Consommées',
    'Consumed',
    'Consumidas',
    'Verbraucht',
    '已消耗',
    'المستهلكة',
    'Consumate',
    'Consumidas',
  );
  String get addFirstMeal => _s(
    'Ajoutez votre premier repas',
    'Add your first meal',
    'Añade tu primera comida',
    'Erste Mahlzeit hinzufügen',
    '添加第一餐',
    'أضف وجبتك الأولى',
    'Aggiungi il primo pasto',
    'Adicione sua primeira refeição',
  );
  String get noMealYet => _s(
    'Aucun repas enregistré aujourd\'hui',
    'No meals logged today',
    'Sin comidas hoy',
    'Heute keine Mahlzeiten',
    '今天还没有记录',
    'لا وجبات اليوم',
    'Nessun pasto oggi',
    'Nenhuma refeição hoje',
  );
  String get quickActions => _s(
    'Actions rapides',
    'Quick actions',
    'Acciones rápidas',
    'Schnelle Aktionen',
    '快速操作',
    'إجراءات سريعة',
    'Azioni rapide',
    'Ações rápidas',
  );
  String get quickActionsSubtitle => _s(
    'Ajoutez rapidement un repas, consultez votre plan ou notez votre journal.',
    'Quickly add a meal, view your plan, or track your journal.',
    'Añade una comida, consulta tu plan o registra tu diario.',
    'Füge schnell eine Mahlzeit hinzu, sieh dir deinen Plan an oder notiere dein Tagebuch.',
    '快速添加餐食，查看计划或记录日记。',
    'أضف وجبة بسرعة، عرض خطتك، أو سجل يومياتك.',
    'Aggiungi rapidamente un pasto, consulta il tuo piano o registra il diario.',
    'Adicione rapidamente uma refeição, veja seu plano ou registre seu diário.',
  );
  String get dailyProgress => _s(
    'Progression journalière',
    'Daily progress',
    'Progreso diario',
    'Tagesfortschritt',
    '每日进度',
    'التقدم اليومي',
    'Progresso giornaliero',
    'Progresso diário',
  );

  // ── Meal types ─────────────────────────────────────────────────────────────

  String get breakfast => _s(
    'Petit-déjeuner',
    'Breakfast',
    'Desayuno',
    'Frühstück',
    '早餐',
    'إفطار',
    'Colazione',
    'Café da manhã',
  );
  String get lunch => _s(
    'Déjeuner',
    'Lunch',
    'Almuerzo',
    'Mittagessen',
    '午餐',
    'غداء',
    'Pranzo',
    'Almoço',
  );
  String get dinner => _s(
    'Dîner',
    'Dinner',
    'Cena',
    'Abendessen',
    '晚餐',
    'عشاء',
    'Cena',
    'Jantar',
  );
  String get snack => _s(
    'Collation',
    'Snack',
    'Merienda',
    'Snack',
    '零食',
    'وجبة خفيفة',
    'Spuntino',
    'Lanche',
  );

  Map<String, String> get mealTypeLabels => {
    'breakfast': breakfast,
    'lunch': lunch,
    'dinner': dinner,
    'snack': snack,
  };

  // ── Macros ─────────────────────────────────────────────────────────────────

  String get proteins => _s(
    'Protéines',
    'Proteins',
    'Proteínas',
    'Proteine',
    '蛋白质',
    'بروتين',
    'Proteine',
    'Proteínas',
  );
  String get carbs => _s(
    'Glucides',
    'Carbs',
    'Carbohidratos',
    'Kohlenhydrate',
    '碳水化合物',
    'كربوهيدرات',
    'Carboidrati',
    'Carboidratos',
  );
  String get fats => _s(
    'Lipides',
    'Fats',
    'Grasas',
    'Fette',
    '脂肪',
    'دهون',
    'Grassi',
    'Gorduras',
  );
  String get calories => _s(
    'Calories',
    'Calories',
    'Calorías',
    'Kalorien',
    '卡路里',
    'سعرات',
    'Calorie',
    'Calorias',
  );
  String get per100g => _s(
    '/ 100 g',
    '/ 100 g',
    '/ 100 g',
    '/ 100 g',
    '/ 100g',
    '/ 100 جرام',
    '/ 100 g',
    '/ 100 g',
  );

  // ── Profile ────────────────────────────────────────────────────────────────

  String get physicalData => _s(
    'Données physiques',
    'Physical data',
    'Datos físicos',
    'Körperdaten',
    '体型数据',
    'بيانات جسمية',
    'Dati fisici',
    'Dados físicos',
  );
  String get dailyNeeds => _s(
    'Besoins journaliers',
    'Daily needs',
    'Necesidades diarias',
    'Tagesbedarf',
    '每日需求',
    'الاحتياجات اليومية',
    'Fabbisogno giornaliero',
    'Necessidades diárias',
  );
  String get dietRestrictions => _s(
    'Restrictions alimentaires',
    'Dietary restrictions',
    'Restricciones',
    'Ernährungseinschränkungen',
    '饮食限制',
    'قيود غذائية',
    'Restrizioni alimentari',
    'Restrições alimentares',
  );
  String get editProfile => _s(
    'Modifier mon profil',
    'Edit profile',
    'Editar perfil',
    'Profil bearbeiten',
    '编辑资料',
    'تعديل الملف',
    'Modifica profilo',
    'Editar perfil',
  );
  String get language => _s(
    'Langue',
    'Language',
    'Idioma',
    'Sprache',
    '语言',
    'اللغة',
    'Lingua',
    'Idioma',
  );
  String get changeLanguage => _s(
    'Changer de langue',
    'Change language',
    'Cambiar idioma',
    'Sprache wechseln',
    '更改语言',
    'تغيير اللغة',
    'Cambia lingua',
    'Mudar idioma',
  );
  String get logoutConfirm => _s(
    'Se déconnecter ?',
    'Log out?',
    '¿Cerrar sesión?',
    'Abmelden?',
    '确认退出？',
    'تسجيل الخروج؟',
    'Disconnettersi?',
    'Sair?',
  );
  String get logoutBody => _s(
    'Vous devrez vous reconnecter pour accéder à votre compte.',
    'You will need to log in again to access your account.',
    'Tendrás que iniciar sesión de nuevo.',
    'Sie müssen sich erneut anmelden.',
    '您需要重新登录才能访问您的账户。',
    'ستحتاج إلى تسجيل الدخول مرة أخرى.',
    'Dovrai accedere di nuovo al tuo account.',
    'Você precisará fazer login novamente.',
  );
  String get ageLabel =>
      _s('Âge', 'Age', 'Edad', 'Alter', '年龄', 'العمر', 'Età', 'Idade');
  String get weightLabel =>
      _s('Poids', 'Weight', 'Peso', 'Gewicht', '体重', 'وزن', 'Peso', 'Peso');
  String get heightLabel => _s(
    'Taille',
    'Height',
    'Altura',
    'Größe',
    '身高',
    'الطول',
    'Altezza',
    'Altura',
  );
  String get activityLabel => _s(
    'Activité',
    'Activity',
    'Actividad',
    'Aktivität',
    '活动',
    'النشاط',
    'Attività',
    'Atividade',
  );
  String get sexLabel => _s(
    'Sexe',
    'Gender',
    'Género',
    'Geschlecht',
    '性别',
    'الجنس',
    'Sesso',
    'Sexo',
  );
  String get male =>
      _s('Homme', 'Male', 'Hombre', 'Mann', '男', 'ذكر', 'Uomo', 'Homem');
  String get female =>
      _s('Femme', 'Female', 'Mujer', 'Frau', '女', 'أنثى', 'Donna', 'Mulher');

  // ── Goals ──────────────────────────────────────────────────────────────────

  String get goalWeightLoss => _s(
    'Perte de poids',
    'Weight loss',
    'Pérdida de peso',
    'Gewichtsverlust',
    '减重',
    'خسارة الوزن',
    'Perdita di peso',
    'Perda de peso',
  );
  String get goalMaintenance => _s(
    'Maintien du poids',
    'Weight maintenance',
    'Mantenimiento de peso',
    'Gewicht halten',
    '保持体重',
    'الحفاظ على الوزن',
    'Mantenimento del peso',
    'Manutenção do peso',
  );
  String get goalMuscleGain => _s(
    'Prise de masse',
    'Muscle gain',
    'Ganancia muscular',
    'Muskelaufbau',
    '增肌',
    'بناء العضلات',
    'Guadagno muscolare',
    'Ganho muscular',
  );
  String get goalRebalancing => _s(
    'Rééquilibrage',
    'Rebalancing',
    'Reequilibrio',
    'Neuausrichtung',
    '饮食平衡',
    'إعادة التوازن',
    'Riequilibrio',
    'Reequilíbrio',
  );

  Map<String, String> get goalLabels => {
    'weight_loss': goalWeightLoss,
    'maintenance': goalMaintenance,
    'muscle_gain': goalMuscleGain,
    'rebalancing': goalRebalancing,
  };

  Map<String, String> get sexLabels => {'male': male, 'female': female};

  // ── Activity levels ────────────────────────────────────────────────────────

  String get activitySedentary => _s(
    'Sédentaire',
    'Sedentary',
    'Sedentario',
    'Sitzend',
    '久坐',
    'مستقر',
    'Sedentario',
    'Sedentário',
  );
  String get activityLight => _s(
    'Légèrement actif',
    'Lightly active',
    'Ligeramente activo',
    'Leicht aktiv',
    '轻度活动',
    'خفيف النشاط',
    'Leggermente attivo',
    'Levemente ativo',
  );
  String get activityModerate => _s(
    'Modérément actif',
    'Moderately active',
    'Moderadamente activo',
    'Mäßig aktiv',
    '中度活动',
    'متوسط النشاط',
    'Moderatamente attivo',
    'Moderadamente ativo',
  );
  String get activityActive =>
      _s('Actif', 'Active', 'Activo', 'Aktiv', '活跃', 'نشيط', 'Attivo', 'Ativo');
  String get activityVeryActive => _s(
    'Très actif',
    'Very active',
    'Muy activo',
    'Sehr aktiv',
    '非常活跃',
    'نشيط جداً',
    'Molto attivo',
    'Muito ativo',
  );

  Map<String, String> get activityLabels => {
    'sedentary': activitySedentary,
    'light': activityLight,
    'moderate': activityModerate,
    'active': activityActive,
    'very_active': activityVeryActive,
  };

  // ── Meal plan page ─────────────────────────────────────────────────────────

  String get mealSuggestions => _s(
    'Repas suggérés',
    'Suggested meals',
    'Comidas sugeridas',
    'Vorgeschlagene Mahlzeiten',
    '建议餐食',
    'وجبات مقترحة',
    'Pasti suggeriti',
    'Refeições sugeridas',
  );
  String get availableFoods => _s(
    'Aliments disponibles',
    'Available foods',
    'Alimentos disponibles',
    'Verfügbare Lebensmittel',
    '可用食物',
    'الأطعمة المتاحة',
    'Alimenti disponibili',
    'Alimentos disponíveis',
  );
  String get recommended => _s(
    'Recommandé',
    'Recommended',
    'Recomendado',
    'Empfohlen',
    '推荐',
    'موصى به',
    'Consigliato',
    'Recomendado',
  );
  String get mealReminders => _s(
    'Rappels de repas',
    'Meal reminders',
    'Recordatorios',
    'Mahlzeitenerinnerungen',
    '用餐提醒',
    'تذكيرات الوجبات',
    'Promemoria pasti',
    'Lembretes de refeição',
  );
  String get tip => _s(
    'Conseil',
    'Tip',
    'Consejo',
    'Tipp',
    '建议',
    'نصيحة',
    'Consiglio',
    'Dica',
  );

  // ── Search / food ──────────────────────────────────────────────────────────

  String get searchHint => _s(
    'Rechercher : ndolé, tilapia, plantain…',
    'Search: ndolé, tilapia, plantain…',
    'Buscar: ndolé, tilapia, plátano…',
    'Suchen: ndolé, tilapia, plantain…',
    '搜索：ndolé、tilapia…',
    'ابحث: ndolé, tilapia…',
    'Cerca: ndolé, tilapia, platano…',
    'Pesquisar: ndolé, tilapia, banana…',
  );
  String get noFoodFound => _s(
    'Aucun aliment trouvé',
    'No food found',
    'Ningún alimento',
    'Kein Lebensmittel gefunden',
    '未找到食物',
    'لم يُعثر على طعام',
    'Nessun alimento trovato',
    'Nenhum alimento encontrado',
  );
  String get myMeal => _s(
    'Mon repas',
    'My meal',
    'Mi comida',
    'Meine Mahlzeit',
    '我的餐食',
    'وجبتي',
    'Il mio pasto',
    'Minha refeição',
  );
  String get foods => _s(
    'Aliments',
    'Foods',
    'Alimentos',
    'Lebensmittel',
    '食物',
    'الأطعمة',
    'Alimenti',
    'Alimentos',
  );
  String get all =>
      _s('Tous', 'All', 'Todos', 'Alle', '全部', 'الكل', 'Tutti', 'Todos');
  String get addAtLeastOne => _s(
    'Ajoutez au moins un aliment',
    'Add at least one food',
    'Añade al menos un alimento',
    'Füge mindestens ein Lebensmittel hinzu',
    '请添加至少一种食物',
    'أضف طعاماً واحداً على الأقل',
    'Aggiungi almeno un alimento',
    'Adicione pelo menos um alimento',
  );
  String get saveError => _s(
    "Erreur lors de l'enregistrement",
    'Error while saving',
    'Error al guardar',
    'Fehler beim Speichern',
    '保存时出错',
    'خطأ أثناء الحفظ',
    'Errore durante il salvataggio',
    'Erro ao salvar',
  );

  String get addCustomFood => _s(
    'Ajouter mon repas',
    'Add this food',
    'Añadir este alimento',
    'Dieses Lebensmittel hinzufügen',
    '添加此食物',
    'أضف هذا الطعام',
    'Aggiungi questo alimento',
    'Adicionar este alimento',
  );
  String get newCustomFoodTitle => _s(
    'Nouvel aliment',
    'New food',
    'Nuevo alimento',
    'Neues Lebensmittel',
    '新食物',
    'طعام جديد',
    'Nuovo alimento',
    'Novo alimento',
  );
  String get categoryLabel => _s(
    'Catégorie',
    'Category',
    'Categoría',
    'Kategorie',
    '类别',
    'الفئة',
    'Categoria',
    'Categoria',
  );
  String get per100gHint => _s(
    'Valeurs pour 100 g',
    'Values per 100 g',
    'Valores por 100 g',
    'Werte pro 100 g',
    '每100克的数值',
    'القيم لكل 100 غ',
    'Valori per 100 g',
    'Valores por 100 g',
  );
  String get descriptionOptional => _s(
    'Description (optionnel)',
    'Description (optional)',
    'Descripción (opcional)',
    'Beschreibung (optional)',
    '描述（可选）',
    'الوصف (اختياري)',
    'Descrizione (opzionale)',
    'Descrição (opcional)',
  );
  String get fieldRequired => _s(
    'Champ requis',
    'Required field',
    'Campo obligatorio',
    'Pflichtfeld',
    '必填项',
    'حقل مطلوب',
    'Campo obbligatorio',
    'Campo obrigatório',
  );
  String get customFoodSaved => _s(
    'Aliment ajouté avec succès',
    'Food added successfully',
    'Alimento añadido con éxito',
    'Lebensmittel erfolgreich hinzugefügt',
    '食物已成功添加',
    'تمت إضافة الطعام بنجاح',
    'Alimento aggiunto con successo',
    'Alimento adicionado com sucesso',
  );
  String get custom => _s(
    'Personnalisé',
    'Custom',
    'Personalizado',
    'Eigene',
    '自定义',
    'مخصص',
    'Personalizzato',
    'Personalizado',
  );
  String get addIngredient => _s(
    'Ajouter un ingrédient',
    'Add an ingredient',
    'Añadir un ingrediente',
    'Zutat hinzufügen',
    '添加成分',
    'أضف مكوناً',
    'Aggiungi un ingrediente',
    'Adicionar ingrediente',
  );
  String get yieldLabel => _s(
    'Quantité totale de la recette',
    'Total recipe yield',
    'Rendimiento total de la receta',
    'Gesamtertrag des Rezepts',
    '食谱总量',
    'الكمية الإجمالية للوصفة',
    'Resa totale della ricetta',
    'Rendimento total da receita',
  );
  String get ingredientModeHint => _s(
    'Macros calculées automatiquement',
    'Macros computed automatically',
    'Macros calculados automáticamente',
    'Makros werden automatisch berechnet',
    '宏量自动计算',
    'يتم احتساب المغذيات تلقائياً',
    'Macronutrienti calcolati automaticamente',
    'Macros calculados automaticamente',
  );
  String get manualModeHint => _s(
    'Entrez les ingrédients pour détecter les macros',
    'Add ingredients to detect macros automatically',
    'Añade ingredientes para detectar macros',
    'Zutaten hinzufügen um Makros zu berechnen',
    '添加成分自动检测宏量',
    'أضف المكونات لاكتشاف المغذيات',
    'Aggiungi ingredienti per rilevare i macro',
    'Adicione ingredientes para detectar macros',
  );
  String get useIngredients => _s(
    'Utiliser les ingrédients',
    'Use ingredients',
    'Usar ingredientes',
    'Zutaten verwenden',
    '使用成分',
    'استخدام المكونات',
    'Usa ingredienti',
    'Usar ingredientes',
  );
  String get enterManually => _s(
    'Saisie manuelle',
    'Enter manually',
    'Ingreso manual',
    'Manuell eingeben',
    '手动输入',
    'إدخال يدوي',
    'Inserimento manuale',
    'Entrada manual',
  );
  String get noIngredientsYet => _s(
    'Aucun ingrédient ajouté — les macros seront calculées automatiquement',
    'No ingredients yet — macros will be computed automatically',
    'Sin ingredientes — los macros se calcularán automáticamente',
    'Noch keine Zutaten — Makros werden automatisch berechnet',
    '暂无成分 — 宏量将自动计算',
    'لا توجد مكونات بعد — ستُحسب المغذيات تلقائياً',
    'Nessun ingrediente — i macro verranno calcolati automaticamente',
    'Sem ingredientes — macros serão calculados automaticamente',
  );
  String get searchOnline => _s(
    'Rechercher en ligne',
    'Search online',
    'Buscar en línea',
    'Online suchen',
    '在线搜索',
    'البحث على الإنترنت',
    'Cerca online',
    'Pesquisar online',
  );
  String get onlineResults => _s(
    'Résultats en ligne (Open Food Facts)',
    'Online results (Open Food Facts)',
    'Resultados en línea (Open Food Facts)',
    'Online-Ergebnisse (Open Food Facts)',
    '在线结果（Open Food Facts）',
    'نتائج من الإنترنت (Open Food Facts)',
    'Risultati online (Open Food Facts)',
    'Resultados online (Open Food Facts)',
  );
  String get lookingUp => _s(
    'Recherche des données nutritionnelles…',
    'Looking up nutritional data…',
    'Buscando datos nutricionales…',
    'Nährwerte werden gesucht…',
    '正在查找营养数据…',
    'البحث عن القيم الغذائية…',
    'Ricerca dati nutrizionali…',
    'Procurando dados nutricionais…',
  );
  String get notFoundAnywhere => _s(
    'Introuvable dans toutes les bases disponibles.\nVeuillez saisir les valeurs manuellement.',
    'Not found in any available database.\nPlease enter the values manually.',
    'No encontrado en ninguna base de datos.\nIngrese los valores manualmente.',
    'In keiner Datenbank gefunden.\nBitte Werte manuell eingeben.',
    '在所有可用数据库中均未找到。\n请手动输入数值。',
    'غير موجود في أي قاعدة بيانات متاحة.\nيرجى إدخال القيم يدوياً.',
    'Non trovato in nessun database disponibile.\nInserire i valori manualmente.',
    'Não encontrado em nenhuma base de dados.\nInsira os valores manualmente.',
  );
  String get addAtLeastOneIngredient => _s(
    'Ajoutez au moins un ingrédient',
    'Add at least one ingredient',
    'Añade al menos un ingrediente',
    'Mindestens eine Zutat hinzufügen',
    '请至少添加一种成分',
    'أضف مكوناً واحداً على الأقل',
    'Aggiungi almeno un ingrediente',
    'Adicione pelo menos um ingrediente',
  );

  // ── Notification permission banners ───────────────────────────────────────

  String get allow => _s(
    'Autoriser',
    'Allow',
    'Permitir',
    'Erlauben',
    '允许',
    'السماح',
    'Consenti',
    'Permitir',
  );
  String get delete => _s(
    'Supprimer',
    'Delete',
    'Eliminar',
    'Löschen',
    '删除',
    'حذف',
    'Elimina',
    'Excluir',
  );
  String get deleteMealQ => _s(
    'Supprimer ce repas ?',
    'Delete this meal?',
    '¿Eliminar esta comida?',
    'Mahlzeit löschen?',
    '删除此餐？',
    'حذف هذه الوجبة؟',
    'Eliminare questo pasto?',
    'Excluir esta refeição?',
  );
  String get irreversible => _s(
    'Cette action est irréversible.',
    'This action cannot be undone.',
    'Esta acción es irreversible.',
    'Diese Aktion ist nicht rückgängig zu machen.',
    '此操作无法撤销。',
    'لا يمكن التراجع عن هذا الإجراء.',
    'Questa azione è irreversibile.',
    'Esta ação é irreversível.',
  );
  String get disable => _s(
    'Désactiver',
    'Disable',
    'Deshabilitar',
    'Deaktivieren',
    '停用',
    'تعطيل',
    'Disabilita',
    'Desativar',
  );
  String get years => _s('ans', 'yr', 'años', 'J.', '岁', 'سنة', 'anni', 'anos');
  String get notifActivationError => _s(
    "Impossible d'activer les notifications",
    'Cannot enable notifications',
    'No se pueden activar las notificaciones',
    'Benachrichtigungen können nicht aktiviert werden',
    '无法启用通知',
    'تعذّر تفعيل الإشعارات',
    'Impossibile attivare le notifiche',
    'Não foi possível ativar as notificações',
  );
  String get exactAlarmWarn => _s(
    "Les alarmes précises ne sont pas autorisées. Les notifications pourraient arriver en retard.",
    'Precise alarms are not allowed. Notifications may be delayed.',
    'Las alarmas precisas no están permitidas. Las notificaciones podrían llegar tarde.',
    'Präzise Alarme sind nicht erlaubt. Benachrichtigungen könnten verspätet sein.',
    '精确闹钟不被允许，通知可能会延迟到达。',
    'التنبيهات الدقيقة غير مسموح بها. قد تصل الإشعارات متأخرة.',
    'Gli allarmi precisi non sono consentiti. Le notifiche potrebbero arrivare in ritardo.',
    'Alarmes precisos não são permitidos. As notificações podem chegar atrasadas.',
  );
  String get batteryWarn => _s(
    "L'optimisation batterie peut bloquer les notifications quand l'écran est éteint.",
    'Battery optimization may block notifications when the screen is off.',
    'La optimización de batería puede bloquear las notificaciones con pantalla apagada.',
    'Akkuoptimierung kann Benachrichtigungen bei ausgeschaltetem Bildschirm blockieren.',
    '电池优化可能会在屏幕关闭时屏蔽通知。',
    'توفير البطارية قد يحجب الإشعارات عند إيقاف الشاشة.',
    "L'ottimizzazione della batteria può bloccare le notifiche quando lo schermo è spento.",
    'A otimização de bateria pode bloquear notificações com a tela desligada.',
  );

  // ── Notifications ──────────────────────────────────────────────────────────

  String get notifInfo => _s(
    'Rappel 15 min avant chaque repas • vérification 30 min après • 3 conseils nutritionnels par jour (8h, 14h, 20h). Fonctionne même application fermée.',
    'Reminder 15 min before each meal • check-in 30 min after • 3 nutritional tips per day (8am, 2pm, 8pm). Works even when the app is closed.',
    'Recordatorio 15 min antes • verificación 30 min después • 3 consejos nutricionales al día. Funciona con la app cerrada.',
    'Erinnerung 15 min vorher • Check-in danach • 3 Ernährungstipps täglich. Funktioniert auch bei geschlossener App.',
    '餐前15分钟提醒 • 餐后检查 • 每天3条营养建议。即使关闭应用也有效。',
    'تذكير 15 دقيقة قبل الوجبة • متابعة بعدها • 3 نصائح غذائية يومياً. تعمل حتى مع إغلاق التطبيق.',
    'Promemoria 15 min prima • check-in dopo • 3 consigli nutrizionali al giorno. Funziona anche con l\'app chiusa.',
    'Lembrete 15 min antes • verificação depois • 3 dicas nutricionais por dia. Funciona mesmo com o app fechado.',
  );
  String get notifSubtitle => _s(
    'Repas + conseils nutritionnels — app fermée OK',
    'Meals + nutritional tips — works when app is closed',
    'Comidas + consejos — funciona con app cerrada',
    'Mahlzeiten + Tipps — funktioniert bei geschlossener App',
    '餐饮提醒 + 营养建议 — 关闭应用也有效',
    'وجبات + نصائح — تعمل مع إغلاق التطبيق',
    'Pasti + consigli — funziona con app chiusa',
    'Refeições + dicas — funciona com app fechado',
  );
  String get notifBackgroundWarn => _s(
    'Pour recevoir les notifications app fermée, autorisez l\'activité en arrière-plan : Paramètres → Applications → NutriTrack → Batterie → Sans restriction.',
    'To receive notifications when the app is closed, allow background activity: Settings → Apps → NutriTrack → Battery → Unrestricted.',
    'Para recibir notificaciones con la app cerrada, permite la actividad en segundo plano: Ajustes → Apps → NutriTrack → Batería → Sin restricciones.',
    'Für Hintergrund-Benachrichtigungen: Einstellungen → Apps → NutriTrack → Akku → Nicht eingeschränkt.',
    '要在关闭应用时收到通知，请允许后台活动：设置 → 应用 → NutriTrack → 电池 → 无限制。',
    'لاستقبال الإشعارات مع إغلاق التطبيق، اسمح بالنشاط في الخلفية: الإعدادات ← التطبيقات ← NutriTrack ← البطارية ← بلا قيود.',
    'Per ricevere notifiche con l\'app chiusa: Impostazioni → App → NutriTrack → Batteria → Senza restrizioni.',
    'Para receber notificações com o app fechado: Configurações → Apps → NutriTrack → Bateria → Sem restrições.',
  );
  String get notifDisabled => _s(
    'Activez pour être notifié à chaque repas',
    'Enable to get notified at each meal',
    'Activa para recibir notificaciones',
    'Aktivieren für Benachrichtigungen',
    '激活以在每顿饭时收到通知',
    'فعّل للحصول على إشعارات الوجبات',
    'Attiva per ricevere notifiche ai pasti',
    'Ative para ser notificado em cada refeição',
  );
  String get notifAllGood => _s(
    'Tout est configuré. Les notifications arriveront même téléphone verrouillé ou sans connexion.',
    'All set! Notifications will arrive even when the phone is locked or offline.',
    'Todo listo. Las notificaciones llegarán incluso con el teléfono bloqueado.',
    'Alles bereit. Benachrichtigungen kommen auch bei gesperrtem Bildschirm.',
    '一切就绪！即使手机锁屏或无网络，通知也会到达。',
    'تم الإعداد! ستصل الإشعارات حتى عند قفل الهاتف أو انقطاع الإنترنت.',
    'Tutto pronto! Le notifiche arriveranno anche con il telefono bloccato.',
    'Tudo pronto! As notificações chegarão mesmo com o telefone bloqueado ou offline.',
  );

  // ── Language selection page ────────────────────────────────────────────────

  String get chooseLang => _s(
    'Choisissez votre langue',
    'Choose your language',
    'Elige tu idioma',
    'Wähle deine Sprache',
    '选择您的语言',
    'اختر لغتك',
    'Scegli la tua lingua',
    'Escolha seu idioma',
  );
  String get startBtn => _s(
    'Commencer',
    'Get Started',
    'Empezar',
    'Loslegen',
    '开始',
    'ابدأ',
    'Inizia',
    'Começar',
  );

  // ── Meal summary page ──────────────────────────────────────────────────────

  String get backToDashboard => _s(
    'Retour au tableau de bord',
    'Back to dashboard',
    'Volver al panel',
    'Zurück zum Dashboard',
    '返回主页',
    'العودة للوحة التحكم',
    'Torna alla dashboard',
    'Voltar ao painel',
  );
  String get addAnotherMeal => _s(
    'Ajouter un autre repas',
    'Add another meal',
    'Añadir otra comida',
    'Weitere Mahlzeit hinzufügen',
    '再添加一餐',
    'إضافة وجبة أخرى',
    'Aggiungi un altro pasto',
    'Adicionar outra refeição',
  );
  String get mealNotFound => _s(
    'Repas introuvable',
    'Meal not found',
    'Comida no encontrada',
    'Mahlzeit nicht gefunden',
    '未找到餐食',
    'الوجبة غير موجودة',
    'Pasto non trovato',
    'Refeição não encontrada',
  );

  // ── Journal ────────────────────────────────────────────────────────────────

  String get noEntriesYet => _s(
    'Aucune entrée pour cette date',
    'No entries for this date',
    'Sin entradas para esta fecha',
    'Keine Einträge für dieses Datum',
    '此日期没有记录',
    'لا إدخالات لهذا التاريخ',
    'Nessuna voce per questa data',
    'Nenhuma entrada para esta data',
  );
  String get foodsConsumed => _s(
    'Aliments consommés',
    'Foods consumed',
    'Alimentos consumidos',
    'Konsumierte Lebensmittel',
    '消耗的食物',
    'الأطعمة المستهلكة',
    'Alimenti consumati',
    'Alimentos consumidos',
  );
  String get last7Days => _s(
    '7 derniers jours',
    'Last 7 days',
    'Últimos 7 días',
    'Letzte 7 Tage',
    '近7天',
    'آخر 7 أيام',
    'Ultimi 7 giorni',
    'Últimos 7 dias',
  );
  String get history30 => _s(
    'Historique 30j',
    '30-day history',
    'Historial 30 días',
    'Verlauf 30 Tage',
    '30天历史',
    'سجل 30 يوماً',
    'Storico 30 giorni',
    'Histórico 30 dias',
  );
  String get dailyCalorieChart => _s(
    'Apport calorique quotidien',
    'Daily calorie intake',
    'Ingesta calórica diaria',
    'Tägliche Kalorienaufnahme',
    '每日热量摄入',
    'الاستهلاك اليومي',
    'Apporto calorico giornaliero',
    'Ingestão calórica diária',
  );
  String get noData => _s(
    'Aucune donnée',
    'No data',
    'Sin datos',
    'Keine Daten',
    '暂无数据',
    'لا بيانات',
    'Nessun dato',
    'Sem dados',
  );
  String get activeDays => _s(
    'Jours actifs',
    'Active days',
    'Días activos',
    'Aktive Tage',
    '活跃天数',
    'الأيام النشطة',
    'Giorni attivi',
    'Dias ativos',
  );
  String get avgCalPerDay => _s(
    'Moy. kcal/jour',
    'Avg kcal/day',
    'Media kcal/día',
    'Ø kcal/Tag',
    '均值kcal/天',
    'متوسط سعرات/يوم',
    'Media kcal/giorno',
    'Média kcal/dia',
  );
  String get adherence => _s(
    'Adhérence',
    'Adherence',
    'Adherencia',
    'Einhaltung',
    '达标率',
    'الالتزام',
    'Aderenza',
    'Adesão',
  );
  String get mealsCount => _s(
    'repas',
    'meals',
    'comidas',
    'Mahlzeiten',
    '餐',
    'وجبات',
    'pasti',
    'refeições',
  );
  String get noMealsHistory => _s(
    'Aucun repas enregistré\nces 30 derniers jours',
    'No meals logged\nin the last 30 days',
    'Sin comidas en\nlos últimos 30 días',
    'Keine Mahlzeiten\nin den letzten 30 Tagen',
    '近30天\n无饮食记录',
    'لا وجبات\nفي الـ30 يوماً الماضية',
    'Nessun pasto\nnei 30 giorni scorsi',
    'Nenhuma refeição\nnos últimos 30 dias',
  );
  String get goalChart => _s(
    'Objectif',
    'Goal',
    'Objetivo',
    'Ziel',
    '目标',
    'الهدف',
    'Obiettivo',
    'Meta',
  );

  // ── Auth ───────────────────────────────────────────────────────────────────

  String get signIn => _s(
    'Se connecter',
    'Sign in',
    'Iniciar sesión',
    'Anmelden',
    '登录',
    'تسجيل الدخول',
    'Accedi',
    'Entrar',
  );
  String get signUp => _s(
    "S'inscrire",
    'Sign up',
    'Registrarse',
    'Registrieren',
    '注册',
    'إنشاء حساب',
    'Registrati',
    'Cadastrar',
  );
  String get email => _s(
    'E-mail',
    'Email',
    'Correo',
    'E-Mail',
    '邮箱',
    'البريد',
    'Email',
    'E-mail',
  );
  String get password => _s(
    'Mot de passe',
    'Password',
    'Contraseña',
    'Passwort',
    '密码',
    'كلمة المرور',
    'Password',
    'Senha',
  );
  String get name =>
      _s('Nom', 'Name', 'Nombre', 'Name', '姓名', 'الاسم', 'Nome', 'Nome');
}

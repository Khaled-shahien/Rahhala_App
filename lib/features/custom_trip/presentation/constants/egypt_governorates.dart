/// The places a trip inside Egypt can be planned for. The planner knows them
/// by their English names; the Arabic ones are only shown.
const Map<String, String> egyptGovernorates = {
  'Cairo': 'القاهرة',
  'Alexandria': 'الإسكندرية',
  'Giza': 'الجيزة',
  'Luxor': 'الأقصر',
  'Aswan': 'أسوان',
  'Hurghada': 'الغردقة',
  'Sharm El-Sheikh': 'شرم الشيخ',
  'Dahab': 'دهب',
  'Marsa Alam': 'مرسى علم',
  'Port Said': 'بورسعيد',
  'Suez': 'السويس',
  'Ismailia': 'الإسماعيلية',
  'Mansoura': 'المنصورة',
  'Tanta': 'طنطا',
  'Zagazig': 'الزقازيق',
  'Damietta': 'دمياط',
  'Faiyum': 'الفيوم',
  'Beni Suef': 'بني سويف',
  'Minya': 'المنيا',
  'Asyut': 'أسيوط',
  'Sohag': 'سوهاج',
  'Qena': 'قنا',
  'Matrouh': 'مطروح',
  'North Sinai': 'شمال سيناء',
  'South Sinai': 'جنوب سيناء',
  'New Valley': 'الوادي الجديد',
  'Red Sea': 'البحر الأحمر',
  'Kafr El-Sheikh': 'كفر الشيخ',
  'Gharbia': 'الغربية',
  'Menoufia': 'المنوفية',
  'Qalyubia': 'القليوبية',
  'Sharqia': 'الشرقية',
  'Beheira': 'البحيرة',
};

/// The name of a place of [egyptGovernorates] in the language of the app.
String governorateName(String name, {required bool isArabic}) =>
    isArabic ? egyptGovernorates[name] ?? name : name;

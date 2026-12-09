import '../models/app_models.dart';

/// بيانات تجريبية جاهزة للتعديل ببيانات مدرسين ومذكرات مكتبة مترو الحقيقية
class SampleData {
  static const List<String> grades = [
    'الكل',
    'الصف الثالث الثانوي',
    'الصف الثاني الثانوي',
    'الصف الأول الثانوي',
  ];

  static const List<String> subjects = [
    'الكل',
    'الفيزياء',
    'الكيمياء',
    'الرياضيات',
    'اللغة العربية',
    'اللغة الإنجليزية',
    'الأحياء',
  ];

  static const List<Teacher> teachers = [
    Teacher(
      id: 't1',
      name: 'أ/ أحمد محمود (نموذج)',
      subject: 'الفيزياء',
      grade: 'الصف الثالث الثانوي',
      schedule: 'السبت والثلاثاء — 4:00 م',
      center: 'سنتر النور — قاعة 2',
      whatsappNumber: '201015055912',
    ),
    Teacher(
      id: 't2',
      name: 'أ/ سارة عبد الله (نموذج)',
      subject: 'الكيمياء',
      grade: 'الصف الثالث الثانوي',
      schedule: 'الأحد والأربعاء — 5:30 م',
      center: 'سنتر المستقبل — قاعة 1',
      whatsappNumber: '201015055912',
    ),
    Teacher(
      id: 't3',
      name: 'أ/ محمد طارق (نموذج)',
      subject: 'الرياضيات',
      grade: 'الصف الثاني الثانوي',
      schedule: 'الإثنين والخميس — 3:00 م',
      center: 'سنتر التفوق — قاعة 3',
      whatsappNumber: '201015055912',
    ),
    Teacher(
      id: 't4',
      name: 'أ/ منى حسن (نموذج)',
      subject: 'اللغة الإنجليزية',
      grade: 'الصف الأول الثانوي',
      schedule: 'السبت والإثنين — 6:00 م',
      center: 'سنتر النور — قاعة 1',
      whatsappNumber: '201015055912',
    ),
    Teacher(
      id: 't5',
      name: 'أ/ كريم السيد (نموذج)',
      subject: 'اللغة العربية',
      grade: 'الصف الثالث الثانوي',
      schedule: 'الثلاثاء والجمعة — 2:00 م',
      center: 'سنتر المستقبل — قاعة 4',
      whatsappNumber: '201015055912',
    ),
  ];

  static const List<StudyNote> notes = [
    StudyNote(
      id: 'n1',
      title: 'مذكرة الفيزياء الكهربائية — الباب الأول',
      subject: 'الفيزياء',
      grade: 'الصف الثالث الثانوي',
      teacherName: 'أ/ أحمد محمود (نموذج)',
      price: 65,
      stockCount: 24,
      description: 'شرح كامل للتيار الكهربي وقانون أوم وكيرشوف مع 180 سؤال تدريبي بنظام الامتحان الجديد.',
      pagesInfo: '96 صفحة — طباعة ليزر ملونة',
    ),
    StudyNote(
      id: 'n2',
      title: 'ملزمة الكيمياء العضوية الشاملة',
      subject: 'الكيمياء',
      grade: 'الصف الثالث الثانوي',
      teacherName: 'أ/ سارة عبد الله (نموذج)',
      price: 80,
      stockCount: 15,
      description: 'مخططات تفاعلات الكيمياء العضوية بالكامل + بنك أسئلة الوزارة ومراجعات ليلة الامتحان.',
      pagesInfo: '120 صفحة — غلاف سلك',
    ),
    StudyNote(
      id: 'n3',
      title: 'مذكرة التفاضل وحساب المثلثات — ترم أول',
      subject: 'الرياضيات',
      grade: 'الصف الثاني الثانوي',
      teacherName: 'أ/ محمد طارق (نموذج)',
      price: 55,
      stockCount: 30,
      description: 'شرح مبسط بالخطوات مع نماذج امتحانات محلولة وتدريبات متدرجة الصعوبة.',
      pagesInfo: '84 صفحة',
    ),
    StudyNote(
      id: 'n4',
      title: 'بنك أسئلة اللغة الإنجليزية والقواعد',
      subject: 'اللغة الإنجليزية',
      grade: 'الصف الأول الثانوي',
      teacherName: 'أ/ منى حسن (نموذج)',
      price: 45,
      stockCount: 18,
      description: 'أهم كلمات الوحدات، شرح القواعد، تدريبات الترجمة والمقالات المتوقعة.',
      pagesInfo: '72 صفحة',
    ),
    StudyNote(
      id: 'n5',
      title: 'مراجعة النحو والبلاغة — الدرجة النهائية',
      subject: 'اللغة العربية',
      grade: 'الصف الثالث الثانوي',
      teacherName: 'أ/ كريم السيد (نموذج)',
      price: 60,
      stockCount: 12,
      description: 'خرائط ذهنية لكل دروس النحو والبلاغة مع قطع متحررة محلولة.',
      pagesInfo: '90 صفحة',
    ),
    StudyNote(
      id: 'n6',
      title: 'مذكرة الفيزياء الحديثة — مراجعة مركزة',
      subject: 'الفيزياء',
      grade: 'الصف الثالث الثانوي',
      teacherName: 'أ/ أحمد محمود (نموذج)',
      price: 50,
      stockCount: 9,
      description: 'ملخص شامل لأهم قوانين ومسائل الفيزياء الحديثة والأطياف الذرية.',
      pagesInfo: '64 صفحة',
    ),
  ];
}

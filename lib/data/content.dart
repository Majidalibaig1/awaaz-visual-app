import 'package:material_ui/material_ui.dart';

import '../core/lang.dart';
import '../core/theme.dart';

/// One picture and one spoken sentence.
class GuideStep {
  const GuideStep(this.icon, this.say, {this.count = 1, this.badge, this.mark, this.spoonFill});

  final IconData icon;
  final Phrase say;

  /// How many times to draw [icon]: "six spoons" is shown as six spoons.
  final int count;

  /// Small text on the picture for amounts, such as "½".
  final String? badge;

  /// Draws a measuring spoon filled this much (0 to 1) instead of [icon].
  final double? spoonFill;

  /// Marks the picture as a do (true) or a don't (false).
  final bool? mark;
}

class Guide {
  const Guide(this.icon, this.title, this.steps);

  final IconData icon;
  final Phrase title;
  final List<GuideStep> steps;
}

class Topic {
  const Topic(this.id, this.icon, this.color, this.title, this.guides);

  final String id;
  final IconData icon;
  final Color color;
  final Phrase title;
  final List<Guide> guides;
}

class Helpline {
  const Helpline(this.icon, this.title, this.number, this.confirm);

  final IconData icon;
  final Phrase title;
  final String number;
  final Phrase confirm;
}

class QuizWord {
  const QuizWord(this.icon, this.word);

  final IconData icon;
  final Phrase word;
}

abstract final class Say {
  static const welcome = Phrase(
    'Welcome. Touch a picture to begin.',
    'خوش آمدید۔ شروع کرنے کے لیے کسی تصویر کو چھوئیں۔',
  );
  static const home = Phrase(
    'Touch a picture. The small speaker tells you its name.',
    'کسی تصویر کو چھوئیں۔ چھوٹا اسپیکر اس کا نام بتائے گا۔',
  );
  static const pickGuide = Phrase(
    'Touch the picture you want to learn about.',
    'جس کے بارے میں جاننا ہے، اس تصویر کو چھوئیں۔',
  );
  static const pickHelp = Phrase(
    'Who do you need? Touch the picture.',
    'آپ کو کس کی مدد چاہیے؟ تصویر کو چھوئیں۔',
  );
  static const wellDone = Phrase('Well done!', 'شاباش!');
  static const tryAgain = Phrase('Try again.', 'دوبارہ کوشش کریں۔');
  static const slowOn = Phrase('Slow voice', 'آہستہ آواز');
  static const slowOff = Phrase('Normal voice', 'عام آواز');
  static const noVoice = Phrase(
    'This device has no voice for this language.',
    'اس فون میں اردو آواز موجود نہیں ہے۔',
  );
  static const callFailed = Phrase('This device cannot make calls.', 'اس آلے سے کال نہیں ہو سکتی۔');
  static const listen = Phrase('Listen', 'سنیں');
  static const back = Phrase('Back', 'واپس');
  static const next = Phrase('Next', 'آگے');
  static const call = Phrase('Call', 'کال کریں');
  static const cancel = Phrase('Cancel', 'منسوخ');
}

const emergencyTitle = Phrase('Emergency', 'ہنگامی مدد');
const learnTitle = Phrase('Listen and find', 'سنیں اور ڈھونڈیں');

const helplines = [
  Helpline(
    Icons.medical_services,
    Phrase('Rescue and ambulance', 'ریسکیو اور ایمبولینس'),
    '1122',
    Phrase(
      'Calling rescue. Press green to call. Press red to stop.',
      'ریسکیو کو کال۔ کال کے لیے سبز بٹن دبائیں۔ روکنے کے لیے سرخ۔',
    ),
  ),
  Helpline(
    Icons.local_police,
    Phrase('Police', 'پولیس'),
    '15',
    Phrase(
      'Calling police. Press green to call. Press red to stop.',
      'پولیس کو کال۔ کال کے لیے سبز بٹن دبائیں۔ روکنے کے لیے سرخ۔',
    ),
  ),
  Helpline(
    Icons.airport_shuttle,
    Phrase('Edhi ambulance', 'ایدھی ایمبولینس'),
    '115',
    Phrase(
      'Calling Edhi. Press green to call. Press red to stop.',
      'ایدھی کو کال۔ کال کے لیے سبز بٹن دبائیں۔ روکنے کے لیے سرخ۔',
    ),
  ),
];

const topics = [
  Topic('health', Icons.favorite, Palette.health, Phrase('Health', 'صحت'), [
    // Amounts follow the WHO home recipe for oral rehydration.
    Guide(Icons.local_drink, Phrase('Drink for diarrhoea', 'دست کے لیے نمکول'), [
      GuideStep(
        Icons.water_drop,
        Phrase(
          'Take one litre of clean, boiled and cooled water.',
          'ایک لیٹر صاف پانی لیں، جو اُبال کر ٹھنڈا کیا ہو۔',
        ),
        badge: '1 L',
      ),
      GuideStep(
        Icons.soup_kitchen,
        Phrase('Add six level small spoons of sugar.', 'چینی کے چھ چھوٹے ہموار چمچ ڈالیں۔'),
        count: 6,
        spoonFill: 1,
      ),
      GuideStep(
        Icons.soup_kitchen,
        Phrase(
          'Add half a level small spoon of salt. Not more.',
          'نمک کا آدھا چھوٹا ہموار چمچ ڈالیں۔ زیادہ نہیں۔',
        ),
        badge: '½',
        spoonFill: 0.5,
      ),
      GuideStep(
        Icons.cyclone,
        Phrase('Stir until it all disappears.', 'اچھی طرح ہلائیں تاکہ سب حل ہو جائے۔'),
      ),
      GuideStep(
        Icons.local_drink,
        Phrase('Drink small sips, many times.', 'تھوڑا تھوڑا کر کے بار بار پئیں۔'),
        count: 3,
      ),
      GuideStep(
        Icons.local_hospital,
        Phrase(
          'If there is blood, or a child is very weak, go to a doctor now.',
          'اگر خون آئے یا بچہ بہت کمزور ہو تو فوراً ڈاکٹر کے پاس جائیں۔',
        ),
      ),
    ]),
    Guide(Icons.wash, Phrase('Wash hands', 'ہاتھ دھونا'), [
      GuideStep(
        Icons.water_drop,
        Phrase('Wet your hands with clean water.', 'صاف پانی سے ہاتھ گیلے کریں۔'),
      ),
      GuideStep(Icons.soap, Phrase('Put soap on your hands.', 'ہاتھوں پر صابن لگائیں۔')),
      GuideStep(
        Icons.timer,
        Phrase(
          'Rub for twenty seconds, also between the fingers.',
          'بیس سیکنڈ تک ملیں، انگلیوں کے بیچ بھی۔',
        ),
        badge: '20',
      ),
      GuideStep(Icons.wash, Phrase('Wash off the soap with water.', 'پانی سے صابن دھو لیں۔')),
      GuideStep(Icons.dry_cleaning, Phrase('Dry with a clean cloth.', 'صاف کپڑے سے خشک کریں۔')),
    ]),
    Guide(Icons.medication, Phrase('Take medicine', 'دوا لینا'), [
      GuideStep(
        Icons.medical_information,
        Phrase('Take only the medicine the doctor gave you.', 'صرف وہی دوا لیں جو ڈاکٹر نے دی ہو۔'),
      ),
      GuideStep(
        Icons.event_busy,
        Phrase(
          'Ask the shop to check the date. Do not take old medicine.',
          'دکاندار سے تاریخ چیک کروائیں۔ پرانی دوا نہ لیں۔',
        ),
        mark: false,
      ),
      GuideStep(
        Icons.schedule,
        Phrase('Take it at the same time every day.', 'روزانہ ایک ہی وقت پر لیں۔'),
      ),
      GuideStep(
        Icons.child_care,
        Phrase('Keep medicine away from children.', 'دوا بچوں سے دور رکھیں۔'),
        mark: false,
      ),
    ]),
  ]),
  Topic('money', Icons.payments, Palette.money, Phrase('Money', 'پیسے'), [
    Guide(Icons.local_atm, Phrase('Use the cash machine', 'اے ٹی ایم کا استعمال'), [
      GuideStep(
        Icons.credit_card,
        Phrase('Put your card in the machine.', 'مشین میں اپنا کارڈ ڈالیں۔'),
      ),
      GuideStep(
        Icons.dialpad,
        Phrase(
          'Cover with your hand and press your secret number.',
          'ہاتھ سے چھپا کر اپنا خفیہ نمبر دبائیں۔',
        ),
        badge: '• • • •',
      ),
      GuideStep(
        Icons.payments,
        Phrase('Choose how much money you want.', 'جتنے پیسے چاہییں وہ رقم چنیں۔'),
      ),
      GuideStep(
        Icons.back_hand,
        Phrase('Take your card and your money. Count it.', 'اپنا کارڈ اور پیسے لیں۔ گن لیں۔'),
        mark: true,
      ),
    ]),
    Guide(Icons.lock, Phrase('Keep money safe', 'پیسے محفوظ رکھیں'), [
      GuideStep(
        Icons.password,
        Phrase('Never tell anyone your secret number.', 'اپنا خفیہ نمبر کسی کو نہ بتائیں۔'),
        mark: false,
      ),
      GuideStep(
        Icons.phone_disabled,
        Phrase(
          'The bank never asks for it on the phone. Hang up.',
          'بینک فون پر یہ نمبر کبھی نہیں پوچھتا۔ فون بند کر دیں۔',
        ),
        mark: false,
      ),
      GuideStep(
        Icons.card_giftcard,
        Phrase('A message about a prize is often a trick.', 'انعام کا پیغام اکثر دھوکا ہوتا ہے۔'),
        mark: false,
      ),
      GuideStep(
        Icons.receipt_long,
        Phrase('Always take a receipt and keep it.', 'ہمیشہ رسید لیں اور سنبھال کر رکھیں۔'),
        mark: true,
      ),
    ]),
  ]),
  Topic('farming', Icons.agriculture, Palette.farming, Phrase('Farming', 'کھیتی باڑی'), [
    Guide(Icons.water, Phrase('Water the crop', 'فصل کو پانی دینا'), [
      GuideStep(
        Icons.back_hand,
        Phrase(
          'Touch the soil. If it is dry, give water.',
          'مٹی کو ہاتھ لگائیں۔ خشک ہو تو پانی دیں۔',
        ),
      ),
      GuideStep(
        Icons.wb_twilight,
        Phrase(
          'Give water early in the morning or in the evening.',
          'صبح سویرے یا شام کو پانی دیں۔',
        ),
        mark: true,
      ),
      GuideStep(
        Icons.wb_sunny,
        Phrase('Do not water in the strong midday sun.', 'دوپہر کی تیز دھوپ میں پانی نہ دیں۔'),
        mark: false,
      ),
      GuideStep(
        Icons.thunderstorm,
        Phrase('If rain is coming, wait.', 'بارش آنے والی ہو تو انتظار کریں۔'),
      ),
    ]),
    Guide(Icons.masks, Phrase('Spray safely', 'محفوظ اسپرے'), [
      GuideStep(
        Icons.masks,
        Phrase('Cover your mouth, hands and eyes.', 'منہ، ہاتھ اور آنکھیں ڈھانپیں۔'),
        mark: true,
      ),
      GuideStep(
        Icons.air,
        Phrase('Do not spray when the wind is strong.', 'تیز ہوا میں اسپرے نہ کریں۔'),
        mark: false,
      ),
      GuideStep(
        Icons.child_care,
        Phrase('Keep children and animals away.', 'بچوں اور جانوروں کو دور رکھیں۔'),
        mark: false,
      ),
      GuideStep(
        Icons.shower,
        Phrase('Afterwards, bathe and wash your clothes.', 'بعد میں نہائیں اور کپڑے دھوئیں۔'),
      ),
    ]),
  ]),
  Topic('phone', Icons.smartphone, Palette.phone, Phrase('Phone', 'فون'), [
    Guide(Icons.call, Phrase('Make a call', 'کال کرنا'), [
      GuideStep(
        Icons.call,
        Phrase('Touch the green phone picture.', 'سبز فون والی تصویر کو چھوئیں۔'),
      ),
      GuideStep(Icons.dialpad, Phrase('Press the numbers.', 'نمبر دبائیں۔')),
      GuideStep(
        Icons.call,
        Phrase('Press the green button and wait.', 'سبز بٹن دبائیں اور انتظار کریں۔'),
        mark: true,
      ),
      GuideStep(
        Icons.call_end,
        Phrase('Press the red button to finish.', 'ختم کرنے کے لیے سرخ بٹن دبائیں۔'),
      ),
    ]),
    Guide(Icons.mic, Phrase('Send a voice message', 'آواز کا پیغام بھیجنا'), [
      GuideStep(
        Icons.person,
        Phrase(
          'Open WhatsApp and touch the person\'s picture.',
          'واٹس ایپ کھولیں اور اس شخص کی تصویر چھوئیں۔',
        ),
      ),
      GuideStep(
        Icons.mic,
        Phrase('Hold the microphone and speak.', 'مائیک کو دبا کر رکھیں اور بولیں۔'),
      ),
      GuideStep(
        Icons.send,
        Phrase('Lift your finger. The message is sent.', 'انگلی اٹھائیں۔ پیغام چلا گیا۔'),
        mark: true,
      ),
    ]),
  ]),
];

const quizWords = [
  QuizWord(Icons.water_drop, Phrase('Water', 'پانی')),
  QuizWord(Icons.home, Phrase('House', 'گھر')),
  QuizWord(Icons.wb_sunny, Phrase('Sun', 'سورج')),
  QuizWord(Icons.key, Phrase('Key', 'چابی')),
  QuizWord(Icons.directions_bus, Phrase('Bus', 'بس')),
  QuizWord(Icons.menu_book, Phrase('Book', 'کتاب')),
  QuizWord(Icons.umbrella, Phrase('Umbrella', 'چھتری')),
  QuizWord(Icons.local_florist, Phrase('Flower', 'پھول')),
  QuizWord(Icons.egg, Phrase('Egg', 'انڈا')),
  QuizWord(Icons.mosque, Phrase('Mosque', 'مسجد')),
  QuizWord(Icons.star, Phrase('Star', 'ستارہ')),
  QuizWord(Icons.chair, Phrase('Chair', 'کرسی')),
];

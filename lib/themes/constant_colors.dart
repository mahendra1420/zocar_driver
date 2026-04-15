import 'dart:ui';

extension ColorIntensity on Color {
  Color withOpacityLike(double amount) {
    final color = this;
    assert(amount >= 0 && amount <= 1);

    return Color.fromARGB(
      255,
      (color.red + (255 - color.red) * (1 - amount)).round(),
      (color.green + (255 - color.green) * (1 - amount)).round(),
      (color.blue + (255 - color.blue) * (1 - amount)).round(),
    );
  }
}

class ConstantColors {
  // static Color primary = const Color(0xFFFFA000);
  static Color primary = const Color(0xff072750);
  static Color blue = const Color(0xff0873FF);
  static Color yellow = const Color(0xffEAA501);
  static Color yellow1 = const Color(0xffFFC003);
  static Color background = const Color(0xfff6f3f3);
  static Color titleTextColor = const Color(0xff242123);
  static Color subTitleTextColor = const Color(0xff666666);
  static Color hintTextColor = const Color(0xff747474);
  static Color textFieldBoarderColor = const Color(0xffC8CED8);
}
class AppThemeData {
  static Color surface50 = const Color(0XFFFFFFFF);
  static Color surface50Dark = const Color(0XFF09090B);
  static Color primary200 = const Color(0XFFFCA431);
  static Color primary300 = const Color(0XFF184A8B);
  static Color primary400 = const Color(0XFF2F89FC);
  static Color grey50 = const Color(0XFFFAFAFA);
  static Color grey50Dark = const Color(0XFF18181B);
  static Color grey300 = const Color(0XFFD4D4D8);
  static Color grey300Dark = const Color(0XFF52525B);
  static Color grey900 = const Color(0XFF18181B);
  static Color grey900Dark = const Color(0XFFFAFAFA);
  static Color grey500 = const Color(0XFF18181B);
  static Color grey500Dark = const Color(0XFFA1A1AA);
  static Color textFieldBoarderColor = const Color(0xffC8CED8);

  static Color grey100 = const Color(0XFFF4F4F5);
  static Color grey100Dark = const Color(0XFFF4F4F5);
  static Color grey400Dark = const Color(0XFFA1A1AA);
  static Color grey400 = const Color(0XFFA1A1AA);
  static Color grey200 = const Color(0XFFE4E4E7);
  static Color grey200Dark = const Color(0XFF3F3F46);
  static Color grey800 = const Color(0XFF27272A);
  static Color grey800Dark = const Color(0XFFF4F4F5);
  static Color yellow = const Color(0XFFFFF7D7);
  static Color warning200 = const Color(0XFFF26850);
  static Color success300 = const Color(0XFF408639);
  static Color success50 = const Color(0XFFE9FDE7);

  static Color pink = const Color(0XFFF7E0BB);
  static Color pink2 = const Color(0XFFFFE5E8);

  static Color error50 = const Color(0XFFD61600);
  static Color error100 = const Color(0XFFEA6751);
  static Color error200 = const Color(0XFFFFE8E5);

  static Color new50 = const Color(0XFFE6F1FF);
  static Color new200 = const Color(0XFF2F89FC);

  static Color info50 = const Color(0XFFE7FAFD);
  static Color info300 = const Color(0XFF297785);

  static Color secondary50 = const Color(0XFFFFF4E6);
  static Color secondary200 = const Color(0XFFFCA431);
  static Color secondary300 = const Color(0XFF8B5919);
  static Color secondar300 = const Color(0XFFFECC8C);

  static Color success300Light = const Color(0XFFB3F9AB);
  static Color primary50 = const Color(0XFF000B19);

  static const String black = 'Switzer-Black';
  static const String bold = 'Switzer-Bold';
  static const String extraBold = 'Switzer-Extrabold';
  static const String extraLight = 'Switzer-Extralight';
  static const String light = 'Switzer-Italic';
  static const String medium = 'Switzer-Medium';
  static const String regular = 'Switzer-Regular';
  static const String semiBold = 'Switzer-Semibold';
  static const String thin = 'Switzer-Thin';
}
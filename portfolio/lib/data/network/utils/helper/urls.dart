import 'package:my_portfolio_web_app/data/values/app_images.dart';
import 'package:flutter/foundation.dart';

class URLs {
  static const baseUrl = 'https://dummyapi.online/';
  static const movies = 'api/movies';
  static const expenseApp = "https://github.com/shubhamshree2001/expanseapp";
  static const studyTable =  "https://github.com/shubhamshree2001/studytable";
  static const portfolio =  "https://github.com/shubhamshree2001/my_portfolio_web_app/tree/dev/portfolio";
  /// web/resume.html, which shows web/Shubham-Agrawal-Resume.pdf.
  /// To update the resume, replace that PDF.
  static String get resumeLink => (kIsWeb
          ? Uri.base
          : Uri.parse("https://shubham-agrawal-dev.netlify.app/"))
      .resolve("resume.html")
      .toString();
  static const githubLink = "https://github.com/shubhamshree2001";
  static const twitterLink = "https://x.com/__shubham__01";
  static const linkedInlink =  "https://www.linkedin.com/in/shubhamshree01/";
  static const instaLink = "https://www.instagram.com/_shubh._01/";
  static const mediumLink = "https://medium.com/@buildwithshubham";
  static const socials = {
    "GitHub": (url: githubLink, icon: AppImages.githubSvg),
    "LinkedIn": (url: linkedInlink, icon: AppImages.linkedInSvg),
    "Medium": (url: mediumLink, icon: AppImages.mediumSvg),
    "X": (url: twitterLink, icon: AppImages.xSvg),
    "Instagram": (url: instaLink, icon: AppImages.instagramSvg),
  };
  static const talkLink = "https://youtu.be/Od9YJuvd35I";
  static const homeWidgetArticle = "$mediumLink/building-interactive-android-homescreen-widgets-with-flutter-using-home-widget-d7d423882455";
  static const iosNotificationArticle = "$mediumLink/implementing-ios-notification-scheduling-actions-and-permissions-in-flutter-using-method-channels-70ea8fd7b44d";
  static const androidNotificationArticle = "$mediumLink/implementing-android-notification-channels-actions-scheduling-and-permissions-in-flutter-using-07fb958f4c66";
  static const dataFrontierUrls = "https://www.datafrontier.co/";
  static const ambeeUrls = "https://www.getambee.com/";
  static const aistheticUrls = "https://aisthetic.co/";
  static const mindpeersUrls = "https://www.mindpeers.co/";
  static const studyTableUrls = "https://www.linkedin.com/company/studytble/";
  static const sparksFoundationUrls = "https://www.linkedin.com/company/the-sparks-foundation/";
  static const mvitUrls = "https://www.linkedin.com/school/sir-m-visvesvaraya-institute-of-technology/posts/?feedView=all";
  static const chaitanyaUrls = "https://www.linkedin.com/school/srichaitanyaeducationalinstitutions/";
  static const openMindsUrls = "https://www.birlaopenminds.com/k12/Bihar/Danapur/";
  static const infantUrls = "https://infantjesuspatna.in/";
  static const flutterUrls = "https://flutter.dev/";
  static const firebaseUrls = "https://firebase.google.com/";
  static const dartUrls = "https://dart.dev/";
  static const gcpUrls = "https://cloud.google.com/?hl=en";
  static const cPlusPlus = "https://www.geeksforgeeks.org/c-plus-plus/";
  static const versionControlUrls = "https://git-scm.com/";




}

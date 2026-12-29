import 'package:bloc/bloc.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/data/network/utils/helper/urls.dart';
import 'package:my_portfolio_web_app/data/values/app_images.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/modules/home/repo/home_repo.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as fbc;

import 'package:url_launcher/url_launcher.dart';

part 'home_cubit.g.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(const HomeState());

  final TextEditingController nameTextController = TextEditingController();
  final TextEditingController emailTextController = TextEditingController();
  final TextEditingController subjectTextController = TextEditingController();
  final TextEditingController messageTextController = TextEditingController();

  final HomeRepo homeRepo = HomeRepo();

  void setIsScrollingUp(bool? isPageScrollingUp) {
    emit(state.copyWith(
      isPageScrollingUp: isPageScrollingUp,
    ));
  }

  void setIsHoveredExpertise(bool? isHoveredProjectCard) {
    emit(state.copyWith(
      isHoveredProjectCard: isHoveredProjectCard,
    ));
  }

  void setIsHoveredIndexExpertise(int? hoveredIndex) {
    emit(state.copyWith(
      hoveredIndex: hoveredIndex,
    ));
  }

  void setShowMoreExperience(bool showMoreExperience) {
    emit(state.copyWith(
      showMoreExperience: showMoreExperience,
    ));
  }

  Future<void> openWebUrls(String url) async {
    try {
      await launchUrl(Uri.parse(url));
    } catch (e) {
      print('Could not launch $url');
    }
  }

  /// Saves the contact form. Returns whether the save was confirmed; the form
  /// is only cleared on success so a failed message is never lost.
  Future<bool> submitUserResponseData() async {
    if (state.isLoading) return false;
    emit(state.copyWith(isLoading: true));
    try {
      // Firestore waits indefinitely while offline, so cap the wait.
      await fbc.FirebaseFirestore.instance.collection('users_contacted').add({
        'name': nameTextController.text.trim(),
        'email': emailTextController.text.trim(),
        'subject': subjectTextController.text.trim(),
        'message': messageTextController.text.trim(),
      }).timeout(const Duration(seconds: 15));
      clearLocationController();
      return true;
    } catch (e) {
      debugPrint('Error submitting contact form: $e');
      return false;
    } finally {
      emit(state.copyWith(isLoading: false));
    }
  }

  void clearLocationController() {
    nameTextController.text = "";
    emailTextController.text = "";
    subjectTextController.text = "";
    messageTextController.text = "";
  }

  Future<List<Map<String, dynamic>>> fetchMessages() async {
    try {
      fbc.QuerySnapshot querySnapshot = await fbc.FirebaseFirestore.instance
          .collection('users_contacted')
          .get();

      // Extract each document data into a List<Map>
      return querySnapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print("Error fetching messages: $e");
      return [];
    }
  }

  void fetchAndPrintMessages() async {
    List<Map<String, dynamic>> messages = await fetchMessages();
    print("Fetched messages:");
    for (var message in messages) {
      print(message); // This will print each message document as a Map
    }
  }

  /// Skill name to its icon (null when it has no logo).
  final Map<String, Map<String, String?>> skillGroups = {
    "Languages": {
      "Dart": AppImages.dartSvg,
      "JavaScript": AppImages.javaScriptSvg,
      "TypeScript": AppImages.typeScriptSvg,
      "HTML/CSS": AppImages.html5Svg,
      "SQL": null,
      "C++": AppImages.cPlusPlusSvg,
    },
    "Frameworks": {
      "Flutter": AppImages.flutterSvg,
      "React": AppImages.reactSvg,
      "Node.js": AppImages.nodeJsSvg,
      "Express.js": AppImages.expressSvg,
      "Tailwind CSS": AppImages.tailwindCssSvg,
    },
    "Architecture": {
      "Clean Architecture": null,
      "MVVM": null,
      "Repository Pattern": null,
      "BLoC/Cubit": null,
      "GetX": null,
      "GetIt": null,
    },
    "APIs": {
      "REST APIs": null,
      "GraphQL": AppImages.graphQlSvg,
      "Firebase": AppImages.firebaseSvg,
      "Hasura": AppImages.hasuraSvg,
      "Google Cloud TTS": AppImages.googleCloudSvg,
    },
    "Data & tools": {
      "MySQL": AppImages.mySqlSvg,
      "MongoDB": AppImages.mongoDbSvg,
      "AWS": AppImages.awsSvg,
      "Git": AppImages.gitSvg,
      "Postman": AppImages.postmanSvg,
      "Shorebird": null,
      "Fastlane": AppImages.fastlaneSvg,
      "Bitbucket Pipelines": AppImages.bitbucketSvg,
    },
  };

  /// Products from [experienceItems] that list [skill].
  List<({String product, String company})> productsUsing(String skill) => [
        for (final job in experienceItems)
          for (final app in job["apps"] as List<Map<String, dynamic>>)
            if ((app["skills"] as List<String>).contains(skill))
              (
                product: app["appName"] as String,
                company: job["companyName"] as String,
              ),
      ];

  final List<Map<String, String>> projectItems = [
    {
      "title": Strings.expenseApp,
      "iconPath": AppImages.expenseAppIcon,
      "projectDescription": Strings.expenseAppDescription,
      "projectUrl": URLs.expenseApp,
    },
    {
      "title": Strings.studyApp,
      "iconPath": AppImages.studyAppIcon,
      "projectDescription": Strings.studyAppDescription,
      "projectUrl": URLs.studyTable,
    },
    {
      "title": Strings.portfolio,
      "iconPath": AppImages.portfolioIcon,
      "projectDescription": Strings.portfolioDescription,
      "projectUrl": URLs.portfolio,
    },
  ];

  final List<Map<String, dynamic>> articleItems = [
    {
      "title":
          "Building Interactive Android HomeScreen Widgets with Flutter using home_widget",
      "shortTitle": "Android home screen widgets",
      "date": "Nov 2025",
      "summary":
          "Android widgets live outside the Flutter UI. How to use the home_widget package to connect them to a Flutter app and make them interactive.",
      "tags": ["Flutter", "Kotlin", "home_widget"],
      "url": URLs.homeWidgetArticle,
    },
    {
      "title":
          "Implementing iOS Notification Scheduling, Actions, and Permissions in Flutter Using Method Channels",
      "shortTitle": "iOS notifications without plugins",
      "date": "Nov 2025",
      "summary":
          "A complete iOS notification setup without plugins, using Swift's UserNotifications framework and a method channel back to Dart.",
      "tags": ["Flutter", "Swift", "Method channels"],
      "url": URLs.iosNotificationArticle,
    },
    {
      "title":
          "Implementing Android Notification Channels, Actions, Scheduling, and Permissions in Flutter Using Method Channels",
      "shortTitle": "Android notifications without plugins",
      "date": "Nov 2025",
      "summary":
          "Native Android notifications driven from Flutter, with control over scheduling, action buttons, permissions and surviving a reboot.",
      "tags": ["Flutter", "Android", "Method channels"],
      "url": URLs.androidNotificationArticle,
    },
  ];

  final List<Map<String, dynamic>> experienceItems = [
    {
      "companyLogo": AppImages.dataFrontierIcon,
      "companyName": Strings.dataFrontierCompanyName,
      "duration": Strings.dataFrontierDuration,
      "role": Strings.dataFrontierRole,
      "location": Strings.dataFrontierLocation,
      "organizationUrls": URLs.dataFrontierUrls,
      "apps": <Map<String, dynamic>>[
        {
          "appName": "AudioScholar",
          "appLink": "https://dashboard.theaudioscholar.com/",
          "appDescription":
              "Turns documents into audio, with tap-to-read and real-time word highlighting. Progressive synthesis cut API requests before playback by about 90% for a 10-minute chapter.",
          "skills": ["Flutter", "Dart", "Google Cloud TTS"],
        },
        {
          "appName": "FallSight",
          "appDescription":
              "Fall-risk analytics for senior-living communities. Built with a database per tenant, AWS Lambda data pipelines, and secure sign-in with SSO and MFA.",
          "skills": ["AWS"],
        },
        {
          "appName": "Sophie",
          "appDescription":
              "An AI chatbot with persistent sessions, plus a role-based analytics dashboard for reviewing conversations.",
          "skills": ["React", "Node.js", "MySQL"],
        },
      ],
    },
    {
      "companyLogo": AppImages.ambeeIcon,
      "companyName": Strings.ambeeCompanyName,
      "duration": Strings.ambeeDuration,
      "role": Strings.ambeeRole,
      "location": Strings.ambeeLocation,
      "organizationUrls": URLs.ambeeUrls,
      "apps": <Map<String, dynamic>>[
        {
          "appName": "AllerTrack",
          "appLink": "https://play.google.com/store/apps/details?id=com.ambee.allertrack",
          "appDescription":
              "Allergy tracking with home screen widgets and Wear OS support. Led research, design and monetization planning, and made heatmap rendering 40% faster.",
          "skills": ["Flutter", "Dart", "BLoC/Cubit", "Shorebird", "Node.js", "Express.js", "REST APIs"],
        },
        {
          "appName": "ClimaChain",
          "appLink": "https://clima-chain-v3.getambee.com/",
          "appDescription":
              "Dashboards, maps and exports for a climate platform. Pagination, memoization and debounced search made dataset views load 35% faster.",
          "skills": ["React", "TypeScript"],
        },
        {
          "appName": "Ambee App",
          "appLink": "https://play.google.com/store/apps/details?id=com.ambee.android",
          "appDescription":
              "Environmental tracking with over 100K downloads. Rebuilt with a modern UI and interactive heatmaps, improving stability by 70%.",
          "skills": ["Flutter", "Dart", "BLoC/Cubit", "GraphQL"],
        },
      ],
    },
    {
      "companyLogo": AppImages.aestheticIcon,
      "companyName": Strings.aistheticCompanyname,
      "duration": Strings.aistheticDuration,
      "role": Strings.aistheticRole,
      "location": Strings.aistheticLocation,
      "organizationUrls": URLs.aistheticUrls,
      "apps": <Map<String, dynamic>>[
        {
          "appName": "Flocco",
          "appDescription":
              "Grocery shopping from local Kirana stores, with Razorpay payments and location services using Google Maps and Places.",
          "skills": ["Flutter", "Dart", "Firebase", "Fastlane"],
        },
      ],
    },
    {
      "companyLogo": AppImages.mindpeersIcon,
      "companyName": Strings.mindpeersCompanyname,
      "duration": Strings.mindpeersDuration,
      "role": Strings.mindpeersRole,
      "location": Strings.mindpeersLocation,
      "organizationUrls": URLs.mindpeersUrls,
      "apps": <Map<String, dynamic>>[
        {
          "appName": "MindPeers App",
          "appLink": "https://play.google.com/store/apps/details?id=co.mindpeers",
          "appDescription":
              "A mental health app, with Google and Apple sign-in and secure token storage.",
          "skills": ["Flutter", "Dart", "GetX"],
        },
      ],
    },
  ];

  final List<Map<String, String>> educationItems = [
    {
      "companyLogo": AppImages.sirMVITCollegeIcon,
      "companyName": Strings.mvitName,
      "duration": Strings.mvitDuration,
      "role": Strings.mvitRole,
      "location": Strings.mvitLocation,
      "organizationUrls": URLs.mvitUrls,
    },
    {
      "companyLogo": AppImages.sriChaitanyaIcon,
      "companyName": Strings.chaitanyaName,
      "duration": Strings.chaitanyaDuration,
      "role": Strings.chaitanyaRole,
      "location": Strings.chaitanyaLocation,
      "organizationUrls": URLs.chaitanyaUrls,
    },
    {
      "companyLogo": AppImages.openMindsIcon,
      "companyName": Strings.openMindsName,
      "duration": Strings.openMindsDuration,
      "role": Strings.openMindsRole,
      "location": Strings.openMindsLocation,
      "organizationUrls": URLs.openMindsUrls,
    },
    {
      "companyLogo": AppImages.infantJesusIcon,
      "companyName": Strings.infantName,
      "duration": Strings.infantDuration,
      "role": Strings.infantRole,
      "location": Strings.infantLocation,
      "organizationUrls": URLs.infantUrls,
    },
  ];
}

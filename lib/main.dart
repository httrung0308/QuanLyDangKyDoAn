import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'utils/app_theme.dart';
import 'utils/app_routes.dart';
import 'utils/app_constants.dart';
import 'core/api/api_client.dart';
import 'providers/user_provider.dart';
import 'providers/course_provider.dart';
import 'providers/group_provider.dart';
import 'providers/task_provider.dart';
import 'providers/registration_provider.dart';
import 'providers/admin_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/document_provider.dart';
import 'providers/message_provider.dart';
import 'providers/friendship_provider.dart';
import 'providers/peer_review_provider.dart';
import 'providers/topic_proposal_provider.dart';
import 'providers/theme_provider.dart';
import 'services/messaging_service.dart';
import 'screens/auth/splash_screen.dart';

/* void main(): điểm khởi động (entry point) của mọi ứng dụng Dart/Flutter.
   Dart bắt đầu thực thi chương trình từ hàm main() — tương tự main() trong C/Java.
   void: hàm không trả về giá trị. */
void main() async {
  /* WidgetsFlutterBinding.ensureInitialized(): bắt buộc gọi trước các tác vụ async trong main()
     vì Firebase.initializeApp() là async — cần binding sẵn sàng trước. */
  WidgetsFlutterBinding.ensureInitialized();
  /* Firebase.initializeApp(): khởi tạo Firebase với cấu hình từ firebase_options.dart
     await: chờ xong mới chạy tiếp — đảm bảo Firebase sẵn sàng trước khi app hiển thị. */
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseAppCheck.instance.activate();
  await MessagingService.instance.setup();
  /* runApp(): hàm của Flutter, khởi động toàn bộ framework và hiển thị widget đầu tiên.
     Nhận vào 1 Widget làm gốc (root) của cây widget.
     Hàm này không bao giờ return — nó chạy cho đến khi app bị tắt.
     const: tạo widget tại compile time, tái sử dụng cùng instance — hiệu quả hơn. */
  runApp(
    // MultiProvider: cung cấp nhiều provider cho toàn bộ widget tree
    MultiProvider(
      providers: [
        Provider<ApiClient>(create: (_) => ApiClient()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => GroupProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => RegistrationProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => DocumentProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        ChangeNotifierProvider(create: (_) => FriendshipProvider()),
        ChangeNotifierProvider(create: (_) => PeerReviewProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => TopicProposalProvider()),
        // TopicProvider không đăng ký global — được cung cấp cục bộ tại từng màn hình
        // để tránh state collision khi navigate giữa nhiều course khác nhau
      ],
      child: const MyApp(),
    ),
  );
}

/* MyApp: widget gốc của toàn bộ ứng dụng.
   StatelessWidget: widget KHÔNG có trạng thái thay đổi theo thời gian.
   Phù hợp cho MyApp vì cấu hình theme và routing không thay đổi.
   Khác với StatefulWidget: StatelessWidget chỉ build 1 lần (hoặc khi parent rebuild). */
class MyApp extends StatelessWidget {
  /* Constructor: {super.key} truyền key lên StatelessWidget (class cha).
     const constructor: Flutter có thể tối ưu hoá — tạo object 1 lần, dùng lại nhiều lần.
     Key: giúp Flutter nhận diện widget trong cây để tối ưu rebuild. */
  const MyApp({super.key});

  /* @override build(): method bắt buộc của mọi Widget trong Flutter.
     Flutter gọi build() để lấy UI cần render.
     BuildContext context: đối tượng chứa thông tin về vị trí widget trong cây widget.
     Dùng context để: truy cập theme, truyền dữ liệu, điều hướng, v.v. */
  @override
  Widget build(BuildContext context) {
    /* MaterialApp: widget gốc cho ứng dụng theo Material Design.
       Cung cấp: routing, theme, localization, title, MediaQuery, v.v.
       Tất cả widget con đều có thể truy cập các thứ này qua context. */
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          // title: tên app hiển thị trong task switcher của hệ điều hành
          title: AppConstants.appName,
          // debugShowCheckedModeBanner: false → ẩn banner "DEBUG" ở góc phải trên
          debugShowCheckedModeBanner: false,
          navigatorKey: AppRoutes.navigatorKey,
          // theme: áp dụng ThemeData cho toàn bộ app — mọi widget con tự dùng màu từ đây
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          // home: màn hình đầu tiên khi app khởi động (trước khi routing xử lý)
          home: const SplashScreen(),
          /* onGenerateRoute: hàm callback — Flutter gọi khi cần điều hướng đến route mới.
             Nhận RouteSettings (chứa tên route và arguments), trả về Route object.
             Dùng hàm tham chiếu (function reference) thay vì lambda để code gọn hơn.
             AppRoutes.onGenerateRoute xử lý toàn bộ logic điều hướng của app. */
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}

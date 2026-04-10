import 'package:flutter/material.dart';
import 'package:titipin/pages/Auth/login.dart';
import 'package:titipin/pages/Auth/register.dart';
import 'package:titipin/pages/Chat/chat.dart';
import 'package:titipin/pages/Dashboard/customer.dart';
import 'package:titipin/pages/Earnings/earning.dart';
import 'package:titipin/pages/Missions/create_titipan.dart';
import 'package:titipin/pages/Missions/detail_titipan.dart';
import 'package:titipin/pages/Missions/titipan.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String customerDashboard = '/customer-dashboard';
  static const String createTitipan = '/create-titipan';
  static const String missions = '/missions';
  static const String missionDetail = '/mission-detail';
  static const String chat = '/chat';
  static const String earnings = '/earnings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _buildRoute(const LoginPage(), settings);
      case register:
        return _buildRoute(const RegisterPage(), settings);
      case customerDashboard:
        return _buildRoute(const CustomerDashboard(), settings);
      case createTitipan:
        return _buildRoute(const CreateTitipanPage(), settings);
      case missions:
        return _buildRoute(const MissionsPage(), settings);
      case missionDetail:
        return _buildRoute(const MissionDetailPage(), settings);
      case chat:
        return _buildRoute(const ChatPage(), settings);
      case earnings:
        return _buildRoute(const EarningsPage(), settings);

      default:
        return _buildRoute(
          Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: const Center(child: Text('Halaman tidak ditemukan (404)')),
          ),
          settings,
        );
    }
  }

  static Route<dynamic> _buildRoute(Widget page, RouteSettings settings) {
    return MaterialPageRoute(
      builder: (_) => page,
      settings: settings, // <-- MASUKKAN KOPERNYA KE SINI
    );
  }
}

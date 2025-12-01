import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';
import '../admin/admin_dashboard.dart';
import '../kitchen/kitchen_dashboard.dart';
import '../employee/stock_management_screen.dart';
import '../manager/sales_reports_screen.dart';

class UnifiedDashboard extends StatefulWidget {
  final String initialRole;

  const UnifiedDashboard({super.key, required this.initialRole});

  @override
  State<UnifiedDashboard> createState() => _UnifiedDashboardState();
}

class _UnifiedDashboardState extends State<UnifiedDashboard> {
  final AuthService _authService = AuthService();
  late String _currentRole;

  @override
  void initState() {
    super.initState();
    _currentRole = widget.initialRole;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getDashboardTitle()),
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.person),
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Text('Rol: ${_getRoleName()}'),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
            onSelected: (value) async {
              if (value == 'logout') {
                await _authService.signOut();
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: _buildDashboardContent(),
      drawer: _buildNavigationDrawer(),
    );
  }

  String _getDashboardTitle() {
    switch (_currentRole) {
      case UserRole.admin:
        return 'Panel de Administración';
      case UserRole.kitchen:
        return 'Cocina';
      case UserRole.employee:
        return 'Inventario';
      case UserRole.manager:
        return 'Reportes Gerenciales';
      default:
        return 'SaborLocal';
    }
  }

  String _getRoleName() {
    switch (_currentRole) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.kitchen:
        return 'Cocina';
      case UserRole.employee:
        return 'Empleado';
      case UserRole.manager:
        return 'Gerente';
      default:
        return 'Usuario';
    }
  }

  Widget _buildDashboardContent() {
    switch (_currentRole) {
      case UserRole.admin:
        return const AdminDashboard();
      case UserRole.kitchen:
        return const KitchenDashboard();
      case UserRole.employee:
        return const StockManagementScreen();
      case UserRole.manager:
        return const SalesReportsScreen();
      default:
        return const Center(child: Text('Rol no reconocido'));
    }
  }

  Widget? _buildNavigationDrawer() {
    // Only Admin might need to switch views or see multiple things,
    // but for now we stick to the specific role view.
    // If we want a unified dashboard where an Admin can see everything,
    // we would add navigation items here.

    // For this MVP, we'll keep it simple: The dashboard IS the screen for the role.
    // But having the wrapper allows us to add a common Drawer later if needed.
    return null;
  }
}

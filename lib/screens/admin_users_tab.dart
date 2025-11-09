import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AdminUsersTab extends StatefulWidget {
  @override
  State<AdminUsersTab> createState() => AdminUsersTabState();
}

class AdminUsersTabState extends State<AdminUsersTab> {
  late List<String> _users;
  @override
  void initState() {
    super.initState();
    _users = auth.getAllUsers();
  }

  void _deleteUser(String email) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xóa người dùng'),
        content: Text('Bạn có chắc muốn xóa tài khoản "$email"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa')),
        ],
      ),
    );
    if (ok == true) {
      await auth.deleteUser(email);
      setState(() => _users = auth.getAllUsers());
    }
  }

  void _changePassword(String email) async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Đổi mật khẩu cho "$email"'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Mật khẩu mới')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Lưu')),
        ],
      ),
    );
    if (ok == true && ctrl.text.length >= 4) {
      await auth.updateUserPassword(email, ctrl.text);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã đổi mật khẩu')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: _users.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final email = _users[i];
        return ListTile(
          leading: const Icon(Icons.person),
          title: Text(email),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.lock_reset),
                tooltip: 'Đổi mật khẩu',
                onPressed: () => _changePassword(email),
              ),
              if (email != 'admin')
                IconButton(
                  icon: const Icon(Icons.delete),
                  tooltip: 'Xóa người dùng',
                  onPressed: () => _deleteUser(email),
                ),
            ],
          ),
        );
      },
    );
  }
}

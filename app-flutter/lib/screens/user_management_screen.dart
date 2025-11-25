import 'package:flutter/material.dart';
import '../services/api_service.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final ApiService _api = ApiService();
  List<dynamic> users = [];
  bool loading = true;

  String? selectedRole;
  DateTime? selectedDate; // Single "created on" date

  final List<String> roleOptions = ['ROLE_ADMIN', 'ROLE_BUYER', 'ROLE_SELLER'];

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    setState(() => loading = true);
    try {
      final data = await _api.filterUsers(
        role: selectedRole,
        date: selectedDate,
      );
      if (!mounted) return;
      setState(() {
        users = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "❌ Error fetching users: "
            "${e.toString().contains('401') ? 'Unauthorized (Admin token required)' : e}",
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> pickSpecificDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
      fetchUsers();
    }
  }

  void removeDate() {
    setState(() => selectedDate = null);
    fetchUsers();
  }

  void removeRole() {
    setState(() => selectedRole = null);
    fetchUsers();
  }

  Future<void> deleteUser(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this user?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _api.deleteUser(id);
      if (!mounted) return;
      setState(() => users.removeWhere((u) => u['id'] == id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ User deleted successfully")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Failed to delete user: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final filterChips = <Widget>[
      if (selectedDate != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: InputChip(
            avatar: const Icon(Icons.event, size: 18),
            label: Text(
              "On: ${selectedDate!.toLocal().toString().split(' ')[0]}",
            ),
            onDeleted: removeDate,
          ),
        ),
      if (selectedRole != null)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: InputChip(
            avatar: const Icon(Icons.shield, size: 18),
            label: Text(selectedRole!.replaceFirst("ROLE_", "")),
            onDeleted: removeRole,
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Users"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchUsers,
            tooltip: "Refresh List",
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.event, size: 18),
                    label: const Text("Created On"),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: pickSpecificDate,
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.shield, size: 18),
                    label: const Text("Role Filter"),
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () async {
                      final role = await showModalBottomSheet<String>(
                        context: context,
                        builder: (_) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            ListTile(
                              title: const Text("All Roles"),
                              onTap: () => Navigator.pop(context, null),
                            ),
                            ...roleOptions.map(
                              (role) => ListTile(
                                title: Text(role.replaceFirst("ROLE_", "")),
                                onTap: () => Navigator.pop(context, role),
                              ),
                            ),
                          ],
                        ),
                      );
                      setState(() => selectedRole = role);
                      fetchUsers();
                    },
                  ),
                  ...filterChips,
                ],
              ),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : users.isEmpty
                ? const Center(
                    child: Text(
                      "No users found",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: fetchUsers,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final u = users[index];
                        final String username = (u['username'] ?? '')
                            .toString();
                        final String email = (u['email'] ?? 'N/A').toString();
                        final roles = u['roles'] is List
                            ? (u['roles'] as List)
                                  .map((r) => r['name'])
                                  .join(', ')
                            : (u['roles']?.toString() ?? 'N/A');
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.blue.shade100,
                              child: Text(
                                username.isNotEmpty
                                    ? username[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(color: Colors.blue),
                              ),
                            ),
                            title: Text(
                              username,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text("📧 $email\n🔐 Role: $roles"),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteUser(u['id']),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

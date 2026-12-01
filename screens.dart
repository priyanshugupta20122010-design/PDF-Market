import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final db = Supabase.instance.client;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(), password = TextEditingController();
  bool signup = false, busy = false;
  String? error;
  Future<void> submit() async {
    setState(() { busy = true; error = null; });
    try {
      if (signup) {
        await db.auth.signUp(email: email.text.trim(), password: password.text);
      } else {
        await db.auth.signInWithPassword(email: email.text.trim(), password: password.text);
      }
    } catch (e) { setState(() => error = e.toString()); }
    if (mounted) setState(() => busy = false);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('PDF Market')),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      const Text('Welcome to PDF Market', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 20),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
      TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
      if (error != null) Text(error!, style: const TextStyle(color: Colors.red)),
      const SizedBox(height: 16),
      FilledButton(onPressed: busy ? null : submit, child: Text(busy ? 'Please wait...' : signup ? 'Create account' : 'Login')),
      TextButton(onPressed: () => setState(() => signup = !signup), child: Text(signup ? 'Already registered? Login' : 'New user? Create account')),
    ]),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [const CatalogueScreen(), const LibraryScreen(), const AccountScreen()];
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Market'), actions: [
        IconButton(onPressed: () => db.auth.signOut(), icon: const Icon(Icons.logout))
      ]),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v), destinations: const [
        NavigationDestination(icon: Icon(Icons.picture_as_pdf), label: 'PDFs'),
        NavigationDestination(icon: Icon(Icons.library_books), label: 'Library'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Account'),
      ]),
    );
  }
}

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}
class _CatalogueScreenState extends State<CatalogueScreen> {
  late Future<List<Map<String, dynamic>>> products;
  @override
  void initState() { super.initState(); products = load(); }
  Future<List<Map<String, dynamic>>> load() async {
    // Use a safe public view if your schema provides one. Never expose full_pdf_path to customers.
    return await db.from('products').select('id,title,description,price,cover_image_url,category_id,is_active').eq('is_active', true).order('created_at', ascending: false);
  }
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: products,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
      if (snap.hasError) return Center(child: Text('Could not load PDFs: ${snap.error}'));
      final rows = snap.data ?? [];
      if (rows.isEmpty) return const Center(child: Text('No PDFs available yet.'));
      return RefreshIndicator(onRefresh: () async => setState(() => products = load()), child: ListView.builder(
        itemCount: rows.length,
        itemBuilder: (context, i) {
          final p = rows[i];
          return ListTile(
            leading: const CircleAvatar(child: Icon(Icons.picture_as_pdf)),
            title: Text('${p['title'] ?? 'Untitled PDF'}'),
            subtitle: Text('${p['description'] ?? ''}'),
            trailing: Text('₹${p['price'] ?? 0}'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductScreen(product: p))),
          );
        },
      ));
    },
  );
}

class ProductScreen extends StatelessWidget {
  final Map<String, dynamic> product;
  const ProductScreen({super.key, required this.product});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('PDF details')),
    body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${product['title']}', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 12),
      Text('${product['description'] ?? ''}'),
      const Spacer(),
      Text('Price: ₹${product['price'] ?? 0}'),
      const SizedBox(height: 12),
      const Text('Payment checkout must be connected to a server-side payment verification function before production.'),
    ])),
  );
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}
class _LibraryScreenState extends State<LibraryScreen> {
  late Future<List<Map<String, dynamic>>> items;
  @override
  void initState() { super.initState(); items = db.from('purchases').select('id,product_id,created_at').eq('user_id', db.auth.currentUser!.id).order('created_at', ascending: false); }
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: items,
    builder: (context, snap) {
      if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
      if (snap.hasError) return Center(child: Text('Library error: ${snap.error}'));
      final data = snap.data ?? [];
      if (data.isEmpty) return const Center(child: Text('Your purchased PDFs will appear here.'));
      return ListView(children: data.map((e) => ListTile(leading: const Icon(Icons.picture_as_pdf), title: Text('Purchased PDF #${e['product_id']}'))).toList());
    },
  );
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: db.from('profiles').select('full_name,email,role').eq('id', db.auth.currentUser!.id).maybeSingle(),
    builder: (context, snap) {
      final p = snap.data;
      return Center(child: Text('Email: ${db.auth.currentUser?.email ?? ''}\\nRole: ${p?['role'] ?? 'customer'}'));
    },
  );
}

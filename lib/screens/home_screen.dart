import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../locator.dart';
import '../api/fact_service.dart';
import '../models/fact.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Fact? _currentFact;
  final List<Fact> _favoriteFacts = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchFact(); // Загружаем первый факт при старте
  }

  void _fetchFact() async {
    setState(() => _isLoading = true);
    try {
      final results = await sl<FactService>().getRandomFacts();
      if (results.isNotEmpty) {
        setState(() => _currentFact = results.first);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка сети')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _toggleFavorite() {
    if (_currentFact == null) return;
    setState(() {
      if (_favoriteFacts.contains(_currentFact)) {
        _favoriteFacts.remove(_currentFact);
      } else {
        _favoriteFacts.add(_currentFact!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Рандомные фактики'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: _showFavorites,
          )
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isLoading)
                const CircularProgressIndicator()
              else if (_currentFact != null)
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const Icon(Icons.lightbulb_outline, size: 40, color: Colors.amber),
                        const SizedBox(height: 15),
                        Text(
                          _currentFact!.fact,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: Icon(
                                _favoriteFacts.contains(_currentFact) ? Icons.favorite : Icons.favorite_border,
                                color: Colors.red,
                              ),
                              onPressed: _toggleFavorite,
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: _currentFact!.fact));
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Скопировано!')));
                              },
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _fetchFact,
                icon: const Icon(Icons.refresh),
                label: const Text('ЕЩЕ ФАКТ!'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFavorites() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('Избранные факты', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: _favoriteFacts.isEmpty
                  ? const Center(child: Text('Тут пока пусто'))
                  : ListView.builder(
                      itemCount: _favoriteFacts.length,
                      itemBuilder: (context, index) => ListTile(
                        leading: const Icon(Icons.star, color: Colors.amber),
                        title: Text(_favoriteFacts[index].fact),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
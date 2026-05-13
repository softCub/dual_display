import 'dart:io';
import 'package:flutter/material.dart';

void main() {
  runApp(const VirtualDisplayApp());
}

// ─── App root ───────────────────────────────────────────────────────────────

class VirtualDisplayApp extends StatelessWidget {
  const VirtualDisplayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Virtual Display Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Segoe UI',
      ),
      home: const HomeShell(),
    );
  }
}

// ─── Shell with sidebar ──────────────────────────────────────────────────────

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  // Pages — add more here as you build them
  final List<Widget> _pages = const [
    DisplaysPage(),
    StreamingPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Row(
        children: [
          // ── Sidebar ──────────────────────────────────────────────────────
          _Sidebar(
            selectedIndex: _selectedIndex,
            onItemTapped: (i) => setState(() => _selectedIndex = i),
          ),
          // ── Vertical divider ─────────────────────────────────────────────
          Container(width: 1, color: const Color(0xFF1E1E1E)),
          // ── Main content ─────────────────────────────────────────────────
          Expanded(child: _pages[_selectedIndex]),
        ],
      ),
    );
  }
}

// ─── Sidebar ─────────────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;

  const _Sidebar({required this.selectedIndex, required this.onItemTapped});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      color: const Color(0xFF141414),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _NavItem(
            icon: Icons.desktop_windows_outlined,
            tooltip: 'Displays',
            selected: selectedIndex == 0,
            onTap: () => onItemTapped(0),
          ),
          _NavItem(
            icon: Icons.play_circle_outline,
            tooltip: 'Streaming',
            selected: selectedIndex == 1,
            onTap: () => onItemTapped(1),
          ),
          const Spacer(),
          _NavItem(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            selected: selectedIndex == 2,
            onTap: () => onItemTapped(2),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      preferBelow: false,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1E1E1E) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: selected
                ? Border.all(color: const Color(0xFF2E2E2E))
                : null,
          ),
          child: Icon(
            icon,
            size: 20,
            color: selected ? Colors.white : const Color(0xFF6B6B6B),
          ),
        ),
      ),
    );
  }
}

// ─── Displays page ───────────────────────────────────────────────────────────

// A single virtual display's data
class VirtualDisplay {
  final int id;
  bool enabled;
  String resolution;
  int refreshRate;

  VirtualDisplay({
    required this.id,
    this.enabled = false,
    this.resolution = '1920x1080',
    this.refreshRate = 60,
  });

  String get label => 'Display $id';
}

class DisplaysPage extends StatefulWidget {
  const DisplaysPage({super.key});

  @override
  State<DisplaysPage> createState() => _DisplaysPageState();
}

class _DisplaysPageState extends State<DisplaysPage> {
  // Start with 2 displays; user can add more
  final List<VirtualDisplay> _displays = [
    VirtualDisplay(id: 1, enabled: true),
    VirtualDisplay(id: 2),
  ];

  int _selectedDisplayIndex = 0;
  bool _driverActive = false; // set to true after checking driver
  bool _applyLoading = false;

  final List<String> _resolutions = [
    '1920x1080',
    '2560x1440',
    '3840x2160',
    '1280x720',
  ];

  final List<int> _refreshRates = [30, 60, 120, 144];

  // ── Driver helpers ────────────────────────────────────────────────────────

  /// Check if the MttVDD driver is installed by looking for its inf in the
  /// Windows driver store.
  Future<void> _checkDriver() async {
    try {
      final result = await Process.run('pnputil', [
        '/enum-drivers',
      ], runInShell: true);
      setState(() {
        _driverActive = result.stdout.toString().contains('MttVDD');
      });
    } catch (_) {
      setState(() => _driverActive = false);
    }
  }

  /// Call the driver helper exe to apply resolution + refresh rate changes.
  /// You'll build driver_helper.exe separately in C++ — see notes below.
  Future<void> _applyChanges() async {
    setState(() => _applyLoading = true);

    final display = _displays[_selectedDisplayIndex];
    final parts = display.resolution.split('x');

    try {
      // driver_helper.exe must sit next to your Flutter app exe
      await Process.run('driver_helper.exe', [
        '--display',
        '${display.id}',
        '--width',
        parts[0],
        '--height',
        parts[1],
        '--hz',
        '${display.refreshRate}',
        '--enabled',
        '${display.enabled}',
      ], runInShell: true);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Settings applied!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => _applyLoading = false);
    }
  }

  void _addDisplay() {
    setState(() {
      _displays.add(VirtualDisplay(id: _displays.length + 1));
    });
  }

  void _removeDisplay() {
    if (_displays.length <= 1) return;
    setState(() {
      _displays.removeAt(_selectedDisplayIndex);
      _selectedDisplayIndex = (_selectedDisplayIndex - 1).clamp(
        0,
        _displays.length - 1,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _checkDriver();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final selected = _displays[_selectedDisplayIndex];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top bar
          Row(
            children: [
              const Icon(
                Icons.desktop_windows_outlined,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              const Text(
                'Virtual Display Manager',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              // Driver status badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _driverActive
                      ? const Color(0xFF14532D).withOpacity(0.5)
                      : const Color(0xFF450A0A).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _driverActive
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFDC2626),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _driverActive
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _driverActive ? 'Driver active' : 'Driver not found',
                      style: TextStyle(
                        fontSize: 11,
                        color: _driverActive
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Section label
          const Text(
            'YOUR DISPLAYS',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF6B6B6B),
              letterSpacing: 0.08,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),

          // Display cards
          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ..._displays.asMap().entries.map((entry) {
                  final i = entry.key;
                  final d = entry.value;
                  return _DisplayCard(
                    display: d,
                    selected: i == _selectedDisplayIndex,
                    onTap: () => setState(() => _selectedDisplayIndex = i),
                    onToggle: (val) => setState(() => d.enabled = val),
                  );
                }),
                // Add display button
                GestureDetector(
                  onTap: _addDisplay,
                  child: Container(
                    width: 130,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141414),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF2E2E2E),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Color(0xFF6B6B6B), size: 20),
                        SizedBox(height: 6),
                        Text(
                          'Add display',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B6B6B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Settings section label
          Text(
            '${selected.label.toUpperCase()} SETTINGS',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF6B6B6B),
              letterSpacing: 0.08,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),

          // Settings card
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF141414),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF1E1E1E)),
            ),
            child: Column(
              children: [
                // Resolution row
                _SettingsRow(
                  label: 'Resolution',
                  sublabel: 'Width × Height in pixels',
                  child: DropdownButton<String>(
                    value: selected.resolution,
                    dropdownColor: const Color(0xFF1A1A1A),
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                    underline: const SizedBox(),
                    items: _resolutions.map((r) {
                      return DropdownMenuItem(
                        value: r,
                        child: Text(r.replaceAll('x', ' × ')),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null)
                        setState(() => selected.resolution = val);
                    },
                  ),
                ),
                const Divider(height: 1, color: Color(0xFF1E1E1E)),
                // Refresh rate row
                _SettingsRow(
                  label: 'Refresh rate',
                  sublabel: 'Frames per second',
                  child: DropdownButton<int>(
                    value: selected.refreshRate,
                    dropdownColor: const Color(0xFF1A1A1A),
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                    underline: const SizedBox(),
                    items: _refreshRates.map((r) {
                      return DropdownMenuItem(value: r, child: Text('$r Hz'));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null)
                        setState(() => selected.refreshRate = val);
                    },
                  ),
                ),
                const Divider(height: 1, color: Color(0xFF1E1E1E)),
                // Stream to Linux row (coming soon)
                _SettingsRow(
                  label: 'Stream to Linux',
                  sublabel: 'Coming soon',
                  child: Switch(
                    value: false,
                    onChanged: null, // disabled for now
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Bottom bar
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _removeDisplay,
                icon: const Icon(Icons.delete_outline, size: 15),
                label: const Text('Remove display'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _applyLoading ? null : _applyChanges,
                icon: _applyLoading
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check, size: 15),
                label: const Text('Apply changes'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Display card widget ─────────────────────────────────────────────────────

class _DisplayCard extends StatelessWidget {
  final VirtualDisplay display;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  const _DisplayCard({
    required this.display,
    required this.selected,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF141414),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : const Color(0xFF1E1E1E),
            width: selected ? 2 : 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  display.label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Transform.scale(
                  scale: 0.75,
                  child: Switch(
                    value: display.enabled,
                    onChanged: onToggle,
                    activeColor: const Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Resolution',
              style: TextStyle(fontSize: 11, color: Color(0xFF6B6B6B)),
            ),
            Text(
              display.enabled
                  ? display.resolution.replaceAll('x', ' × ')
                  : 'Off',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: display.enabled ? Colors.white : const Color(0xFF6B6B6B),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Refresh rate',
              style: TextStyle(fontSize: 11, color: Color(0xFF6B6B6B)),
            ),
            Text(
              display.enabled ? '${display.refreshRate} Hz' : '—',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: display.enabled ? Colors.white : const Color(0xFF6B6B6B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Settings row widget ─────────────────────────────────────────────────────

class _SettingsRow extends StatelessWidget {
  final String label;
  final String sublabel;
  final Widget child;

  const _SettingsRow({
    required this.label,
    required this.sublabel,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: Colors.white),
              ),
              Text(
                sublabel,
                style: const TextStyle(fontSize: 11, color: Color(0xFF6B6B6B)),
              ),
            ],
          ),
          const Spacer(),
          child,
        ],
      ),
    );
  }
}

// ─── Placeholder pages ───────────────────────────────────────────────────────
// You'll build these out later once displays are working

class StreamingPage extends StatelessWidget {
  const StreamingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.play_circle_outline, size: 48, color: Color(0xFF6B6B6B)),
          SizedBox(height: 12),
          Text(
            'Streaming',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Coming soon — build this after displays work',
            style: TextStyle(fontSize: 13, color: Color(0xFF6B6B6B)),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.settings_outlined, size: 48, color: Color(0xFF6B6B6B)),
          SizedBox(height: 12),
          Text(
            'Settings',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Coming soon',
            style: TextStyle(fontSize: 13, color: Color(0xFF6B6B6B)),
          ),
        ],
      ),
    );
  }
}

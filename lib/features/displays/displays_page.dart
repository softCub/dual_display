import 'dart:io';

import 'package:flutter/material.dart';

import 'models/virtual_display.dart';
import 'widgets/display_card.dart';
import 'widgets/settings_row.dart';

class DisplaysPage extends StatefulWidget {
  const DisplaysPage({super.key});

  @override
  State<DisplaysPage> createState() => _DisplaysPageState();
}

class _DisplaysPageState extends State<DisplaysPage> {
  final List<VirtualDisplay> _displays = [
    VirtualDisplay(id: 1, enabled: true),
    VirtualDisplay(id: 2),
  ];

  int _selectedDisplayIndex = 0;
  bool _driverActive = false;
  bool _applyLoading = false;

  final List<String> _resolutions = [
    '1920x1080',
    '2560x1440',
    '3840x2160',
    '1280x720',
  ];

  final List<int> _refreshRates = [30, 60, 120, 144];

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

  Future<void> _applyChanges() async {
    setState(() => _applyLoading = true);

    final display = _displays[_selectedDisplayIndex];
    final parts = display.resolution.split('x');

    try {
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings applied!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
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

  @override
  Widget build(BuildContext context) {
    final selected = _displays[_selectedDisplayIndex];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _driverActive
                      ? const Color(0xFF14532D).withValues(alpha: 0.5)
                      : const Color(0xFF450A0A).withValues(alpha: 0.5),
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
          SizedBox(
            height: 124,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ..._displays.asMap().entries.map((entry) {
                  final i = entry.key;
                  final d = entry.value;
                  return DisplayCard(
                    display: d,
                    selected: i == _selectedDisplayIndex,
                    onTap: () => setState(() => _selectedDisplayIndex = i),
                    onToggle: (val) => setState(() => d.enabled = val),
                  );
                }),
                GestureDetector(
                  onTap: _addDisplay,
                  child: Container(
                    width: 130,
                    height: double.infinity,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141414),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF2E2E2E)),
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
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF141414),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF1E1E1E)),
            ),
            child: Column(
              children: [
                SettingsRow(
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
                      if (val != null) {
                        setState(() => selected.resolution = val);
                      }
                    },
                  ),
                ),
                const Divider(height: 1, color: Color(0xFF1E1E1E)),
                SettingsRow(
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
                      if (val != null) {
                        setState(() => selected.refreshRate = val);
                      }
                    },
                  ),
                ),
                const Divider(height: 1, color: Color(0xFF1E1E1E)),
                const SettingsRow(
                  label: 'Stream to Linux',
                  sublabel: 'Coming soon',
                  child: Switch(value: false, onChanged: null),
                ),
              ],
            ),
          ),
          const Spacer(),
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

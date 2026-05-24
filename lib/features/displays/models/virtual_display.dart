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

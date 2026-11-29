/// Versión de la app: mayor, menor y parche (`1.4.0`).
class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch);

  /// Lee una versión semántica. Lo que venga detrás de los números (`+12`, `-beta`) no
  /// cuenta, y un número que falte vale cero.
  factory AppVersion.parse(String text) {
    final numbers = text.split(RegExp('[+-]')).first.split('.');
    int part(int index) =>
        index < numbers.length ? int.parse(numbers[index]) : 0;
    return AppVersion(part(0), part(1), part(2));
  }

  final int major;
  final int minor;
  final int patch;

  bool operator <(AppVersion other) => compareTo(other) < 0;

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) {
      return major.compareTo(other.major);
    }
    if (minor != other.minor) {
      return minor.compareTo(other.minor);
    }
    return patch.compareTo(other.patch);
  }

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

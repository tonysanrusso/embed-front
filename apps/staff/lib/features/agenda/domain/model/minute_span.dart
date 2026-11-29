/// Un tramo dentro de un día de la agenda, en minutos desde la medianoche de la sede.
///
/// Toda la agenda trabaja con la hora local de la sede, nunca con la del dispositivo:
/// convertir instantes a esa hora es cosa del adaptador de datos.
class MinuteSpan {
  const MinuteSpan(this.start, this.end) : assert(start <= end);

  final int start;
  final int end;

  int get length => end - start;

  @override
  bool operator ==(Object other) =>
      other is MinuteSpan && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'MinuteSpan($start-$end)';
}

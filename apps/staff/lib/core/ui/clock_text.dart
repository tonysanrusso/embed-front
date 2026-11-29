/// Una hora del día de la sede, `HH:mm`, a partir de sus minutos desde la medianoche.
String clockText(int minuteOfDay) =>
    '${(minuteOfDay ~/ 60).toString().padLeft(2, '0')}:'
    '${(minuteOfDay % 60).toString().padLeft(2, '0')}';

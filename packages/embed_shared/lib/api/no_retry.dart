/// Lo que falla al cargar no se repite solo: la pantalla lo dice en el momento y ofrece
/// «Reintentar».
///
/// Se pasa como `retry` al `ProviderScope` de cada app y al de sus pruebas. Sin él,
/// Riverpod repite por su cuenta hasta diez veces, durante más de medio minuto, cada carga
/// que falla: también las que el servidor rechaza y no van a cambiar. Mientras tanto, quien
/// espera a que la carga termine se queda esperando, y si la pantalla desaparece recibe un
/// error que nadie recoge.
Duration? noRetry(int retryCount, Object error) => null;

# Reglas extra de R8 para el release (Flutter añade las suyas y las de cada
# librería). Ver docs/publicacion/guia.md, sección "Ofuscación".

# AdMob trae WorkManager 2.7 con Room 2.2.5, cuyas reglas conservan la base de
# datos generada (WorkDatabase_Impl) pero no su constructor. Room la crea por
# reflexión, y sin el constructor la app se cierra al abrir.
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}

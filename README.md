# Bruno · Prueba de reservas

Maqueta de sitio web y panel de reservas para una cantina de pastas en Rosario. **No es el sitio oficial del restaurante.**

- `index.html`: web con formulario de solicitud de reserva.
- `panel.html`: panel del staff (requiere login) con sincronización en vivo.
- `supabase.sql`: tablas y reglas de acceso para Supabase.
- `config.js`: URL y clave pública (anon) del proyecto Supabase. Sin datos, todo funciona en modo demo local.

## Seguridad
- Sólo los usuarios listados en la tabla `public.staff` pueden ver o modificar reservas; estar registrado no alcanza.
- La web anónima sólo puede insertar los campos del formulario (fecha, hora, personas, nombre, notas), como solicitud pendiente.
- Recomendado: desactivar los registros públicos en Supabase → Authentication → Sign In / Providers.

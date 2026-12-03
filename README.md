# PaySafe · Control de fotocopias (con base de datos en la nube)

Versión migrada del archivo `PaySafe · Control de fotocopias (1).html`.

**Antes:** los registros se guardaban solo en `localStorage` (en ese navegador y ese dispositivo).
**Ahora:** los registros se guardan en una base de datos PostgreSQL de **Supabase**, y el HTML se sirve desde **Vercel**. Puedes abrir la web desde cualquier equipo y verá los mismos datos.

## Archivos

| Archivo | Para qué sirve |
|---|---|
| `index.html` | La app completa (sin cambios visuales). |
| `config.js` | Las dos credenciales de Supabase. **Solo editas este archivo.** |
| `supabase/schema.sql` | Crea la tabla `records` y sus permisos. |

## 1. Crear la base de datos en Supabase

1. Entra a https://supabase.com/dashboard y crea un proyecto (plan Free alcanza).
2. Elige una contraseña y una región cercana; espera a que el proyecto esté listo.
3. En el menú izquierdo abre **SQL Editor** → **New query**.
4. Copia todo el contenido de `supabase/schema.sql`, pégalo y pulsa **Run**.
   Debe salir `Success. No rows returned`.
5. Ve a **Project Settings** (índice de engranaje) → **API** y copia:
   - `Project URL` (algo como `https://abcd1234.supabase.co`)
   - `anon public` key (empieza con `eyJ...`)

   > ⚠️ Usa **anon public**. Nunca uses `service_role`: esa clave da acceso total y no debe aparecer en el navegador.

## 2. Conectar la app

Abre `config.js` y rellena:

```js
window.SUPABASE_URL = 'https://abcd1234.supabase.co';
window.SUPABASE_KEY = 'eyJ...';
```

Si dejas las variables vacías, la app sigue funcionando como antes (solo `localStorage`). Esto sirve para probar sin base de datos.

## 3. Subir a Vercel

1. Crea una cuenta en https://vercel.com y conecta tu GitHub (o usa la importación por carpeta).
2. Sube esta carpeta a un repositorio de GitHub.
3. En Vercel: **Add New… → Project** → selecciona el repositorio.
4. Vercel detecta un `index.html` y lo despliega como sitio estático. No hay que configurar Build Command ni variables de entorno.
5. Pulsa **Deploy**. Ya tienes la URL pública.

> No hace falta añadir variables de entorno en Vercel: `config.js` es un archivo estático más. Recuerda que la clave `anon` es pública por diseño; la protección está en las políticas RLS del `schema.sql`.

## Cómo funciona la sincronización

- Al abrir la web, se descargan todos los registros de Supabase y se muestran en el panel **Cuentas**.
- Cada vez que guardas, cobras, abonas, editas o borras, el cambio se envía a Supabase de forma inmediata.
- Si no hay internet, se siguen usando los datos guardados en el dispositivo y aparece un aviso. Al volver a conectarte y recargar, se sincroniza todo.
- **Primera vez:** si ya tenías registros en el `localStorage` de tu navegador, se suben automáticamente a la base de datos (no se pierde nada).
- El informe de Excel, el respaldo JSON y la importación siguen funcionando exactamente igual.

## Seguridad / privacidad

La configuración actual es de **un solo usuario sin login**: cualquiera que tenga la URL de la web (y la clave pública, que va en el código) puede leer y modificar los registros. Para un uso personal está bien.

Si más adelante quieres que solo tú puedas entrar, la opción es activar Supabase Auth (email/contraseña) y cambiar la política `paysafe_all` para que use `auth.uid()` en vez de `to anon`.

## Solución de problemas

- **"No se pudo sincronizar con la nube"**: revisa que la URL y la clave estén bien copiadas en `config.js` y que ejecutaste el `schema.sql`.
- **"using datos guardados en este dispositivo"**: sin conexión o Supabase caído; los cambios se siguen haciendo en local.
- **La tabla no aparece en Supabase**: verifica que ejecutaste el SQL en el proyecto correcto y en el esquema `public`.

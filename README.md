# Piano Piano Café — agenda y reservas

Aplicación web en React + Vite + Supabase. Frontend compuesto por herramientas de código abierto. Publicación recomendada: Cloudflare Pages.

## 1. Base de datos y usuario administrador

1. Crea un proyecto en [Supabase](https://supabase.com/).
2. Abre **SQL Editor** y ejecuta el archivo `supabase/schema.sql` completo.
3. En **Authentication → Users**, crea el usuario `admtreccarichi@gmail.com` con una contraseña segura.
4. Copia el valor **User UID** de ese usuario.
5. En **SQL Editor**, ejecuta `insert into public.cafe_admins(user_id) values ('PEGA-AQUI-EL-UUID');` reemplazando el texto por el UUID copiado.
6. En **Authentication → Settings**, deshabilita los registros públicos (sign ups). El usuario administrador se crea manualmente desde el panel.
7. En **Project Settings → API**, copia Project URL y la clave `anon`/publishable.

**Seguridad:** nunca coloques la clave `service_role`/secret en el frontend. Las políticas RLS limitan la edición de eventos al UUID que agregaste a `cafe_admins`. La clave `anon` es pública y las políticas de la base de datos son las que protegen los datos.

## 2. Configurar y probar localmente

Copia `.env.example` como `.env` y completa:

```env
VITE_SUPABASE_URL=https://TU-PROYECTO.supabase.co
VITE_SUPABASE_ANON_KEY=TU_CLAVE_PUBLICA_ANON
```

Luego ejecuta:

```bash
npm install
npm run dev
```

Vite mostrará una dirección local para abrir la web. El botón **Administrar** abre el acceso del administrador.

## 3. Publicar en Internet con Cloudflare Pages

1. Sube todos los archivos y carpetas de este proyecto al repositorio GitHub.
2. Crea una cuenta en [Cloudflare](https://dash.cloudflare.com/sign-up).
3. Abre **Workers & Pages → Create application → Pages → Connect to Git**.
4. Conecta GitHub y selecciona `pianopianocafe/piano-piano-cafe`.
5. Configura **Build command**: `npm run build` y **Build output directory**: `dist`.
6. En las variables de entorno del proyecto agrega `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY` tanto para producción como para preview, si vas a usar ambos entornos.
7. Inicia el despliegue. Cloudflare mostrará una URL pública terminada en `pages.dev`.

## 4. Funcionalidad actual y límites

- Agenda mensual y listado de eventos publicados.
- Panel para crear, editar, publicar y eliminar eventos.
- Reservas: el botón abre WhatsApp con un mensaje prearmado. No realiza bloqueo de mesas, cobro ni confirmación automática.
- Los datos de demostración están fechados en diciembre de 2026; actualiza los eventos en el panel antes de promocionar la página.
- Los servicios gratuitos tienen límites, condiciones de uso y pueden cambiar. Revisa los paneles de uso de Supabase y Cloudflare.

## Licencias

React (MIT), Vite (MIT), Supabase JS (MIT), date-fns (MIT), lucide-react (ISC). La vista de calendario se implementa con React, sin utilizar funciones de calendario comerciales.

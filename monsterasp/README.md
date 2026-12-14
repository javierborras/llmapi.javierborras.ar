# FreeLLMAPI para MonsterASP

Herramientas para mantener una adaptación de FreeLLMAPI sin modificar el repositorio original. El parche se probó contra el commit `dc8228cd45f498ffe37f20920af480207cc3745e`. Este proyecto no publica ni modifica el sitio automáticamente.

## Preparar una versión

Requisitos: Windows, PowerShell, Git, Node.js 22 o 24 y npm 10 o superior. Abrí PowerShell en esta carpeta y elegí una ruta nueva, con carpeta padre existente:

```powershell
.\prepare.ps1 -Destination "C:\ruta\freellmapi-preparado"
.\build.ps1 -Source "C:\ruta\freellmapi-preparado"
```

El primer script clona el repositorio oficial, fija el commit conocido y valida los parches antes de aplicarlos. Si falla, deja la carpeta para inspección: elegí otra ruta para volver a intentarlo. El segundo ejecuta `npm ci`, las pruebas de hosting y `npm run build`. Los parches quedan sin commit para revisarlos con `git diff`.

Para actualizar, elegí otra carpeta y especificá una etiqueta, rama o SHA confiable:

```powershell
.\prepare.ps1 -Destination "C:\ruta\freellmapi-nueva" -Ref "main"
.\build.ps1 -Source "C:\ruta\freellmapi-nueva"
```

Anotá el SHA mostrado. Si el parche no se aplica, revisá los cambios upstream y adaptá el parche y las pruebas. Que se aplique tampoco garantiza compatibilidad funcional. No reutilices una carpeta que contenga datos o cambios propios.

## Publicar en MonsterASP

El sitio `llmapi.javierborras.ar` también admite publicación directa sin Git deploy. Tras compilar, ejecutá:

```powershell
.\package.ps1 -Source "C:\ruta\freellmapi-preparado" -Destination "C:\ruta\paquete-nuevo"
```

Con Node.js de Windows compatible, el script instala las dependencias de ejecución fijadas en `runtime/package-lock.json`, arma un ZIP y entrega `web.config` por separado. Actualizá ese lock al actualizar dependencias upstream. Subí el ZIP a `/wwwroot`, extraelo allí, movelo a `/private`, y subí `web.config` al final. Conservá los datos bajo `/private/freellmapi`; nunca incluyas la base ni los secretos en el paquete. El ejemplo de `web.config` no guarda logs de depuración.

Variables del sitio: `FREEAPI_HOST_MANAGED_ACL=1`, `FREEAPI_HOSTED_MODE=1`, `FREEAPI_DB_PATH=../private/freellmapi/freeapi.db` y una `ENCRYPTION_KEY` persistente de 64 caracteres hexadecimales. El panel asigna el puerto. La clave de cifrado debe conservarse junto a los respaldos para poder recuperar las credenciales cifradas.

El proveedor documenta que `private` está fuera de la raíz pública, es persistente y está aislada de otros clientes. Confirmá el aislamiento y los respaldos en el plan concreto antes de confiarle datos sensibles. Para el primer acceso, activá temporalmente el log de HttpPlatform en una ubicación privada, obtené el código inicial, creá el usuario y desactivá el log; no expongas el código públicamente.

La carpeta local `docs/privado/` está ignorada por Git para notas de acceso; no es un almacén cifrado. Restringí su acceso y respaldala de forma segura. No publiques credenciales en GitHub.

### Alternativa: Git deploy

1. Revisá los cambios del checkout y subilos a tu propio repositorio o rama de despliegue. No subas `.env`, claves, bases de datos ni `node_modules`. Estos scripts no crean repositorios ni realizan pushes.
2. En Git deploy elegí el repositorio preparado, el `package.json` raíz y **Node.js SSR app**. Configurá el Start command `server/dist/index.js`.
3. Antes de arrancar, configurá las variables de hosting indicadas arriba. No fijes `PORT`. Habilitá HTTPS.
4. Ejecutá Pull latest y Build & publish. MonsterASP compila su propia copia del commit publicado; el build local es una verificación previa y no se transfiere automáticamente.
5. Confirmá con soporte cómo guardar SQLite, WAL/SHM y respaldos en una carpeta privada y persistente. El modo adaptado **no establece ni verifica ACL en Windows**: devuelve fallos para que aparezcan avisos. No lo uses con datos sensibles hasta verificar la protección del proveedor.
6. No reactives el sitio bloqueado hasta que soporte indique cómo evitar el arranque anterior. Después verificá interfaz, cuenta inicial, API, streaming y persistencia tras reinicio y publicación.

La adaptación evita `whoami.exe` e `icacls.exe` en la rutina de permisos y, en modo hosting, evita la detección de proxy del sistema y la consulta de identidad mediante Git. No garantiza que futuras versiones u otras dependencias no ejecuten otros programas. Revisá los cambios de upstream y las políticas de MonsterASP en cada actualización. La versión anterior informó vulnerabilidades en `npm audit`; revisá el informe correspondiente antes de usarla en producción.

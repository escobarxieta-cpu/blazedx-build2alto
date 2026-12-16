# Configurar KeyAuth para External Blazed X

La app valida claves de licencia con la **Client API** de KeyAuth. No requiere un backend propio ni una Seller API Key/owner secret. El Owner ID y el nombre de aplicación se consideran identificadores públicos; nunca agregues secretos de propietario a una app distribuida.

## Valores que debes editar

Abre `ThreeOneOSFive/helpers/KeyAuthLicense.swift` si necesitas cambiar los valores en `KeyAuthConfiguration`. El título de marca que aparece en la interfaz es **𝐄𝐗𝐓𝐄𝐑𝐍𝐀𝐋 𝐁𝐋𝐀𝐙𝐄𝐃 𝐗**, pero el nombre de la aplicación registrado en KeyAuth es **Escobarxieta's Application**; son valores distintos. El Owner ID configurado es el que el propietario compartió previamente.

- `applicationName`: el nombre exacto de la aplicación que registraste en KeyAuth.
- `ownerID`: el Owner ID de esa aplicación.
- `applicationVersion`: la versión que espera tu configuración de KeyAuth. Usa una versión permitida/actual según el panel.

La versión configurada es `1.0`, según lo confirmado por el propietario. No pongas aquí tu *owner secret*, token vendedor ni una clave privada.

## Cómo funciona

1. La pantalla de acceso (en español) aparece antes de la selección de idioma, muestra el encabezado y los colores de la app, y el botón con icono de libro pega la clave que copiaste.
2. La app inicializa una sesión KeyAuth y después valida la clave de licencia.
3. Al validar correctamente, guarda la clave en el Llavero de iOS con acceso limitado a este dispositivo.
4. En aperturas posteriores vuelve a validar con KeyAuth. Si la licencia ya no es válida o no hay conexión, no permite entrar con una autorización guardada sin verificar.
5. En **Configuración → Estado de licencia** se muestra la expiración y los días restantes cuando KeyAuth devuelve la fecha de vencimiento.

De acuerdo con KeyAuth, el primer uso de una licencia sin usar registra un usuario para esa licencia. Revisa las opciones de licencia y autenticación en tu panel antes de entregar claves. La integración usa POST HTTPS a la Client API 1.3.

Para permitir **Force HWID**, la app envía el identificador `identifierForVendor` de iOS en el campo `hwid` al validar la licencia. Si iOS no lo proporciona, conserva un identificador generado en los ajustes locales de la app. Si también activas **HWID Lock**, KeyAuth puede asociar la licencia a ese dispositivo; para usarla en otro iPhone, puede ser necesario restablecer el HWID del usuario en el panel.

## Diagnóstico de `KeyAuth_Invalid`

La primera prueba usó el título de marca como si fuera el nombre de aplicación de KeyAuth y devolvió `KeyAuth_Invalid`. El panel muestra que el nombre registrado es `Escobarxieta's Application`, por lo que el cliente ahora usa ese nombre en la inicialización y validación. El error de inicialización ocurre antes de comprobar la clave; si persiste, confirma que el Owner ID configurado pertenece a esa aplicación. La versión no reconocida se reporta aparte como `invalidver`.

## Compilar

El workflow `.github/workflows/build.yml` compila el target `SupportPatch` para simulador y dispositivo, y crea un IPA sin firma. La compilación no autentica una licencia de KeyAuth; prueba una clave real solo después de confirmar nombre de aplicación y Owner ID en el dashboard. Para distribución, el IPA también necesita firma iOS.

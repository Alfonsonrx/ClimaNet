<p align="center">
  <img src="docs/images/sticker.png" width="360" alt="Sticker de ClimaNet, estación IoT de Santo Tomás: la estación meteorológica con su pantalla, el sensor ultrasónico, el servomotor y un computador que muestra las lecturas">
</p>

<h1 align="center">ClimaNet</h1>

<p align="center">
  <b>Santo Tomás Instituto Profesional</b><br>
  Ingeniería en Informática<br>
  Sede Arica
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white" alt="Flutter 3.44">
  <img src="https://img.shields.io/badge/MQTT-TCP%20%7C%20WSS-660066?logo=mqtt&logoColor=white" alt="MQTT por TCP o WSS">
  <img src="https://img.shields.io/badge/plataformas-Android%20%7C%20Windows%20%7C%20Web-2EA44F" alt="Plataformas: Android, Windows y Web">
</p>

## Qué es ClimaNet

Una estación meteorológica IoT: una placa ESP8266 mide **temperatura**, **humedad** y **distancia**, las muestra en una pantalla LCD y mueve una **compuerta** con un servomotor. La estación publica las lecturas por **MQTT**, y la app ClimaNet (Flutter) las recibe y permite controlar la compuerta.

```text
Estación (ESP8266)  <── MQTT ──>  broker  <── MQTT ──>  App (Android, Windows, navegador)
```

## Qué hace la app

- **Monitoreo en Tiempo Real:** temperatura, humedad y distancia con una etiqueta fácil de leer, la tendencia de temperatura de la última hora y el estado de la compuerta.
- **Compuerta:** estado y ángulo del servo, modo automático o manual, abrir y cerrar, distancia de apertura de 5 a 60 cm, registro de eventos y aviso si la estación no responde.
- **Historial:** gráficos de temperatura y humedad (1 hora, 24 horas y 7 días), mínimo, promedio y máximo, mensajes recibidos y aperturas. Registra lo que llega mientras la app está conectada y lo guarda hasta por 7 días.
- **Conexión:** broker y puerto configurables, estado, latencia y reconexión automática. El estilo Tech muestra además los mensajes MQTT en un terminal.
- **Tópicos editables:** cambia el prefijo y los ocho tópicos si tu estación usa otros.
- **Dos estilos:** Tech (oscuro, por defecto) y Original (claro). Se eligen al final del Panel.
- **Diseño adaptable:** se acomoda desde un celular hasta una ventana ancha.

## Pantallas

<table align="center">
  <tr>
    <td align="center">
      <img src="docs/images/panel-tech.png" width="300" alt="Panel en estilo Tech: fondo oscuro con temperatura, humedad, distancia y compuerta en estilo terminal"><br>
      <b>Tech</b>
    </td>
    <td align="center">
      <img src="docs/images/panel-original.png" width="300" alt="Panel en estilo Original: tarjetas claras con temperatura, humedad, distancia y compuerta"><br>
      <b>Original</b>
    </td>
  </tr>
</table>

## La estación: cargar el sketch

### Componentes y conexiones

| Componente | Conexión en la placa |
|---|---|
| Placa ESP8266 (NodeMCU) | — |
| Sensor de temperatura y humedad DHT11 | Datos en `D5` |
| Sensor de distancia ultrasónico | Trigger en `D6`, Echo en `D7` |
| Servomotor SG90 (compuerta) | Señal en `D8` |
| Pantalla LCD 16×2 I2C | SDA en `D2`, SCL en `D1`, VCC a 5V, GND a GND |

### Pasos

1. Instala **Arduino IDE** y, en las preferencias, agrega esta URL de gestor de placas: `http://arduino.esp8266.com/stable/package_esp8266com_index.json`. Luego instala el paquete **esp8266** desde el gestor de placas.
2. Desde el gestor de librerías instala **PubSubClient**, **DHT sensor library** (con su dependencia **Adafruit Unified Sensor**) y **LiquidCrystal I2C**. `ESP8266WiFi`, `Wire` y `Servo` vienen con el paquete de la placa.
3. En la carpeta `codigo_meteorologico/`, copia `secrets.h.example` con el nombre `secrets.h` y completa estos ajustes:

   | Ajuste | Qué debes poner |
   |---|---|
   | `WIFI_SSID` | El nombre de tu red Wi-Fi (de 2,4 GHz) |
   | `WIFI_PASSWORD` | La clave de esa red |

   Git ignora `secrets.h`: no lo compartas ni lo subas al repositorio.
4. Abre `codigo_meteorologico/codigo_meteorologico.ino`, elige la placa **NodeMCU 1.0 (ESP-12E Module)** y su puerto, y presiona **Subir**.
5. Abre el monitor serie a **115200** baudios. Cuando la estación esté lista verás `Sistema listo.` y luego `Conectado al broker MQTT.`

### Ajustes opcionales en el sketch

- **Sensor DHT22:** cambia `DHT11` por `DHT22`.
- **Pantalla en blanco:** prueba la dirección I2C `0x3F` en lugar de `0x27`.
- **Calibración:** el sketch resta 6,9 °C a la temperatura y suma 8 puntos a la humedad. Ajusta esos valores según tu sensor.
- **Broker y tópicos:** el sketch usa `broker.emqx.io`, puerto `1883`, y tópicos que empiezan con `climanet/`.

> [!WARNING]
> El broker es público: cualquier persona que conozca los tópicos puede leer las lecturas y enviar órdenes a la compuerta.

## Cómo ejecutar la app

Necesitas [Flutter](https://docs.flutter.dev/get-started/install) estable con Dart 3.12 o superior (Flutter 3.44) y Git. Revisa tu instalación con `flutter doctor`. Dentro de la carpeta del proyecto:

```sh
flutter pub get
```

### Android

Requiere el SDK de Android (se instala con Android Studio) y un equipo con la depuración USB activada.

```sh
flutter run          # instala y abre la app en el equipo conectado
flutter build apk    # genera el APK en build/app/outputs/flutter-apk/
```

### Windows

En un computador con Windows y Visual Studio con la carga de trabajo **Desarrollo para el escritorio con C++**:

```sh
flutter run -d windows
flutter build windows
```

### Navegador

Con Chrome instalado:

```sh
flutter run -d chrome
flutter build web --release --no-web-resources-cdn
```

La versión compilada queda en `build/web`; publícala con cualquier servidor de archivos estáticos.

### Conectar la app con la estación

En **Conexión**, usa el mismo broker que la estación (`broker.emqx.io`) y presiona **Conectar**:

| Dónde corre la app | Puerto | Valor inicial |
|---|---|---|
| Android y Windows (TCP) | `1883` | Parte con `broker.hivemq.com`: **cámbialo** |
| Navegador (WSS) | `8084` | Ya viene configurado |

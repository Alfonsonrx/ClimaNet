#include <ESP8266WiFi.h>
#include <PubSubClient.h>
#include <DHT.h>
#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <Servo.h>
#include "secrets.h"  // WIFI_SSID y WIFI_PASSWORD; copiar secrets.h.example

/*
Pinout LCD I2C
LCD   Node
Vcc   5V
GND   GND
SDA   D2
SCL   D1 
*/

// ---- Pines ----
#define DHTPin D5          // Sensor DHT11 o DTH22
#define trigPin D6         // Trigger ultrasónico
#define echoPin D7         // Echo ultrasónico
#define servoPin D8        // Servo SG90

// ---- Objetos ----
DHT dht(DHTPin, DHT11);    // Cambiar a sensor DHT22 si corresponde
LiquidCrystal_I2C lcd(0x27, 16, 2); //Cambiar a dirección 0x3F si corresponde
WiFiClient espClient;
PubSubClient client(espClient);
Servo servo;

// ---- Configuración WiFi y MQTT ----
const char* ssid = WIFI_SSID;
const char* password = WIFI_PASSWORD;
const char* mqttServer = "broker.emqx.io";
const int mqttPort = 1883;

// ---- Tópicos MQTT ----
const char* topicTemperatura = "climanet/temperatura";
const char* topicHumedad = "climanet/humedad";
const char* topicDistancia = "climanet/distancia";
const char* topicServoAngulo = "climanet/angulo";
const char* topicServoEstado = "climanet/estado";
const char* topicModo = "climanet/compuerta/modo";      // auto | manual (retenido, desde la app)
const char* topicSet = "climanet/compuerta/set";        // abrir | cerrar (solo en manual)
const char* topicUmbral = "climanet/compuerta/umbral";  // 5..60 cm (retenido, desde la app)

// ---- Umbral para accionar el servomotor (lo cambia la app en topicUmbral) ----
float distanciaUmbral = 7.0; // cm

// Modo manual: la regla de distancia no mueve el servo, solo topicSet
bool modoManual = false;

// Ángulo actual del servomotor
int anguloServo = 0;

void setup() {
  Serial.begin(115200);

  // LCD
  lcd.init();
  lcd.backlight();
  lcd.setCursor(0, 0);
  lcd.print("Inicializando...");

  // DHT
  dht.begin();

  // Ultrasónico
  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);

  // Servo
  servo.attach(servoPin);
  servo.write(anguloServo); // posición inicial 0°

  // WiFi
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(1000);
    Serial.println("Conectando a WiFi...");
  }

  // MQTT
  client.setServer(mqttServer, mqttPort);
  client.setCallback(callback);

  Serial.println("Sistema listo.");
  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("WiFi conectado");
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();

  // Leer temperatura y humedad
  float rawHumidity = dht.readHumidity();
  float rawTemperature = dht.readTemperature();

  // Leer distancia
  float distancia = leerDistancia();

  if (isnan(rawHumidity) || isnan(rawTemperature)) {
    Serial.println("Error en sensor DHT");
    lcd.clear();
    lcd.setCursor(0, 0);
    lcd.print("Error lectura DHT");
  } else {
    // Calibración de Offset
    float temperatura = rawTemperature - 6.9;
    float humedad = rawHumidity + 8.0;

    // Publicar por MQTT datos ambientales
    client.publish(topicTemperatura, String(temperatura, 1).c_str());
    client.publish(topicHumedad, String(humedad, 1).c_str());
    client.publish(topicDistancia, String(distancia, 1).c_str());

    // ---- Control del servo según distancia ----
    if (!modoManual && distancia >= 0) {
      moverServo((distancia < distanciaUmbral) ? 179 : 0);
    }

    // Mostrar en Serial datos
  Serial.printf("Temp: %.1f C, Hum: %.1f %%, Dist: %.1f cm, Servo: %d°, Estado: %s\n",
              temperatura, humedad, distancia, anguloServo,
              (anguloServo == 179) ? "Abierto" : "Cerrado");

    // Mostrar en LCD datos
    lcd.setCursor(0, 0);
    lcd.print("T:");
    lcd.print(temperatura, 1);
    lcd.print((char)223); // símbolo de grado
    lcd.print("C H:");
    lcd.print(humedad, 1);
    lcd.print("%");

    lcd.setCursor(0, 1);
    lcd.print("D:");
    if (distancia < 0) {
      lcd.print("Err");
    } else {
      lcd.print(distancia, 1);
      lcd.print("cm ");
    }
    lcd.print("S:");
    lcd.print(anguloServo);
    lcd.print((char)223); // símbolo de grado
  }

  atenderMqtt(2000); // en vez de delay(2000): los mensajes de la app se leen al momento
}

void reconnect() {
  while (!client.connected()) {
    Serial.println("Conectando al broker MQTT...");
    if (client.connect("NodeMCU1")) {
      Serial.println("Conectado al broker MQTT.");
      client.subscribe(topicModo);
      client.subscribe(topicSet);
      client.subscribe(topicUmbral);
      publicarServo(); // el estado retenido vuelve a coincidir tras un reinicio
      atenderMqtt(1500); // recibir modo/umbral retenidos antes de aplicar la regla de distancia
    } else {
      Serial.print("Fallo, rc=");
      Serial.print(client.state());
      Serial.println(" intentando en 5 segundos...");
      delay(5000);
    }
  }
}

// ---- Atender MQTT durante ms milisegundos ----
// client.loop() lee un solo paquete por llamada; con una llamada cada 2 s el modo
// retenido llegaba tarde tras conectar y la regla de distancia corría como en auto.
void atenderMqtt(unsigned long ms) {
  unsigned long inicio = millis();
  while (millis() - inicio < ms) {
    client.loop();
    delay(10);
  }
}

// ---- Servo: mover y publicar (retenido) solo si cambia ----
void moverServo(int nuevoAngulo) {
  if (nuevoAngulo == anguloServo) return;
  anguloServo = nuevoAngulo;
  servo.write(anguloServo);
  publicarServo();
}

void publicarServo() {
  const char* estado = (anguloServo == 179) ? "Abierto" : "Cerrado";
  client.publish(topicServoAngulo, String(anguloServo).c_str(), true);
  client.publish(topicServoEstado, estado, true);

  // Mostrar letra en LCD según estado
  lcd.setCursor(15, 1); // última columna del LCD
  lcd.print((anguloServo == 179) ? "A" : "C");
}

// ---- Mensajes de la app: modo, set, umbral ----
void callback(char* topic, byte* payload, unsigned int length) {
  String msg;
  for (unsigned int i = 0; i < length; i++) msg += (char)payload[i];
  msg.trim();
  msg.toLowerCase();

  if (strcmp(topic, topicModo) == 0) {
    if (msg == "auto") modoManual = false;
    else if (msg == "manual") modoManual = true;
  } else if (strcmp(topic, topicSet) == 0) {
    if (!modoManual) return; // en auto manda la distancia
    if (msg == "abrir") moverServo(179);
    else if (msg == "cerrar") moverServo(0);
  } else if (strcmp(topic, topicUmbral) == 0) {
    // número entero 5..60, como lo envía la app; otra cosa se ignora
    if (msg.length() == 0 || msg.length() > 2) return;
    for (unsigned int i = 0; i < msg.length(); i++) {
      if (!isDigit(msg[i])) return;
    }
    int n = msg.toInt();
    if (n >= 5 && n <= 60) distanciaUmbral = n;
  }
}

// ---- Función para leer distancia ----
float leerDistancia() {
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);
  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);

  long duracion = pulseIn(echoPin, HIGH, 30000); // timeout de 30ms
  float distancia = duracion * 0.034 / 2;

  if (distancia == 0 || distancia > 400) {
    return -1.0; // fuera de rango
  }
  return distancia;
}

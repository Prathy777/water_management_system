/*
  Smart Water Management System - IoT Sensor Node
  VIVA MODE - EXPLANATION COMMENTS INCLUDED
  
  What this code does:
  1. Reads analog data from the Water Level Sensor (Pin A0).
  2. Converts the 0-1023 analog value into a 0-100% water level.
  3. Controls a Relay (Pin D7) to turn the water motor ON/OFF based on water level.
  4. Triggers a Buzzer (Pin D8) if water drops below a critical threshold (20%).
  5. Formats the data as a JSON string and sends it over Serial to the ESP8266.
  
  Data Flow: Sensor -> Arduino (A0) -> Calculations -> JSON -> Serial -> ESP8266 -> Cloud
*/

// --- PIN DEFINITIONS ---
const int WATER_SENSOR_PIN = A0; // Analog pin for reading water sensor
const int RELAY_PIN = 7;         // Digital pin D7 for Relay (Motor control)
const int BUZZER_PIN = 8;        // Digital pin D8 for Buzzer (Critical Alert)

// --- THRESHOLDS ---
const int TANK_EMPTY_VAL = 0;    // Analog reading when tank is bone dry
const int TANK_FULL_VAL = 650;   // Analog reading when tank is completely full (Depends on sensor depth)
const int CRITICAL_PERCENT = 20; // Trigger buzzer at 20%
const int AUTO_ON_PERCENT = 30;  // Turn motor ON automatically at 30%
const int AUTO_OFF_PERCENT = 80; // Turn motor OFF automatically at 80%

// --- STATE VARIABLES ---
int waterLevelPercent = 0;
bool isMotorOn = false;

void setup() {
  // Start serial communication at 9600 baud rate (for ESP8266 comms & Debugging)
  Serial.begin(9600);
  
  // Set pin modes
  pinMode(WATER_SENSOR_PIN, INPUT);
  pinMode(RELAY_PIN, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);
  
  // Initial state: Motor OFF, Buzzer OFF
  digitalWrite(RELAY_PIN, LOW);
  digitalWrite(BUZZER_PIN, LOW);
  
  Serial.println("System Initialized...");
}

void loop() {
  // 1. READ SENSOR DATA
  // The sensor returns a value between 0 (dry) and 1023 (fully submerged)
  int sensorValue = analogRead(WATER_SENSOR_PIN);
  
  // 2. CONVERT TO PERCENTAGE
  // We map the raw analog value to a 0-100 percentage.
  // Formula used internally by map(): (val - in_min) * (out_max - out_min) / (in_max - in_min) + out_min
  waterLevelPercent = map(sensorValue, TANK_EMPTY_VAL, TANK_FULL_VAL, 0, 100);
  
  // Constrain to 0-100 just in case reading exceeds calibration
  waterLevelPercent = constrain(waterLevelPercent, 0, 100);
  
  // 3. MOTOR AUTO-CONTROL LOGIC
  // If water drops below 30%, turn motor ON
  if (waterLevelPercent <= AUTO_ON_PERCENT && !isMotorOn) {
    digitalWrite(RELAY_PIN, HIGH); // Assuming active-high relay
    isMotorOn = true;
  }
  // If water rises above 80%, turn motor OFF
  else if (waterLevelPercent >= AUTO_OFF_PERCENT && isMotorOn) {
    digitalWrite(RELAY_PIN, LOW);
    isMotorOn = false;
  }
  
  // 4. CRITICAL BUZZER LOGIC
  // Sound alarm if water is critically low
  if (waterLevelPercent <= CRITICAL_PERCENT) {
    digitalWrite(BUZZER_PIN, HIGH);
  } else {
    digitalWrite(BUZZER_PIN, LOW);
  }
  
  // 5. SEND DATA TO ESP8266/APP (JSON FORMAT)
  // We format a JSON string so the Cloud/Flutter app can easily parse it.
  Serial.print("{\"wing\":\"Wing A\",");
  Serial.print("\"level\":");
  Serial.print(waterLevelPercent);
  Serial.print(",");
  Serial.print("\"motor\":");
  Serial.print(isMotorOn ? "true" : "false");
  Serial.println("}");
  
  // Wait 5 seconds before next reading (Simulating stable real-time interval)
  delay(5000);
}

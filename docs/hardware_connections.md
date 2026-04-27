# Hardware Connection Guide
## Smart Water Management System - IoT Node

This document outlines the exact hardware wiring required to connect the physical sensors and microcontrollers.

### Components Required
- 1x Arduino Uno (Microcontroller)
- 1x ESP8266 ESP-01 (WiFi Module)
- 1x Analog Water Level Sensor
- 1x 5V Relay Module (Single Channel)
- 1x Active Buzzer
- Jumper Wires (M-M, M-F)
- Breadboard
- Power Supply (5V for Arduino, 3.3V for ESP8266)

---

### 1. Water Level Sensor -> Arduino
The analog water sensor measures the resistance of the water. Deeper water = lower resistance = higher analog reading.

| Sensor Pin | Arduino Pin | Notes |
| :--- | :--- | :--- |
| **VCC** (Power) | **5V** | Powers the sensor. |
| **GND** (Ground) | **GND** | Completes the circuit. |
| **AO** (Analog Out)| **A0** | Reads analog voltage (0-1023). |

---

### 2. Relay Module -> Arduino (Motor Control)
The relay controls the high-voltage water pump. We use a digital pin to switch it ON/OFF.

| Relay Pin | Arduino Pin | Notes |
| :--- | :--- | :--- |
| **VCC** (Power) | **5V** | Powers the relay coil. |
| **GND** (Ground) | **GND** | Completes the circuit. |
| **IN** (Signal) | **D7** | High = Motor ON, Low = Motor OFF (Depends on Active High/Low relay). |

*(WARNING: High voltage side of relay connects to the physical pump. DO NOT touch while plugged into mains!)*

---

### 3. Active Buzzer -> Arduino (Critical Alert)
The buzzer sounds a physical alarm if the water reaches critical levels (< 20%).

| Buzzer Pin | Arduino Pin | Notes |
| :--- | :--- | :--- |
| **Positive (+)** | **D8** | Drives the buzzer. |
| **Negative (-)** | **GND** | Completes the circuit. |

---

### 4. ESP8266 WiFi Module -> Arduino (Cloud Comms)
The ESP8266 sends the sensor data to the Firebase/API via WiFi.

| ESP8266 Pin | Arduino Pin | Notes |
| :--- | :--- | :--- |
| **VCC** | **3.3V** | ESP8266 MUST use 3.3V. 5V will fry it! |
| **GND** | **GND** | Common ground. |
| **CH_PD** | **3.3V** | Chip enable (Pull high). |
| **TX** | **RX (D2)** | SoftwareSerial RX. |
| **RX** | **TX (D3)** | SoftwareSerial TX. |

*(Note: Use a logic level converter or voltage divider on the Arduino TX -> ESP8266 RX line to drop 5V to 3.3V).*

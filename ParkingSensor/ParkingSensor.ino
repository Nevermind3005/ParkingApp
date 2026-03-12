const int trigPins[3] = {2, 5, 8};
const int echoPins[3] = {3, 6, 9};
const float OCCUPIED_THRESHOLD_CM = 10.0; // Car detected if closer than 10cm

void setup() {
  Serial.begin(9600);
  for (int i = 0; i < 3; i++) {
    pinMode(trigPins[i], OUTPUT);
    pinMode(echoPins[i], INPUT);
  }
}

float readDistanceCm(int trigPin, int echoPin) {
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);
  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);
  long duration = pulseIn(echoPin, HIGH, 30000);
  if (duration == 0) return -1;
  return duration * 0.034 / 2;
}

void loop() {
  Serial.print("{\"sensors\":[");
  for (int i = 0; i < 3; i++) {
    float distance = readDistanceCm(trigPins[i], echoPins[i]);
    bool occupied = (distance > 0 && distance < OCCUPIED_THRESHOLD_CM);
    Serial.print("{\"id\":");
    Serial.print(i + 1);
    Serial.print(",\"occupied\":");
    Serial.print(occupied ? "true" : "false");
    Serial.print("}");
    if (i < 2) Serial.print(",");
  }
  Serial.println("]}");
  delay(500);
}
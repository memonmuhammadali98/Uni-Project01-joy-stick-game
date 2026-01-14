void setup() {
  Serial.begin(9600);        // Initialize serial communication
  pinMode(2, INPUT_PULLUP);  // Joystick button (SW)
}

void loop() {
  int xValue = analogRead(A0);       // Read X-axis value(connect it to X on Joystick)
  int yValue = analogRead(A1);       // Read Y-axis value
  int buttonState = digitalRead(2);  // Read button state (pressed or not)

  // Send data to Processing in a format: X,Y,Button
  Serial.print(xValue);
  Serial.print(",");
  Serial.print(yValue);
  Serial.print(",");
  Serial.println(buttonState);

  delay(10);  // Small delay for stability
}
% Same as roverTesting.m, but the servo turns the opposite way
% Device Setup - Run to setup device from start, should be limited for running on Arduino
clear all;
% Confirm Device Serial info is correct, prior to script run
a = arduino('/dev/cu.usbmodem21401', 'Nano33IoT', 'Libraries', {'MotorCarrier', 'I2C'}); % Flashs Arduino with necessary software and libraries
carrier = motorCarrier(a);
dcmLeft = dcmotor(carrier,'M2');
dcmRight = dcmotor(carrier,'M1');
s = servo(carrier,3);
dcmLeft.Speed = 0.25;
dcmRight.Speed = -0.25;
start(dcmLeft);
start(dcmRight);
pause(3);
stop(dcmLeft);
stop(dcmRight);

% Servo positions run from 0 to 1 (0 to 180 degrees).
% Using (1 - position) mirrors the angle, so the servo turns the opposite way.
servoPos = 0.45;                 % Same position used in roverTesting.m
writePosition(s, 1 - servoPos);  % Reversed: 1 - 0.45 = 0.55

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
writePosition(s,0.45);

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright"}
%---

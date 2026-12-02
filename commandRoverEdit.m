% Device Setup - Run to setup device from start, should be limited for running on Arduino
clear all;
% Confirm Device Serial info is correct, prior to script run
a = arduino('/dev/cu.usbmodem21401', 'Nano33IoT', 'Libraries', {'MotorCarrier', 'I2C'}); % Flashs Arduino with necessary software and libraries
carrier = motorCarrier(a);
dcmLeft = dcmotor(carrier,'M2');
dcmRight = dcmotor(carrier,'M1');
s = servo(carrier,3);

% Initialize the HuskyLens I2C connection
huskyLens = device(a, 'I2CAddress','0x32');

% Program Setup Command
close all;
clc;
%t = tcpip('172.31.172.77',25000);
%t.ByteOrder = 'littleEndian';
%t1 = tcpip('172.31.172.77',25001);
%t1.ByteOrder = 'littleEndian';

speedLimits = 0.50; % Max speed of motors, should adjust to better fit test environment
preciseMovement = 0.0025; % Variable to change step changes to Movement to align with object
stopWidth = 180; % Change to reflect where object fills as much of the camera screen as possible given rover
forkPosDown = 0;
forkPosUp = 1;

dcmLeft.Speed = 0;
dcmRight.Speed = 0;
start(dcmLeft);
start(dcmRight);
writePosition(s, forkPosDown);

% Initialize the HuskyLens data

reqData = uint8([0x55, 0xAA, 0x11, 0x00, 0x21, 0x31]);

pause(10); % Adjust to allow for time to disconnect rover from laptop if needed 

beginningTime = tic;
whileEnabled = 1;
while whileEnabled == 1 % Change 100 to value that allows for all tasks to preform
    
    % Request current Camera Data from HuskyLens
    write(huskyLens, reqData);

    % Read the INFO header 
    info = read(huskyLens, 16, 'uint8');
    foundColor = false; % Stores value for when the HuskeyAI camera does find an object with color matching that as taken before the script runs
    xCenter = 160; % HuskeyLens AI camera has width of 320×240, this represents half of the total width
    colorWidth = 0;
    % 
    numData = double(info(6)) + 256 * double(info(7));
    for k = 1:numData
        allData = read(huskyLens, 16, 'uint8');
        
        xObjectCenter = double(allData(6))  + 256 * double(allData(7));
        yObjectCenter = double(allData(8))  + 256 * double(allData(9));

        camWidth   = double(allData(10)) + 256 * double(allData(11));
        camColorID = double(allData(14)) + 256 * double(allData(15));
        %fprintf('X: %3d, Y: %3d | Size: %dx%d\n', ...
        %   xObject, yObject, width, height);
        if camColorID == 1 && camWidth > 0
            foundColor = true;
            colorWidth = camWidth;
            xCenter = xObjectCenter;
        end
    end

    if foundColor && colorWidth < stopWidth
        errorX = xCenter - 160;
            if abs(errorX) < 10
                error = 0;
            end

        turnValue = preciseMovement * errorX;
        dcmLeft.Speed = max(-1, min(1, speedLimits + turnValue));
        dcmRight.Speed = max(-1, min(1, -speedLimits + turnValue));

    elseif foundColor && colorWidth >= stopWidth
        dcmLeft.Speed = 0;
        dcmRight.Speed = 0;
        writePosition(s, forkPosUp);
    else
        dcmLeft.Speed = 0;
        dcmRight.Speed = 0;
    end
    pause(0.1);
    if toc(beginningTime) > 120
        whileEnabled = 0;
        break;
    end
end
dcmLeft.Speed = 0;
dcmRight.Speed = 0;
writePosition(s, forkPosDown);

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":5.8}
%---

% Do not modify these

% hardware properties
encoder_steps           = 720;
wheel_radius			= 0.021;    % [m]
V_supply                = 7.2;      % [V]

% load calibration files
load('GyroAccScaling.mat');
load('OffsetData.mat');
load('EquOffset.mat');


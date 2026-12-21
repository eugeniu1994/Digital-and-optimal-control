clear;
close;
clc;

%% modify this as needed
% but keep the names of the variables as they are or define them in your
% own scripts

% NOTICE: 0.005 or 1/200Hz is the fastest sampling time for the sensors
T_s			= 1/200;

%% PID gains
% A working set is not unique. As a rough guide, reasonable values usually
% lie in these ranges - pick your own combination and fine-tune on the robot:
%   Kd_p : -250 to -600
%   Kd_i :   0  to -2
%   Kd_d : -0.5 to -3
% (These are only a guide, not a tuned answer. Do NOT use the pidtune values.)

%Kd_p =  -400;
%Kd_i = -1;
%Kd_d = -1.5;


Kd_p = -300;
Kd_i = -2;
Kd_d = -3;



%% DO NOT MODIFY THIS!
% This script sets some hardware parameters and loads your calibration
LoadRobotParameters

%%If there is any problem with balancing, manually change this for making
%%it smooth
%equ_offset = 0.02; % 0;
equ_offset = 0.053; 

equ_offset = -0.045;

fprintf('Kd_p:     %.4f s\n', Kd_p);
fprintf('Kd_i:     %.4f s\n', Kd_i);
fprintf('Kd_d:     %.4f s\n', Kd_d);


% %--------------------------------------------------------------------------
% Discrete plant: coefficients are in powers of z^-1
num = [-0.0007517007043, 0.0007517007043];
den = [1, -2.1934681713, 1.3846911218, -0.1918705135];

Gz = tf(num, den, T_s, 'Variable', 'z^-1');

% Tune a PID controller for the discrete plant
C = pidtune(Gz, 'PID');
% Kd_p = C.Kp;
% Kd_i = C.Ki;
% Kd_d = C.Kd;
% fprintf('Kd_p:     %.4f s\n', Kd_p);
% fprintf('Kd_i:     %.4f s\n', Kd_i);
% fprintf('Kd_d:     %.4f s\n', Kd_d);
% Standard negative-feedback connection: C*Gz / (1 + C*Gz)
T = feedback(C*Gz, 1);
T_open = feedback(Gz, 1);
disp('Tuned PID controller:')
C
 
disp('Closed-loop poles:')
p = pole(T)
abs_p = abs(p);

disp('Pole magnitudes:')
disp(abs_p)
if ~isstable(T)
     error('The tuned closed loop is unstable; step-response times are undefined.')
end

Ecl = minreal(feedback(1, C*Gz));
if isstable(Ecl)
    ess = 27000 / (27000 + 156.71*C.Ki)
    ess_check = dcgain(Ecl)
else
    disp('The error response is unstable; no finite steady-state error.')
end

% Step-response measurements
info = stepinfo(T);
fprintf('Rise time:     %.4f s\n', info.RiseTime);
fprintf('Overshoot:     %.2f %%\n', info.Overshoot);
fprintf('Settling time: %.4f s\n', info.SettlingTime);
%disp('Plant poles:');       disp(pole(Gz))
%disp('Plant zeros:');       disp(zero(Gz))

% figure
% step(T_open, 'DisplayName', ' open-loop response')
% grid on
% title('open-loop step response with pidtune PID')
% xlabel('Time (s)')
% ylabel('Output')
% legend(' open-loop response', 'Location', 'best')
% %--------------------------------------
% 
% figure
% step(T, 'DisplayName', 'PID closed-loop response')
% grid on
% title('Closed-loop step response with pidtune PID')
% xlabel('Time (s)')
% ylabel('Output')
% legend('PID closed-loop response', 'Location', 'best')
% %--------------------------------------
% 
% [y, t] = step(T, 0:0.005:0.20);
% 
% figure
% stairs(t, squeeze(y), 'LineWidth', 1.5)
% hold on
% plot(t, squeeze(y), 'o', 'MarkerSize', 4)
% grid on
% xlabel('Time (s)')
% ylabel('Output')
% legend('Held output', 'Sample values', 'Location', 'best')
% %--------------------------------------------------------------------------
% 
% figure
% step(Gz)
% grid on
% legend('Plant G(z)', 'Location', 'best')
% title('Unit-step responses')
% 
% [y, t] = step(T, 0:T_s:0.05);
% disp(table(t(:), squeeze(y), 'VariableNames', {'Time_s','Output'}))
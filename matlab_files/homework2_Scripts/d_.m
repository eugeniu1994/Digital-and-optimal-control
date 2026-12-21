clear; clc; close all;

%% Sampling time
Ts = 0.005;

%% Continuous-time plant - provided
num_s = [-156.71, 0];
den_s = [1, 843.36, -63.07, -2.70e4];

G_s = tf(num_s, den_s, 'Variable', 's');

%% PID gains - found with pidtune
C = pidtune(G_s, 'PID')

Kp = C.Kp
Ki = C.Ki
Kd = C.Kd

%the ones found for discrete plant
% Kp = 918;
% Ki = 5900;
% Kd = 8.7;

%% Continuous-time PID controller
C_s = pid(Kp, Ki, Kd);

%% Continuous-time closed-loop transfer function
%disp('Continuous-time closed-loop transfer function:')
Hcl_s = feedback(C_s * G_s, 1);

%% Continuous-time poles and stability
p_s = pole(Hcl_s);
disp('Continuous-time closed-loop poles:');
disp(p_s);
fprintf('Continuous-time stable: %d\n', isstable(Hcl_s));


%% Continuous-time analytical final value
yss_s = (156.71 * Ki) / (27000 + 156.71 * Ki);
ess_s = 1 - yss_s;

fprintf('Continuous analytical final value: %.8f\n', yss_s);
fprintf('Continuous analytical steady-state error: %.8f\n', ess_s);

% Final values via FVT (formal)
%yinf_cont = dcgain(Hcl_s)          % = G(0)

%% Backward-difference discrete plant
num_z = [-0.0007517007043, 0.0007517007043];
den_z = [1, -2.1934681713,  1.3846911218, -0.1918705135];

G_z = tf(num_z, den_z, Ts, 'Variable', 'z^-1');

%% PID gains - found with pidtune
Kp = 918;
Ki = 5900;
Kd = 8.7;
C_z = pid(Kp, Ki, Kd, 0, Ts, ...
          'IFormula', 'ForwardEuler', 'DFormula', 'ForwardEuler');
%% Discrete-time closed-loop transfer function
%disp('Discrete-time closed-loop transfer function:');
Hcl_z = feedback(C_z * G_z, 1);
fprintf('Discrete-time stable: %d\n', isstable(Hcl_z));

%% Analytical discrete final value
yss_z = (156.71 * Ki) / (27000 + 156.71 * Ki);
ess_z = 1 - yss_z;

fprintf('Discrete analytical final value: %.8f\n', yss_z);
fprintf('Discrete analytical steady-state error: %.8f\n', ess_z);

%% Plot step responses
t = 0:Ts:1;

figure;

subplot(2,1,1);
step(Hcl_s, t, 'LineWidth', 2);
yline(yss_s, '--', 'Analytical final value'); % Analytical final value
grid on;
title('Continuous-time closed-loop response');
ylabel('Output y(t)');

subplot(2,1,2);
step(Hcl_z, t, 'LineWidth', 2);
yline(yss_z, '--', 'Analytical final value'); % Analytical final value
grid on;
title('Backward-difference discrete closed-loop response');
xlabel('Time (s)');
ylabel('Output y[k]');

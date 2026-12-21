clear; clc; close all;

%% Sampling time and fixed PID gains
Ts = 0.005;

Kp = 918;
Ki = 5900;
Kd = 8.7;

%% Continuous-time plant and PID
G_s = tf([-156.71, 0], [1, 843.36, -63.07, -27000]);

C_s = pid(Kp, Ki, Kd);

% Reduce the exact pole-zero cancellation at s = 0.
Hcl_s = minreal(feedback(C_s * G_s, 1));

%% Backward-difference discrete plant
% Use the original coefficients to avoid rounding errors.
num_z = [-31342, 31342] / 41694786;
den_z = [41694786, -91456186, 57734400, -8000000] ...
        / 41694786;

G_z = tf(num_z, den_z, Ts, 'Variable', 'z^-1');

%% Discrete PID: same gains, Forward Euler representation
C_z = pid(Kp, Ki, Kd, 0, Ts, ...
          'IFormula', 'ForwardEuler', ...
          'DFormula', 'ForwardEuler');

% Reduce the exact pole-zero cancellation at z = 1.
Hcl_z = minreal(feedback(C_z * G_z, 1));

%% Poles and stability of the reduced output transfer functions
disp('Continuous closed-loop poles:');
disp(pole(Hcl_s));

disp('Discrete closed-loop poles:');
disp(pole(Hcl_z));

stable_s = isstable(Hcl_s);
stable_z = isstable(Hcl_z);

fprintf('Continuous output response stable: %d\n', stable_s);
fprintf('Discrete output response stable:   %d\n', stable_z);

%% Algebraic zero-frequency limits
gain_formula = 156.71*Ki / (27000 + 156.71*Ki);

fprintf('\nAnalytical zero-frequency gain: %.8f\n', gain_formula);
fprintf('Continuous DC gain:             %.8f\n', dcgain(Hcl_s));
fprintf('Discrete DC gain:               %.8f\n', dcgain(Hcl_z));

% DC gain is a step final value only when convergence is established.
if stable_s
    yss_s = dcgain(Hcl_s);
    fprintf('Continuous final output: %.8f\n', yss_s);
    fprintf('Continuous final error:  %.8f\n', 1 - yss_s);
else
    fprintf(['Continuous response is unstable: ', ...
             'no finite final value; FVT does not apply.\n']);
end

if stable_z
    yss_z = dcgain(Hcl_z);
    fprintf('Discrete final output: %.8f\n', yss_z);
    fprintf('Discrete final error:  %.8f\n', 1 - yss_z);
else
    fprintf(['Discrete response is unstable: ', ...
             'no finite final value; FVT does not apply.\n']);
end

%% Compute responses
% Short continuous interval to show the rapid instability.
t_s = linspace(0, 0.01, 1001);
[y_s, t_s] = step(Hcl_s, t_s);

% Longer discrete interval to show convergence.
t_z = 0:Ts:1.5;
[y_z, t_z] = step(Hcl_z, t_z);

%% Plot
figure('Color', 'w');

subplot(2,1,1);
plot(t_s, squeeze(y_s), 'b', 'LineWidth', 1.5);
hold on;
yline(1, ':k', 'Reference');
grid on;
title('Continuous closed loop: unstable');
xlabel('Time (s)');
ylabel('y(t)');

subplot(2,1,2);
stairs(t_z, squeeze(y_z), 'b', 'LineWidth', 1.5);
hold on;
yline(1, ':k', 'Reference');

if stable_z
    yline(yss_z, '--r', ...
          sprintf('Final value = %.4f', yss_z));
end

grid on;
title('Discrete closed loop: convergent output');
xlabel('Time (s)');
ylabel('y[k]');

exportgraphics(gcf, 'final_plot.png', 'Resolution', 300);
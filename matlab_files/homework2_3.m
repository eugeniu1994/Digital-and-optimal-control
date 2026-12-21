clear; close all; clc;

Ts = 1/200;

% MinSeg plant
s = tf('s');
G = -156.71*s / ...
    (s^3 + 843.36*s^2 - 63.07*s - 27000);

% Ideal PID controller
Kp = -300;
Ki = -2;
Kd = -3;
C = Kp + Ki/s + Kd*s;

% Continuous closed loop: standard negative feedback
Hcl = minreal(feedback(C*G, 1));

% Impulse-invariant discretization of the closed loop
Hcl_d = c2d(Hcl, Ts, 'impulse');

disp('Continuous closed-loop poles:');
disp(pole(Hcl));

disp('Discrete closed-loop poles:');
disp(pole(Hcl_d));

% Apply the final-value theorem only when valid
if isstable(Hcl) && isstable(Hcl_d)
    y_final_c = dcgain(Hcl);
    y_final_d = dcgain(Hcl_d);

    fprintf('Continuous final value: %.8f\n', y_final_c);
    fprintf('Discrete final value:   %.8f\n', y_final_d);
    fprintf('Difference:             %.8e\n', ...
        abs(y_final_c - y_final_d));
else
    fprintf(['No finite final value: the supplied closed loops ', ...
        'are unstable.\n']);
end

% Unit-step responses
t = (0:Ts:15)';
yc = squeeze(step(Hcl, t));
yd = squeeze(step(Hcl_d, t));

figure;
plot(t, yc, 'b-', 'LineWidth', 1.5);
hold on;
plot(t, yd, 'r--', 'LineWidth', 1.3);
yline(1, 'k:', 'Unit reference');
grid on;
xlabel('Time (s)');
ylabel('Output');
title('MinSeg closed-loop unit-step responses');
legend('Continuous', 'Discrete: impulse invariance', ...
    'Unit reference', 'Location', 'best');
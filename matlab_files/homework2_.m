clear; close all
Ts = 0.005;
s = tf('s');
z = tf('z', Ts);

% Continuous plant
G = -156.71*s / (s^3 + 843.36*s^2 - 63.07*s - 2.70e4);
G;
% Backward-difference discretization: s = (z-1)/(z*Ts)
sb = (z - 1)/(z*Ts);
Gd = minreal(-156.71*sb / (sb^3 + 843.36*sb^2 - 63.07*sb - 2.70e4));
Gd;
% Final values via FVT (formal)
yinf_cont = dcgain(G)          % = G(0)
yinf_disc = evalfr(Gd, 1)      % = Gd(1)

% % Stability check (FVT validity)
% p_cont = pole(G)
% p_disc = pole(Gd), abs(p_disc)

% Step responses
t_end = 1;                      % response grows ~e^(5.68 t), keep window short
[yc, tc] = step(G, t_end);
[yd, td] = step(Gd, t_end);

f = figure;
plot(tc, yc, 'LineWidth', 1.4); hold on
stairs(td, yd, '--', 'LineWidth', 1.2)
grid on
xlabel('Time (s)'); ylabel('y')
legend('Continuous G(s)', 'Discrete G_d(z), backward difference, T_s = 0.005 s', ...
       'Location', 'best')
title('Unit step response of the MinSeg plant')
exportgraphics(f, 'q2f_step.png', 'Resolution', 300)
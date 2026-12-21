%% plot_lqr_results.m
% Plots x_w, theta_b and v_m logged with 'To Workspace' blocks
% (Save format: Structure With Time) from lqr_lqe_robot.slx in external mode,
% and exports PNG figures.
%
% Assumed To Workspace variable names: x_w, theta_b, v_m  (edit if different)

% --- get the logged signals, whether they are in 'out' or loose in the workspace ---
if exist('res_x_w','var')                 % variables written straight to the workspace
    xw = res_x_w;      th = res_theta_b;      vm = res_v_m;
else                                  % stored inside the SimulationOutput 'out'
    xw = out.res_x_w;  th = out.res_theta_b;  vm = out.res_v_m;
end

t_xw = xw.time;  y_xw = squeeze(xw.signals.values);
t_th = th.time;  y_th = squeeze(th.signals.values);
t_vm = vm.time;  y_vm = squeeze(vm.signals.values);

% --- units: set this to match where you tapped res_theta_b ---
theta_logged_in_degrees = false;   % signals inside the Controller subsystem are in radians
if ~theta_logged_in_degrees
    y_th = rad2deg(y_th);           % plot in degrees either way
end

% --- LQR / estimator parameters (taken from the workspace) ---
% run lqr_lqe_parameters.m first so Kd, Q, R, K_obs, T_s exist
lqr_str = sprintf('LQR: f_s = %.0f Hz', 1/T_s);

f4 = figure(4); clf;
tiledlayout(3,1,'TileSpacing','compact');
nexttile; plot(t_xw, y_xw, 'LineWidth', 1.2); grid on; ylabel('x_w (m)');
title(lqr_str);
nexttile; plot(t_th, y_th, 'LineWidth', 1.2); grid on; ylabel('\theta_b (deg)');
nexttile; plot(t_vm, y_vm, 'LineWidth', 1.2); grid on; ylabel('v_m (V)');
xlabel('Time (s)');

lqr_str = sprintf('LQR: f_s = %.0f Hz', 1/T_s);
f4 = figure(4); clf;
tiledlayout(3,1,'TileSpacing','compact');
nexttile; plot(t_xw, y_xw, 'LineWidth', 1.2); grid on; ylabel('x_w (m)');
ylim([-0.2 0.2]);
title(lqr_str);
nexttile; plot(t_th, y_th, 'LineWidth', 1.2); grid on; ylabel('\theta_b (deg)');
ylim([-10 10]);
nexttile; plot(t_vm, y_vm, 'LineWidth', 1.2); grid on; ylabel('v_m (V)');
ylim([-20 20]);
xlabel('Time (s)');




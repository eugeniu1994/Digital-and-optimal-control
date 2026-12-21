clear;
close;
clc;

% default K_obs = 0.5, you can choose but K_obs must be greater than 0.5.
% Ideally, donot change this. If you change it, justify it in the report.
K_obs   =   0.8;  %    = 0.5;

%% modify this as needed
% but keep the names of the variables as they are or define them in your
% own scripts

% NOTICE: 0.005 or 1/200 is the fastest sampling time for the sensors. We
% actually found the best sampling rate for this exercise. For making it
% even more smooth, probably you can change it.
T_s			= 1/70


%T_s			= 1/60; %goes worse
%T_s			= 1/80; %goes worse


% -- uncomment and define these variables or set them from your scripts --
% continuous State-space model
%A = 
%B =
%C = 
%D = 
%sys_cont
A = [0,       1,      0,      0;
    0, -773.79,  -6.57,  16.25;
    0,       0,      0,      1;
    0, 3313.24,  63.07, -69.58];
B = [0; -36.60; 0; 156.71];
C = [1, 0, 0, 0;
    0, 0, 1, 0];
D = zeros(2,1);
sys_cont = ss(A,B,C,D);


% discretizing the continuous state-space model
%sys_d = 
%Ad = 
%Bd = 
%Cd = 
sys_d = c2d(sys_cont,T_s, 'zoh');
format long g
[Ad,Bd,Cd, Dd] = ssdata(sys_d);

fprintf('Ad = [%s];\n', mat2str_rows(Ad));
fprintf('Bd = [%s];\n', mat2str_rows(Bd));

% finding LQR gain (Kd)
%Q = 
%R =
%[Kd,S,P] = 
%   Q penalises states [x_w  dx_w  theta_b  dtheta_b], 
% R penalises v_m

Q = diag([100, 1, 1000, 1]);
R = 1;


[Kd, S, P] = dlqr(Ad, Bd, Q, R);   % u_k = -Kd*x_k ;  P = eig(Ad - Bd*Kd)

fprintf('Kd = [%s]\n', num2str(Kd, '%9.4f'));
fprintf('closed-loop poles:\n'); disp(P);
fprintf('max |pole| = %.4f  (inside unit circle: %d)\n', max(abs(P)), all(abs(P) < 1));
eig(Ad - Bd*Kd)

%% Simulation 
%Simulation of the discrete closed loop x(k+1) = (Ad - Bd*Kd) x(k)
x0    = [0; 0; deg2rad(5); 0];
t_end = 3;

R2         = 100*R;                     % second design: same Q, R*100
[Kd2, ~, P2] = dlqr(Ad, Bd, Q, R2);
fprintf('Kd (100R) = [%s]\n', num2str(Kd2, '%9.4f'));
fprintf('closed-loop poles (100R):\n'); disp(P2);

% output y = [theta_b; v_m]
Cy = [0 0 1 0];
sys_cl1 = ss(Ad - Bd*Kd,  zeros(4,1), [Cy; -Kd ], zeros(2,1), T_s);
sys_cl2 = ss(Ad - Bd*Kd2, zeros(4,1), [Cy; -Kd2], zeros(2,1), T_s);
[y1, t1] = initial(sys_cl1, x0, t_end);
[y2, t2] = initial(sys_cl2, x0, t_end);

figure('Name','LQR closed-loop simulation');
subplot(2,1,1);
stairs(t1, rad2deg(y1(:,1)), 'LineWidth', 1.2); hold on;
stairs(t2, rad2deg(y2(:,1)), 'LineWidth', 1.2); grid on;
ylabel('\theta_b [deg]'); legend('Q, R', 'Q, 100R');
title('Discrete closed loop, x_0 = [0 0 5^\circ 0]^T');
subplot(2,1,2);
stairs(t1, y1(:,2), 'LineWidth', 1.2); hold on;
stairs(t2, y2(:,2), 'LineWidth', 1.2); grid on;
ylabel('v_m = -L_d x_k [V]'); xlabel('t [s]');
legend('Q, R', 'Q, 100R');



%% DO NOT MODIFY THIS!
% This script sets some hardware parameters and loads your calibration
LoadRobotParameters

%You can modify this if you need
equ_offset=0;
%equ_offset = 0.035


% %% 
% f_list = [70, 60, 80];        % [stable, lower threshold, upper threshold]  <-- EDIT
% 
% % Must match the KalmanFilter block
% Q_k = diag([1e-4, 1e-2, 1e-5, 0.05]);
% R_k = diag([0.01, 0.01]);
% 
% sys_c = ss(A, B, C, zeros(2,1));
% 
% for f = f_list
%     Ts_i = 1/f;
%     sys_di      = c2d(sys_c, Ts_i, 'zoh');
%     [Ad_i, Bd_i, Cd_i] = ssdata(sys_di);
% 
%     % --- LQR ---
%     [Kd_i, ~, Pc] = dlqr(Ad_i, Bd_i, Q, R);
% 
%     % --- steady-state Kalman gain (same recursion as the Simulink block) ---
%     Pk = 0.01*eye(4);
% for it = 1:5000
%     Pp   = Ad_i*Pk*Ad_i' + Q_k;
%     Ld_i = Pp*Cd_i' / (Cd_i*Pp*Cd_i' + R_k);
%     Pk   = (eye(4) - Ld_i*Cd_i)*Pp;
% end
% Po = eig(Ad_i - Ld_i*Cd_i);
% 
% % --- full loop as implemented in Simulink ---
% Mfull  = full_loop(Ad_i, Bd_i, Cd_i, Kd_i, Ld_i, K_obs, Ts_i, 0);
% Mdelay = full_loop(Ad_i, Bd_i, Cd_i, Kd_i, Ld_i, K_obs, Ts_i, 1);
% Pf = eig(Mfull);  Pd = eig(Mdelay);
% 
% fprintf('\n================  f = %g Hz  (T_s = %.5f s)  ================\n', f, Ts_i);
% fprintf('Kd = [%s]\n', num2str(Kd_i, '%9.3f'));
% fprintf('Ld =\n'); disp(Ld_i);
% fprintf('controller poles eig(Ad-Bd*Kd):  |z| = %s\n', num2str(abs(Pc).', '%7.4f'));
% fprintf('   as continuous s = ln(z)/Ts:   %s\n', num2str(log(Pc(abs(Pc)>1e-9)).'/Ts_i, '%9.2f'));
% fprintf('observer poles eig(Ad-Ld*Cd):    |z| = %s\n', num2str(abs(Po).', '%7.4f'));
% fprintf('full loop (K_obs=%.2f):           max|z| = %.4f  -> %s\n', ...
%     K_obs, max(abs(Pf)), stab(Pf));
% fprintf('full loop + 1-sample delay:      max|z| = %.4f  -> %s\n', ...
%     max(abs(Pd)), stab(Pd));
% 
% fprintf('\n%% --- paste into KalmanFilter block for %g Hz ---\n', f);
% fprintf('Ad = [%s];\n', mat2str_rows(Ad_i));
% fprintf('Bd = [%s];\n', mat2str_rows(Bd_i));
% end
% 
% %% ---------- local functions ----------
% function M = full_loop(Ad, Bd, Cd, Kd, Ld, k, Ts, delay)
% % States: plant x (4), observer memory z (4), previous measurements y_prev (2)
% % [+ previous command u_prev (1) if delay = 1]
% D  = [1 0; 1/Ts 0; 0 1; 0 1/Ts];        % [x_w, dx_w, th, dth] from y_k
% Dp = [0 0; -1/Ts 0; 0 0; 0 -1/Ts];      % finite-difference memory term
% n  = 10 + delay;
% Ix = [eye(4), zeros(4, n-4)];
% Xh = [(1-k)*D*Cd, k*eye(4), (1-k)*Dp, zeros(4, delay)];   % x_hat_k
% U  = -Kd*Xh;                                               % commanded u_k
% M  = zeros(n);
% if delay
%     M(1:4,:) = Ad*Ix + Bd*[zeros(1,10), 1];   % plant gets u_{k-1}
%     M(11,:)  = U;
% else
%     M(1:4,:) = Ad*Ix + Bd*U;
% end
% M(5:8,:)   = Ad*Xh + Bd*U + Ld*(Cd*Ix - Cd*Xh);
% M(9:10,:)  = Cd*Ix;
% end
% 
% function s = stab(p)
% if max(abs(p)) < 1, s = 'stable'; else, s = 'UNSTABLE'; end
% end
% 
function s = mat2str_rows(M)
rows = cell(size(M,1),1);
for r = 1:size(M,1)
    rows{r} = strjoin(arrayfun(@(v) sprintf('%.16g', v), M(r,:), 'UniformOutput', false), ', ');
end
s = strjoin(rows, ';\n      ');
end
 

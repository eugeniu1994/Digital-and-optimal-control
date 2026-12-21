clear;
close;
clc;

% default K_obs = 0.5, you can choose but K_obs must be greater than 0.5.
% Ideally, do not change this. If you change it, justify it in the report.
K_obs = 0.5;

%% Modify this as needed
% but keep the names of the variables as they are or define them in your
% own scripts

% NOTICE: 0.005 or 1/200 is the fastest sampling time for the sensors
%T_s	= 
T_s = 0.005;                         % 200 Hz                                                                                                                                                                           

% -- uncomment and define these variables or set them from your scripts --

% continuous State-space model
%A = 
%B =
%C = 
%D = 
A = [0,       1,      0,      0;
     0, -773.79,  -6.57,  16.25;
     0,       0,      0,      1;
     0, 3313.24,  63.07, -69.58];
B = [0; -36.60; 0; 156.71];
C = [1, 0, 0, 0;
     0, 0, 1, 0];
D = zeros(2,1);
% open loop poles
%sys_cont = 
%open_loop_poles = 

sys_cont = ss(A,B,C,D);
open_loop_poles = eig(A);
open_loop_poles 

%%% selecting closed loop poles for pole-placement method (controller)
%newcontrol_poles_cont = 

% discretizing the continuous state-space model
%sys_d = 
sys_d = c2d(sys_cont,T_s, 'zoh');

% mapping selected controller poles to discrete-domain
%newcontrol_poles_d = 

% discrete state-space model matrices
%Ad = 
%Bd = 
%Cd = 
[Ad,Bd,Cd] = ssdata(sys_d); 
%test for Reachability and observability (added new)

Wc = ctrb(Ad,Bd);
Wo = obsv(Ad,Cd);

rank_Wc = rank(Wc)
rank_Wo = rank(Wo)

Ctheta = [0, 0, 1, 0];
Wo_theta = obsv(Ad,Ctheta);
rank_Wo_theta = rank(Wo_theta)

%% Controller pole placement

% Controller poles chosen with LQR (dlqr), then imposed with place().
% Bryson's rule: Q = diag(1/x_max^2), R = 1/u_max^2
%   x_w max   = 0.3 m   (allowed wheel drift)
%   theta max = 0.2 rad (allowed tilt)
%   v_m max   = 7 V     (just below V_supply = 7.2 V)
%   velocities not penalised (they are noisy numerical derivatives)
% Result: fast motor pole stays ~-843, unstable +5.68 and integrator 0 move
% to about -9.8, -3.2, -1.1 rad/s. Peak v_m ~7 V for a 5 deg initial tilt.
stable_poles = sort(real(open_loop_poles(real(open_loop_poles) < 0)));
p_fast = stable_poles(1)
p_slow = stable_poles(2)

Q_lqr = diag([1/0.3^2, 0, 1/0.2^2, 0]);
R_lqr = 1/7^2;
[K_lqr,~,lqr_poles_d] = dlqr(Ad,Bd,Q_lqr,R_lqr);   % discrete LQR
lqr_poles_d = sort(lqr_poles_d);
newcontrol_poles_cont = (log(lqr_poles_d)/T_s).'   % map back to s-plane for report

newcontrol_poles_d = exp(newcontrol_poles_cont*T_s);

%p_discrete_mapped = exp(open_loop_poles*T_s)
%p_discrete_direct = eig(Ad)

% discrete time state-feedback gain using pole-placement
%Kd = 
% for v_m,k = -Kd*x_k with predicted -Kd*xhat_k.
Kd = place(Ad,Bd,newcontrol_poles_d);   % = K_lqr (same poles, SISO -> unique gain)
disp('Kd from place vs K_lqr:'); disp([Kd; K_lqr]);

%% Full-order predictor observer pole placement

%%% selecting closed loop poles for pole-placement method (observer)
%newobserver_poles_cont = 

% mapping selected controller poles to discrete-domain
%newobserver_poles_d =
% full observer gain using pole-placement
%Ld = 

% Observer: keep the fast motor pole, other poles 3x faster than the LQR
% controller poles so the estimate converges before the controller reacts,
% but not so fast that sensor noise is amplified. (All distinct, since
% place() allows multiplicity at most rank(Cd) = 2.)
newobserver_poles_cont = [p_fast, 3*newcontrol_poles_cont(2:4)];   % 3x faster than LQR controller poles

newobserver_poles_d = exp(newobserver_poles_cont*T_s);
Ld = place(Ad',Cd',newobserver_poles_d)';

% xhat(k+1) = Ad*xhat(k) + Bd*v_m(k) + Ld*(y(k)-Cd*xhat(k)).
controller_poles_check = eig(Ad-Bd*Kd)
observer_poles_check = eig(Ad-Ld*Cd)
assert(all(abs(controller_poles_check) < 1), 'Controller is unstable.');
assert(all(abs(observer_poles_check) < 1), 'Observer is unstable.');

%% the report
disp('Continuous open-loop poles:'); disp(sort(open_loop_poles));
disp('Discrete open-loop poles:'); disp(sort(eig(Ad)));
fprintf('T_s = %.6f s; sampling frequency = %.1f Hz\n',T_s,1/T_s);
fprintf('rank(Wc) = %d; rank(Wo) = %d; rank(Wo_theta) = %d\n', ...
    rank_Wc,rank_Wo,rank_Wo_theta);
disp('Ad ='); disp(Ad);
disp('Bd ='); disp(Bd);
disp('Cd ='); disp(Cd);
disp('Controller continuous and discrete pole pairs:');
disp([newcontrol_poles_cont(:),newcontrol_poles_d(:)]);
disp('Observer continuous and discrete pole pairs:');
disp([newobserver_poles_cont(:),newobserver_poles_d(:)]);
disp('Kd (controller) ='); disp(Kd);
disp('Ld (observer) ='); disp(Ld);
disp('Actual controller poles:'); disp(sort(controller_poles_check));
disp('Actual observer poles:'); disp(sort(observer_poles_check));

%% Simulation over 3 seconds

t = (0:T_s:3)';
x0 = [0; 0; 5*pi/180; 0];
xhat0 = zeros(4,1);

% Case (i): exact state feedback. Outputs: [theta_b; v_m].
Acl_feedback = Ad-Bd*Kd;
Ccl_feedback = [Ctheta; -Kd];
sys_feedback = ss(Acl_feedback,zeros(4,1), Ccl_feedback,zeros(2,1),T_s);
[y_feedback,t_feedback,x_feedback] = initial(sys_feedback,x0,t);

% Case (ii): observer feedback. Augmented state: z = [x; xhat].
Acl_observer = [Ad,     -Bd*Kd;
                Ld*Cd,  Ad-Bd*Kd-Ld*Cd];
Ccl_observer = [Ctheta,     zeros(1,4);
                zeros(1,4), -Kd];
sys_observer = ss(Acl_observer,zeros(8,1), Ccl_observer,zeros(2,1),T_s);
[y_observer,t_observer,z_observer] = initial(sys_observer,[x0; xhat0],t);

x_observer = z_observer(:,1:4);
xhat_observer = z_observer(:,5:8);
estimation_error = x_observer-xhat_observer;


figure('Color','w','Name','MinSeg pole placement');
subplot(2,1,1);
plot(t_feedback,y_feedback(:,1)*180/pi,'b-','LineWidth',1.5);
hold on;
plot(t_observer,y_observer(:,1)*180/pi,'r--','LineWidth',1.5);
grid on;
xlim([0,3]);
ylabel('\theta_b (deg)');
legend('State feedback','Observer feedback','Location','best');
title('Initial tilt = 5 deg; observer initial estimate = zero');

subplot(2,1,2);
stairs(t_feedback,y_feedback(:,2),'b-','LineWidth',1.5);
hold on;
stairs(t_observer,y_observer(:,2),'r--','LineWidth',1.5);
grid on;
xlim([0,3]);
xlabel('Time (s)');
ylabel('v_m (V)');
legend('State feedback','Observer feedback','Location','best');
print(gcf,'minseg_pole_placement_simulation','-dpng','-r180');

fprintf('Peak |v_m|, state feedback: %.6f V\n',max(abs(y_feedback(:,2))));
fprintf('Peak |v_m|, observer feedback: %.6f V\n',max(abs(y_observer(:,2))));
fprintf('Final theta_b, state feedback: %.8f deg\n',y_feedback(end,1)*180/pi);
fprintf('Final theta_b, observer feedback: %.8f deg\n',y_observer(end,1)*180/pi);


%% DO NOT MODIFY THIS!
% This script sets some hardware parameters and loads your calibration
LoadRobotParameters

%% Balance-angle (equ_offset) tuning
% Video test: robot stood upright but slowly rolled away in one direction
% -> the "upright" angle is slightly wrong, so the controller keeps driving
% to hold a small tilt. Fix by trimming equ_offset in steps of 0.01 rad.
%   Increasing equ_offset makes the robot lean FORWARD (project_basics 6.2).
%   Robot rolls FORWARD  -> make equ_offset_trim more negative (-0.01, -0.02 ...)
%   Robot rolls BACKWARD -> make equ_offset_trim more positive (+0.01, +0.02 ...)
% Re-run this script and redeploy after every change.
if exist('equ_offset','var')
    fprintf('equ_offset from EquOffset.mat = %.4f rad\n', equ_offset);
end
equ_offset_base = -0.04;     % value used in the video test
equ_offset_trim = -0.01;         % <-- tune this: 0.01 steps
equ_offset = equ_offset_base + equ_offset_trim;
fprintf('equ_offset USED = %.4f rad (%.2f deg)\n', equ_offset, equ_offset*180/pi);

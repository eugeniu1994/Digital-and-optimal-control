%% Part 1: Modeling the MinSeg Robot

% Initialize MinSeg Parameter Values:
mp  = 0.285;    % Pendulum Mass (Kg)
mw  = 0.025;    % Wheel Mass (Kg)
Jp  = 0.0010;   % Pendulum Inertia (Kg-m^2)
Jw  = 0.0013;   % Wheel Inertia (Kg-m^2)
rw  = 0.022;    % Wheel Radius (m)
l   = 0.1;      % Pendulum Length (m)
c   = 0.0001;   % Rotational Damping (Nms/rad)
kt  = 0.3;      % Torque Constant (Nm/A)
kb  = 0.3;      % Back-EMF Constant (Vs/rad)
R   = 5;        % Coil Resistance (Ohms)
g   = 9.81;     % Gravitational Acceleration (m/s^2)

% Define Linearized Matrix Equations (1.4):
% M: System's Inertia
M = [((Jw/(rw))+rw*mw+rw*mp) (rw*mp*l);
    (mp*l) (Jp+(mp*(l^2)))];

% C: System's Damping
C = [((c/rw)+((kt*kb)/(R*rw))) (-c-(kt*kb/R));
    ((-c/rw)-((kt*kb)/(R*rw))) (c+(kt*kb/R))];

% K: System's Stiffness
K = [0 0; 
    0 (-mp*g*l)];

% F: Input Coefficient Vector
F = [(kt/R); 
    (-kt/R)];

% Convert Matrix Equation to State-Space (1.5):
A = [zeros(2) eye(2); 
    -inv(M)*K -inv(M)*C];
B = [zeros([2 1]); 
    inv(M)*F];

% Check eigenvalues of A and values of B (1.6):
eig(A)  % [0;6.9;-6.0;-38]
B       % [0;0;1.14;-24.01]

% Simulate State-Space System in Simulink (1.7):
sim('Sim_1.slx')

Css = [eye(4)];
Dss = zeros([4 1]);

q0 = [0;pi/60;0;0];

figure(1);
subplot(2,2,1)
pos = y(:,1);
plot(t,pos);
xlabel('Time (sec)'); ylabel('Position (m)'); title('Pos vs Time'); 

subplot(2,2,2)
ang = y(:,2);
plot(t,ang);
xlabel('Time (sec)'); ylabel('Angle (rad)'); title('Angle vs Time'); 

subplot(2,2,3)
vel = y(:,3);
plot(t,vel);
xlabel('Time (sec)'); ylabel('Velocity (m/s)'); title('Vel vs Time'); 

subplot(2,2,4)
angVel = y(:,4);
plot(t,angVel);
xlabel('Time (sec)'); ylabel('Angular Vel (rad/s)'); title('Ang Vel vs Time'); 

% Is the open-loop system stable? 
% The system is not stable - the robot will eventually tip over completely.
%
% Can you relate the directions of x and theta to the physics of the system
% when you leave the robot from a small initial angle?
%
% Assuming the angle (theta) is postiive counterclockwise, the position (x)
% will move towards the right - meaning right is positive for position.
%


%% Part 2: Designing a Full-State Feedback Controller

% Use Ackerman's Method to place eigenvalues at desirable locations (2.1)
P_des = [-9 -9 -9 -9];
K_acker = acker(A,B,P_des)

A_CL = (A-B*K_acker);
Sys_CL = ss(A_CL,B,Css,Dss);

Eig_acker = eig(A_CL)


% Simulation of response for varing degrees (2.2, 2.3)
for i = 2.5:2.5:10
    % Simulate Initial Condition of i Degrees (2.5, 5.0, 7.5, 10 degrees)
    x0 = [0; (i*pi/180); 0; 0];

    % Plot System Response
    figure; 
    subplot(2,1,1);
    [y,t,x] = initial(Sys_CL,x0);
    plot(t,x,'linewidth',1.5);
    xlabel('Time [s]'); ylabel('States');
    titleString = sprintf('Closed-loop System, Ackerman (init. %.2g deg.)',i)
    title(titleString);
    legend('Pos [m]','Ang. Pos. [rad]','Vel. [m/s]','Ang. Vel. [rad/s]')
    
    % Plot Voltage Response, Ensure system doesn't exceed 5V
    subplot(2,1,2);
    u = -K_acker*x';
    plot(t,u,'linewidth',1.5)
    xlabel('Time [s]'); ylabel('Input Voltage (V)'); 
end


%% Part 3: Designing a Linear Quadratic Regulator (LQR)

% Utilize "LQR" Function to get K (Feedback Gain Vector) (3.1)
Q = [10 0 0 0;
    0 5000 0 0;
    0 0 10 0;
    0 0 0 50];
R = 1;
K_LQR = lqr(A,B,Q,R)

A_CL = (A-B*K_LQR);
Sys_CL_LQR = ss(A_CL,B,Css,Dss);

Eig_LQR = eig(A_CL)

% Simulation of response for varing degrees
for i = 2.5:2.5:10
    % Simulate Initial Condition of i Degrees (2.5, 5.0, 7.5, 10 degrees)
    x0 = [0; (i*pi/180); 0; 0];

    % Plot System Response
    figure;
    subplot(2,1,1);
    [y,t,x] = initial(Sys_CL_LQR,x0);
    plot(t,x,'linewidth',1.5);
    xlabel('Time [s]'); ylabel('States'); 
    titleString = sprintf('Closed-loop System, LQR (init. %.2g deg.)',i);
    title(titleString)
    legend('Pos [m]','Ang. Pos. [rad]','Vel. [m/s]','Ang. Vel. [rad/s]')

    % Plot Voltage Response, Ensure system doesn't exceed 5V
    subplot(2,1,2);
    u = -K_LQR*x';
    plot(t,u,'linewidth',1.5)
    xlabel('Time [s]'); ylabel('Input Voltage (V)');
end


%% Part 4: Implement the Feedback Controller

% Check to see what happens if you use the same weights for x and theta.
% Can your controller still be stable? How can you justify the results?
%
% Using x and theta both weights of 1 results in a too slow reaction when
% the angle has a lot of error. Thus, we require a greater weight of theta
% for a stable controller.

% Plot System Response
t_final = (0:0.03:29.25)';

figure;
hold on
plot(t_final((1:667),1),x_4_Final((1:667),1),'linewidth',1);
plot(t_final((1:667),1),Theta_4_Final((1:667),1),'linewidth',1);
plot(t_final((1:667),1),x_dot_4_Final((1:667),1),'linewidth',1);
plot(t_final((1:667),1),Theta_dot_4_Final((1:667),1),'linewidth',1);
xlabel('Time [s]'); ylabel('States'); 
title('MinSeg Robot Response (Pos, Ang., Ang. Vel., Vel.)')
legend('Pos [m]','Ang. Pos. [rad]','Vel. [m/s]','Ang. Vel. [rad/s]')    
hold off

% Plot Voltage Response, Ensure system doesn't exceed 5V
figure;
plot(t_final((1:667),1),v_Final((1:667),1),'linewidth',1.5)
title('MinSeg Robot Response (Input Voltage)')
xlabel('Time [s]'); ylabel('Input Voltage (V)');
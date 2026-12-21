%% MinSeg model and discrete LQR controller
clearvars;

%% Physical parameters
mp = 0.285;
mw = 0.025;
Jp = 0.0010;
Jw = 0.0013;
rw = 0.022;
l  = 0.1;
c  = 0.0001;
kt = 0.3;
kb = 0.3;
Rm = 5;
g  = 9.81;

%% Continuous model
M = [Jw/rw + rw*mw + rw*mp, rw*mp*l;
    mp*l,                    Jp + mp*l^2];

C = [ c/rw + kt*kb/(Rm*rw), -c - kt*kb/Rm;
    -c/rw - kt*kb/(Rm*rw),  c + kt*kb/Rm];

Kg = [0, 0;
    0, -mp*g*l];

F = [ kt/Rm;
    -kt/Rm];

A = [zeros(2), eye(2);
    -(M\Kg),  -(M\C)];

B = [zeros(2,1);
    M\F];

%% Verify model
assert(rank(ctrb(A,B)) == 4, ...
    "The MinSeg model is not controllable.");

%% Discrete controller
Ts = 0.01;       % 100 Hz controller
Q  = diag([10, 5000, 10, 50]);
Ru = 1;

sysC = ss(A,B,eye(4),zeros(4,1));
sysD = c2d(sysC,Ts,'zoh');

Ad = sysD.A;
Bd = sysD.B;

Kd = dlqr(Ad,Bd,Q,Ru);

fprintf("Discrete LQR gain:\n");
disp(Kd);

fprintf("Closed-loop discrete poles:\n");
disp(eig(Ad-Bd*Kd));

%% Estimator settings
tauComplementary = 0.5;
alphaComplementary = ...
    tauComplementary/(tauComplementary + Ts);

betaVelocity = 0.85;

%% Actuator limits
VmaxInitial = 1.0;  % Start low while robot is on stand
VmaxNormal  = 5.0;

fallAngle = deg2rad(25);
enableAngle = deg2rad(5);

%% References
xReference = 0;
thetaTrim  = 0;     % Calibrate later
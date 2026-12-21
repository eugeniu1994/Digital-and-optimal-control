% Homework 6 -- Adaptive cruise control with MPC (Matlab, quadratic programming with quadprog)
%
% An ego car follows a lead car driving at constant speed.
%   state  x = [e; v]  with  e = d - D_REF   (gap error [m])
%                            v = v_lead - v_ego  (relative speed [m/s])
%   input  u = a_ego  (acceleration of the ego car [m/s^2])
%   model  x_{k+1} = A x_k + B u_k        (sampling time Ts, lead speed constant)
% MPC problem solved at every step (X = [x_1; ...; x_N], U = [u_0; ...; u_{N-1}]):
%   min  sum_{j=1}^{N} x_j' Q x_j + R sum_{j=0}^{N-1} u_j^2
%   s.t. x_{j+1} = A x_j + B u_j,   A_MIN <= u_j <= A_MAX,   d_j >= D_MIN
%
% Fill in the places marked TODO (all inside the local functions at the end).
% The plots for all six cases are produced automatically.
% Requires the Optimization Toolbox (quadprog).

clear; clc; close all;

% check that quadprog (Optimization Toolbox) is available
if ~exist('quadprog', 'file')
    error('quadprog not found: the Optimization Toolbox is required.');
end

%% parameters
P.Ts = 1;                                % sampling time [s]
P.A  = [1 P.Ts; 0 1];
P.B  = [-P.Ts^2/2; -P.Ts];
P.Q  = diag([1 10]);                     % state weight
P.R  = 200;                              % input weight
P.A_MIN = -3;  P.A_MAX = 2;              % acceleration limits [m/s^2]
P.D_REF = 30;  P.D_MIN = 15;             % desired and minimum gap [m]
P.E_MIN = P.D_MIN - P.D_REF;             % gap constraint in terms of e
P.x0 = [-10; -5];                        % initial gap 20 m, closing at 5 m/s
P.T_SIM = 25;                            % number of simulation steps
cases = [10 1; 10 0; 5 1; 5 0; 3 1; 3 0];          % [N, gap constraint (1 = on, 0 = off)]

%% run all cases
xs = cell(size(cases, 1), 1);  us = xs;
for c = 1:size(cases, 1)
    [xs{c}, us{c}] = run_case(cases(c, 1), logical(cases(c, 2)), P);
end

%% plots
col = struct('n10', [0 0.447 0.741], 'n5', [0.85 0.325 0.098], 'n3', [0.466 0.674 0.188]);
figure;
for c = 1:size(cases, 1)
    if cases(c, 1) == 10, cc = col.n10; elseif cases(c, 1) == 5, cc = col.n5; else, cc = col.n3; end
    if cases(c, 2), ls = '-'; else, ls = '--'; end
    t = P.Ts*(0:size(xs{c}, 2)-1);  tu = P.Ts*(0:numel(us{c})-1);
    subplot(3,1,1); hold on; plot(t, P.D_REF + xs{c}(1, :), ls, 'Color', cc);
    subplot(3,1,2); hold on; plot(t, xs{c}(2, :), ls, 'Color', cc);
    subplot(3,1,3); hold on; stairs(tu, us{c}, ls, 'Color', cc);
end
subplot(3,1,1); yline(P.D_MIN, 'r:'); yline(P.D_REF, 'g:'); ylabel('gap d_k [m]'); grid on;
legend('N = 10, with gap constraint', 'N = 10, without gap constraint', ...
       'N = 5, with gap constraint', 'N = 5, without gap constraint', ...
       'N = 3, with gap constraint', 'N = 3, without gap constraint', ...
       'minimum gap', 'desired gap', 'Location', 'northoutside', 'NumColumns', 3);
subplot(3,1,2); ylabel('relative speed v_k [m/s]'); grid on;
subplot(3,1,3); yline(P.A_MIN, 'r:'); yline(P.A_MAX, 'r:');
ylabel('acceleration u_k [m/s^2]'); xlabel('time [s]'); grid on;
sgtitle('Adaptive cruise control with MPC');

%% local functions
function [xs, us] = run_case(N, use_gap, P)
    % Simulate the MPC closed loop for horizon N. Returns states xs and inputs us.

    % 1) prediction matrices
    % TODO 1: matrices such that X = Phi*x0 + Gam*U  (X = [x_1; ...; x_N])
    Phi = [];     % size (2N x 2)
    Gam = [];     % size (2N x N)

    % 2) QP data:  min 1/2 U'HU + g'U,  lba <= Acon*U <= uba
    % TODO 2: cost matrix H (independent of x0) and the constraint matrix Acon.
    % Hint: the gap error e_j is every second row of X (rows 1, 3, 5, ...).
    Qbar = [];    % size (2N x 2N)
    H    = [];    % size (N x N)
    Acon = [];    % size (N x N)

    % 3) closed-loop simulation
    x = P.x0;  xs = x;  us = [];
    for k = 1:P.T_SIM
        % TODO 4: MPC input for the current state and plant update x_{k+1} = A x_k + B u_k
        u = [];
        x = [];
        us(end+1) = u;      %#ok<AGROW>
        xs(:, end+1) = x;   %#ok<AGROW>
    end
end

function u0 = mpc_input(x, H, Acon, Gam, Phi, Qbar, N, use_gap, P)
    % Solve the QP for the measured state x and return the first input u_0.
    % TODO 3: g, the bounds on U (lbx, ubx) and the bounds on Acon*U (lba, uba).
    % If use_gap is false the gap constraint must be inactive.
    g = [];
    lbx = [];  ubx = [];
    lba = [];  uba = [];
    U  = solve_qp(H, g, Acon, lba, uba, lbx, ubx);
    u0 = U(1);                        % only the first input is applied
end

%% QP solver
function U = solve_qp(H, g, Acon, lba, uba, lbx, ubx)
    % min 1/2 U'HU + g'U  s.t.  lbx <= U <= ubx,  lba <= Acon*U <= uba  (quadprog)
    lo = isfinite(lba);  hi = isfinite(uba);
    Aineq = [-Acon(lo, :); Acon(hi, :)];
    bineq = [-lba(lo); uba(hi)];
    % active-set: exact solution for small dense QPs (needs a start point U0)
    opts  = optimoptions('quadprog', 'Algorithm', 'active-set', 'Display', 'off');
    U0    = min(max(zeros(size(g)), lbx), ubx);
    [U, ~, flag, out] = quadprog((H + H')/2, g, Aineq, bineq, [], [], lbx, ubx, U0, opts);
    if flag <= 0
        warning('QP not solved (exitflag %d): %s', flag, out.message);
    end
end

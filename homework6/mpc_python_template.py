#  Adaptive cruise control with MPC (Python, quadratic programming with scipy)
#
# An ego car follows a lead car driving at constant speed.
#   state  x = [e; v]  with  e = d - D_REF   (gap error [m])
#                            v = v_lead - v_ego  (relative speed [m/s])
#   input  u = a_ego  (acceleration of the ego car [m/s^2])
#   model  x_{k+1} = A x_k + B u_k        (sampling time Ts, lead speed constant)
# MPC problem solved at every step (X = [x_1; ...; x_N], U = [u_0; ...; u_{N-1}]):
#   min  sum_{j=1}^{N} x_j' Q x_j + R sum_{j=0}^{N-1} u_j^2
#   s.t. x_{j+1} = A x_j + B u_j,   A_MIN <= u_j <= A_MAX,   d_j >= D_MIN
#
# Fill in the places marked TODO (all inside run_case). The plots for all six
# cases are produced automatically at the end.
# Requires numpy, scipy and matplotlib (included in Anaconda).

import numpy as np
from scipy.optimize import minimize
import matplotlib.pyplot as plt

# parameters
Ts = 1.0                                   # sampling time [s]
A = np.array([[1.0, Ts], [0.0, 1.0]])
B = np.array([[-Ts**2 / 2], [-Ts]])
Q = np.diag([1.0, 10.0])                   # state weight
R = 200.0                                  # input weight
A_MIN, A_MAX = -3.0, 2.0                   # acceleration limits [m/s^2]
D_REF, D_MIN = 30.0, 15.0                  # desired and minimum gap [m]
E_MIN = D_MIN - D_REF                      # gap constraint in terms of e
x0 = np.array([-10.0, -5.0])               # initial gap 20 m, closing at 5 m/s
T_SIM = 25                                 # number of simulation steps
CASES = [(10, True), (10, False), (5, True), (5, False), (3, True), (3, False)]   # (N, gap constraint)


# QP solver
def solve_qp(H, g, Acon, lba, uba, lbx, ubx):
    """min 1/2 U'HU + g'U  s.t.  lbx <= U <= ubx,  lba <= Acon U <= uba  (scipy SLSQP)."""
    cons = []
    lo, hi = np.isfinite(lba), np.isfinite(uba)
    if lo.any():
        cons.append({'type': 'ineq', 'fun': lambda U: Acon[lo] @ U - lba[lo], 'jac': lambda U: Acon[lo]})
    if hi.any():
        cons.append({'type': 'ineq', 'fun': lambda U: uba[hi] - Acon[hi] @ U, 'jac': lambda U: -Acon[hi]})
    res = minimize(lambda U: 0.5 * U @ H @ U + g @ U, np.zeros(len(g)),
                   jac=lambda U: H @ U + g, method='SLSQP',
                   bounds=list(zip(lbx, ubx)), constraints=cons,
                   options={'ftol': 1e-9, 'maxiter': 500})
    if not res.success:
        print('Warning: QP not solved:', res.message)
    return res.x


def run_case(N, use_gap):
    """Simulate the MPC closed loop for horizon N. Returns states xs and inputs us."""

    # 1) prediction matrices
    # TODO 1: matrices such that X = Phi @ x0 + Gam @ U  (X = [x_1; ...; x_N])
    Phi = None     # shape (2N, 2)
    Gam = None     # shape (2N, N)

    # 2) QP data:  min 1/2 U'HU + g'U,  lba <= Acon U <= uba
    # TODO 2: cost matrix H (independent of x0) and the constraint matrix Acon.
    # Hint: the gap error e_j is every second row of X (rows 0, 2, 4, ...).
    Qbar = None    # shape (2N, 2N)
    H = None       # shape (N, N)
    Acon = None    # shape (N, N)

    def mpc_input(x):
        """Solve the QP for the measured state x and return the first input u_0."""
        # TODO 3: g, the bounds on U (lbx, ubx) and the bounds on Acon @ U (lba, uba).
        # If use_gap is False the gap constraint must be inactive.
        g = None
        lbx, ubx = None, None
        lba, uba = None, None
        U = solve_qp(H, g, Acon, lba, uba, lbx, ubx)
        return U[0]                        # only the first input is applied

    # 3) closed-loop simulation
    xs, us = [x0.copy()], []
    x = x0.copy()
    for k in range(T_SIM):
        # TODO 4: MPC input for the current state and plant update x_{k+1} = A x_k + B u_k
        u = None
        x = None
        us.append(u)
        xs.append(x.copy())
    return np.array(xs), np.array(us)


# run all cases
results = {}
for N, use_gap in CASES:
    results[(N, use_gap)] = run_case(N, use_gap)

# plots
fig, ax = plt.subplots(3, 1, sharex=True, figsize=(9, 10))
color = {10: "tab:blue", 5: "tab:orange", 3: "tab:green"}
for (N, use_gap), (xs, us) in results.items():
    ls = '-' if use_gap else '--'
    lab = f"N = {N}, " + ("with gap constraint" if use_gap else "without gap constraint")
    t, tu = Ts * np.arange(len(xs)), Ts * np.arange(len(us))
    ax[0].plot(t, D_REF + xs[:, 0], ls, color=color[N], label=lab)
    ax[1].plot(t, xs[:, 1], ls, color=color[N])
    ax[2].step(tu, us, ls, where='post', color=color[N])
ax[0].axhline(D_MIN, color='r', ls=':', label='minimum gap')
ax[0].axhline(D_REF, color='g', ls=':', label='desired gap')
ax[2].axhline(A_MIN, color='r', ls=':'); ax[2].axhline(A_MAX, color='r', ls=':')
ax[0].set_ylabel('gap d_k [m]')
ax[1].set_ylabel('relative speed v_k [m/s]')
ax[2].set_ylabel('acceleration u_k [m/s^2]'); ax[2].set_xlabel('time [s]')
for a in ax:
    a.grid(True)
fig.suptitle('Adaptive cruise control with MPC', y=0.995)
fig.legend(*ax[0].get_legend_handles_labels(), loc='upper center',
           bbox_to_anchor=(0.5, 0.965), ncol=3, fontsize=8)   # legend on top
fig.tight_layout(rect=(0, 0, 1, 0.905))
plt.show()

